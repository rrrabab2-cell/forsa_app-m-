
from .models import Opportunity


# ==========================================
# 1. تنظيف النصوص وتوحيدها
# ==========================================

def normalize_text(text):
    """تنظيف النصوص لتسهيل المقارنة."""

    if not text:
        return ""

    text = str(text).strip().lower()

    replacements = {
        "أ": "ا",
        "إ": "ا",
        "آ": "ا",
        "ى": "ي",
        "ة": "ه",
    }

    for old, new in replacements.items():
        text = text.replace(old, new)

    return " ".join(text.split())


# ==========================================
# 2. مقارنة التخصصات
# ==========================================

def calculate_major_match(student_major, target_major):
    """حساب نسبة توافق تخصص الطالب مع التخصص المطلوب."""

    student_major = normalize_text(student_major)
    target_major = normalize_text(target_major)

    if not student_major:
        return 0

    if not target_major:
        return 100

    if any(word in target_major for word in ["الكل", "جميع التخصصات"]):
        return 100

    # دعم أكثر من تخصص في الفرصة الواحدة
    targets = [
        normalize_text(item)
        for item in target_major.replace("،", ",").replace("/", ",").split(",")
        if normalize_text(item)
    ]

    if not targets:
        return 100

    # تطابق مباشر
    for target in targets:
        if student_major == target:
            return 100

        if student_major in target or target in student_major:
            return 100

    # مجموعات التخصصات القريبة
    related_groups = [
        ["نظم معلومات", "تقنية معلومات", "علوم حاسوب", "حاسوب"],
        ["هندسة برمجيات", "برمجة", "علوم حاسوب"],
        ["ادارة اعمال", "ادارة", "اقتصاد"],
    ]

    for group in related_groups:
        normalized_group = [normalize_text(item) for item in group]

        if student_major in normalized_group:
            for target in targets:
                if target in normalized_group:
                    return 70

    return 0


# ==========================================
# 3. مقارنة اللغات
# ==========================================

def calculate_language_match(student_lang, required_language):
    """حساب توافق لغة الطالب مع اللغة المطلوبة."""

    student_lang = normalize_text(student_lang)
    required_language = normalize_text(required_language)

    if not required_language:
        return 100

    if required_language in ["لا يوجد", "غير محدد", "لا تشترط", "جميع اللغات"]:
        return 100

    if not student_lang:
        return 0

    student_languages = [
        normalize_text(item)
        for item in student_lang.replace("،", ",").replace("/", ",").split(",")
    ]

    required_languages = [
        normalize_text(item)
        for item in required_language.replace("،", ",").replace("/", ",").split(",")
    ]

    language_aliases = {
        "انجليزي": "انجليزية",
        "انجليزيه": "انجليزية",
        "english": "انجليزية",
        "عربي": "عربية",
        "arabic": "عربية",
        "فرنسي": "فرنسية",
        "french": "فرنسية",
    }

    def standardize(language):
        return language_aliases.get(language, language)

    student_languages = [
        standardize(item) for item in student_languages if item
    ]

    required_languages = [
        standardize(item) for item in required_languages if item
    ]

    if any(
        student == required
        for student in student_languages
        for required in required_languages
    ):
        return 100

    return 0


# ==========================================
# 4. مقارنة المستوى الدراسي
# ==========================================

def calculate_level_match(student_level, target_level):
    """مقارنة المستوى الدراسي للطالب بالفرصة."""

    student_level = normalize_text(student_level)
    target_level = normalize_text(target_level)

    if not target_level or target_level == "all":
        return 100

    if target_level in ["جميع المستويات", "الكل"]:
        return 100

    if not student_level:
        return 0

    level_aliases = {
        "بكالوريوس": "bachelor",
        "البكالوريوس": "bachelor",
        "جامعي": "bachelor",
        "ليسانس": "bachelor",
        "ماجستير": "master",
        "الماجستير": "master",
        "دكتوراه": "phd",
        "الدكتوراه": "phd",
    }

    student_level = level_aliases.get(student_level, student_level)
    target_level = level_aliases.get(target_level, target_level)

    return 100 if student_level == target_level else 0


# ==========================================
# 5. التحقق من المعدل الدراسي
# ==========================================

def calculate_gpa_match(student_gpa, min_gpa):
    """حساب توافق معدل الطالب مع الحد الأدنى المطلوب."""

    try:
        gpa = float(student_gpa)
        minimum = float(min_gpa or 0)
    except (ValueError, TypeError):
        return 0

    if gpa < 0 or minimum < 0:
        return 0

    if minimum == 0:
        return 100

    return 100 if gpa >= minimum else 0


# ==========================================
# 6. محرك التوصيات الذكي
# ==========================================

def get_recommendations(
    student_major,
    student_gpa,
    student_lang,
    student_level=""
):
    """
    محرك المطابقة الذكية للفرص.

    الأوزان:
    التخصص: 40%
    المعدل: 30%
    اللغة: 15%
    المستوى الدراسي: 15%
    """

    recommendations = []

    opportunities = Opportunity.objects.all()

    for opp in opportunities:

        reasons = []
        missing = []

        # ----------------------------------
        # التخصص
        # ----------------------------------

        major_score = calculate_major_match(
            student_major,
            opp.target_major
        )

        if major_score == 100:
            reasons.append("التخصص مطابق للمتطلبات")
        elif major_score >= 60:
            reasons.append("التخصص قريب من المجال المطلوب")
        else:
            missing.append("التخصص غير مطابق للمتطلبات")

        # ----------------------------------
        # المعدل
        # ----------------------------------

        gpa_score = calculate_gpa_match(
            student_gpa,
            opp.min_gpa
        )

        if gpa_score == 100:
            reasons.append("المعدل الدراسي مناسب")
        else:
            missing.append(
                f"المعدل المطلوب هو {opp.min_gpa}"
            )

        # ----------------------------------
        # اللغة
        # ----------------------------------

        language_score = calculate_language_match(
            student_lang,
            opp.required_language
        )

        if language_score == 100:
            reasons.append("متطلبات اللغة مستوفاة")
        else:
            missing.append(
                f"اللغة المطلوبة: {opp.required_language}"
            )

        # ----------------------------------
        # المستوى الدراسي
        # ----------------------------------

        level_score = calculate_level_match(
            student_level,
            opp.target_level
        )

        if level_score == 100:
            reasons.append("المستوى الدراسي مناسب")
        else:
            missing.append(
                "المستوى الدراسي لا يطابق متطلبات الفرصة"
            )

        # ----------------------------------
        # حساب النتيجة النهائية
        # ----------------------------------

        final_score = round(
            (
                major_score * 0.40
                + gpa_score * 0.30
                + language_score * 0.15
                + level_score * 0.15
            )
        )

        # ----------------------------------
        # تجهيز بيانات الفرصة
        # ----------------------------------

        recommendations.append({

            "id": opp.id,

            "title": opp.title,

            "type": opp.get_opp_type_display(),

            "description": opp.description,

            "provider": opp.provider,

            "country": opp.country,

            "deadline": (
                opp.deadline.isoformat()
                if opp.deadline
                else None
            ),

            "official_link": opp.official_link,

            "application_link": opp.application_link,

            "match": f"{final_score}%",

            "score_int": final_score,

            "scores": {
                "major": major_score,
                "gpa": gpa_score,
                "language": language_score,
                "level": level_score,
            },

            "reasons": reasons,

            "missing": missing,

        })

    # ترتيب الفرص من الأعلى توافقًا إلى الأقل

    return sorted(
        recommendations,
        key=lambda item: item["score_int"],
        reverse=True
    )
