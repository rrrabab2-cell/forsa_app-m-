
from .models import Opportunity


# أوزان معايير المطابقة
WEIGHTS = {
    "major": 0.40,
    "gpa": 0.30,
    "language": 0.15,
    "level": 0.15,
}


def normalize_text(text):
    """تنظيف النصوص لتسهيل المقارنة."""
    if not text:
        return ""

    return (
        str(text)
        .strip()
        .lower()
        .replace("أ", "ا")
        .replace("إ", "ا")
        .replace("آ", "ا")
        .replace("ة", "ه")
        .replace("ى", "ي")
    )


def calculate_major_match(student_major, target_major):
    """حساب مدى توافق التخصص الدراسي."""

    student = normalize_text(student_major)
    target = normalize_text(target_major)

    if not student or not target:
        return 0

    if target in ["all", "الكل", "جميع التخصصات", "كل التخصصات"]:
        return 100

    target_parts = [
        part.strip()
        for part in target.replace("،", ",").split(",")
        if part.strip()
    ]

    if student == target or student in target:
        return 100

    for part in target_parts:
        if student == part or student in part or part in student:
            return 100

    related_groups = [
        [
            "نظم معلومات",
            "تقنية معلومات",
            "علوم حاسوب",
            "حاسوب",
            "it",
            "information systems",
            "computer science",
        ],
        [
            "هندسة برمجيات",
            "برمجة",
            "software engineering",
            "programming",
        ],
        ["طب", "طب بشري", "medicine"],
        ["تمريض", "nursing"],
        ["ادارة اعمال", "ادارة", "business administration"],
    ]

    for group in related_groups:
        normalized_group = [normalize_text(item) for item in group]

        student_related = any(item in student for item in normalized_group)
        target_related = any(item in target for item in normalized_group)

        if student_related and target_related:
            return 100

    return 0


def calculate_gpa_match(student_gpa, min_gpa):
    """حساب توافق المعدل مع الحد الأدنى المطلوب."""

    try:
        student_gpa = float(student_gpa or 0)
        min_gpa = float(min_gpa or 0)
    except (TypeError, ValueError):
        return 0

    if min_gpa <= 0:
        return 100

    if student_gpa >= min_gpa:
        return 100

    return max(0, min(100, (student_gpa / min_gpa) * 100))


def calculate_language_match(student_lang, required_language):
    """حساب توافق اللغة."""

    student = normalize_text(student_lang)
    required = normalize_text(required_language)

    if not required or required in ["لا يوجد", "غير محدد", "all"]:
        return 100

    if not student:
        return 0

    if student == required or student in required or required in student:
        return 100

    student_languages = [
        normalize_text(item.strip())
        for item in student.replace("،", ",").split(",")
    ]

    required_languages = [
        normalize_text(item.strip())
        for item in required.replace("،", ",").split(",")
    ]

    if any(item in student_languages for item in required_languages):
        return 100

    return 0


def calculate_level_match(student_level, target_level):
    """حساب توافق المستوى الدراسي."""

    student = normalize_text(student_level)
    target = normalize_text(target_level or "all")

    if target in ["all", "جميع المستويات", "كل المستويات"]:
        return 100

    if not student:
        return 0

    return 100 if student == target else 0


def get_recommendations(
    student_major,
    student_gpa,
    student_lang,
    student_level=""
):
    """حساب درجات المطابقة وترتيب الفرص."""

    opportunities = Opportunity.objects.all()
    results = []

    for opp in opportunities:

        major_score = calculate_major_match(
            student_major,
            opp.target_major
        )

        gpa_score = calculate_gpa_match(
            student_gpa,
            opp.min_gpa
        )

        language_score = calculate_language_match(
            student_lang,
            opp.required_language
        )

        # استخدام getattr لتجنب الخطأ إذا لم يضف الحقل للموديل بعد
        target_level = getattr(opp, "target_level", "all")

        level_score = calculate_level_match(
            student_level,
            target_level
        )

        # حساب النتيجة النهائية
        final_score = round(
            major_score * WEIGHTS["major"]
            + gpa_score * WEIGHTS["gpa"]
            + language_score * WEIGHTS["language"]
            + level_score * WEIGHTS["level"]
        )

        reasons = []
        missing = []

        if major_score == 100:
            reasons.append("تخصصك متوافق مع التخصصات المطلوبة.")
        else:
            missing.append("التخصص غير متوافق بشكل كافٍ.")

        if gpa_score == 100:
            reasons.append("معدلك يحقق الحد الأدنى المطلوب.")
        else:
            missing.append(
                f"معدلك أقل من الحد المطلوب ({opp.min_gpa})."
            )

        if language_score == 100:
            reasons.append("متطلبات اللغة متوافقة.")
        else:
            missing.append(
                f"تحقق من متطلبات اللغة: {opp.required_language}."
            )

        if level_score == 100:
            reasons.append("المستوى الدراسي مناسب للفرصة.")
        else:
            missing.append("المستوى الدراسي غير متوافق.")

        results.append({
            "id": opp.id,
            "title": opp.title,
            "type": opp.get_opp_type_display(),
            "description": opp.description,
            "provider": opp.provider or "",
            "country": opp.country or "",
            "deadline": (
                opp.deadline.isoformat()
                if opp.deadline else None
            ),
            "official_link": opp.official_link or "",
            "application_link": opp.application_link or "",
            "match": f"{final_score}%",
            "score_int": final_score,
            "reasons": reasons,
            "missing": missing,
        })

    # ترتيب الفرص من الأعلى توافقاً إلى الأقل
    results.sort(
        key=lambda item: item["score_int"],
        reverse=True
    )

    return results
