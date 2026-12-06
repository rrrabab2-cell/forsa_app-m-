
from .models import Opportunity


def normalize_text(text):
    """تنظيف النص للمقارنة."""
    if not text:
        return ""

    return (
        str(text)
        .strip()
        .lower()
        .replace("أ", "ا")
        .replace("إ", "ا")
        .replace("آ", "ا")
    )


def calculate_major_match(student_major, target_major):
    """حساب توافق التخصص."""

    student_major = normalize_text(student_major)
    target_major = normalize_text(target_major)

    if not student_major or not target_major:
        return 0

    if "الكل" in target_major or "جميع" in target_major:
        return 100

    if student_major in target_major:
        return 100

    # مقارنة الكلمات المشتركة
    student_words = set(student_major.split())
    target_words = set(target_major.replace(",", " ").split())

    common_words = student_words.intersection(target_words)

    if common_words:
        return 70

    # بعض التخصصات القريبة
    related_groups = [
        ["نظم معلومات", "تقنية معلومات", "علوم حاسوب", "حاسوب"],
        ["هندسة برمجيات", "برمجة", "علوم حاسوب"],
        ["ادارة اعمال", "ادارة", "اقتصاد"],
    ]

    for group in related_groups:
        normalized_group = [normalize_text(x) for x in group]

        if (
            student_major in normalized_group
            and any(item in target_major for item in normalized_group)
        ):
            return 60

    return 0


def calculate_language_match(student_lang, required_language):
    """حساب توافق اللغة."""

    student_lang = normalize_text(student_lang)
    required_language = normalize_text(required_language)

    if not required_language or required_language in ["لا يوجد", "غير محدد"]:
        return 100

    if not student_lang:
        return 0

    if student_lang in required_language:
        return 100

    if required_language in student_lang:
        return 100

    return 0


def get_recommendations(
    student_major,
    student_gpa,
    student_lang,
    student_level=""
):
    """
    محرك المطابقة الذكية.

    الأوزان:
    التخصص 40%
    المعدل 30%
    اللغة 15%
    المستوى 15%
    """

    try:
        gpa = float(student_gpa)
    except (ValueError, TypeError):
        gpa = 0

    student_major = normalize_text(student_major)
    student_lang = normalize_text(student_lang)
    student_level = normalize_text(student_level)

    recommendations = []

    for opp in Opportunity.objects.all():

        reasons = []
        missing = []

        # -------------------------
        # 1. التخصص
        # -------------------------

        major_score = calculate_major_match(
            student_major,
            opp.target_major
        )

        if major_score == 100:
            reasons.append("التخصص مناسب ✓")
        elif major_score >= 60:
            reasons.append("التخصص قريب من المجال المطلوب ✓")
        else:
            missing.append("التخصص غير مطابق ⚠")

        # -------------------------
        # 2. المعدل
        # -------------------------

        if opp.min_gpa and opp.min_gpa > 0:

            if gpa >= opp.min_gpa:
                gpa_score = 100
                reasons.append(
                    f"المعدل مناسب ✓ (المطلوب {opp.min_gpa})"
                )
            else:
                gpa_score = 0
                missing.append(
                    f"المعدل المطلوب {opp.min_gpa}"
                )

        else:
            gpa_score = 100
            reasons.append("لا يوجد حد أدنى للمعدل ✓")

        # -------------------------
        # 3. اللغة
        # -------------------------

        language_score = calculate_language_match(
            student_lang,
            opp.required_language
        )

        if language_score == 100:
            reasons.append("اللغة مناسبة ✓")
        else:
            if opp.required_language:
                missing.append(
                    f"تحتاج إلى: {opp.required_language}"
                )

        # -------------------------
        # 4. المستوى
        # -------------------------

        # حاليًا لا يوجد حقل مستوى في Opportunity،
        # لذلك نعطيه وزنًا محايدًا.
        level_score = 100

        # -------------------------
        # النتيجة النهائية
        # -------------------------

        final_score = round(
            (
                major_score * 0.40
                + gpa_score * 0.30
                + language_score * 0.15
                + level_score * 0.15
            )
        )

        recommendations.append({
            "id": opp.id,
            "title": opp.title,
            "type": opp.get_opp_type_display(),
            "description": opp.description,
            "provider": opp.provider,
            "country": opp.country,
            "deadline": opp.deadline,
            "official_link": opp.official_link,
            "application_link": opp.application_link,
            "match": f"{final_score}%",
            "score_int": final_score,
            "reasons": reasons,
            "missing": missing,
        })

    return sorted(
        recommendations,
        key=lambda x: x["score_int"],
        reverse=True
    )
