
from rest_framework.decorators import api_view
from rest_framework.response import Response
from rest_framework import status

from .models import Opportunity
from .ai_engine import get_recommendations


# ==========================================
# 1. عرض جميع الفرص
# ==========================================

@api_view(['GET'])
def get_all_opportunities_api(request):

    opportunities = Opportunity.objects.all().order_by('-created_at')

    data = []

    for opp in opportunities:

        data.append({
            "id": opp.id,
            "title": opp.title,
            "description": opp.description,
            "type": opp.get_opp_type_display(),
            "provider": opp.provider,
            "country": opp.country,
            "target_major": opp.target_major,
            "min_gpa": opp.min_gpa,
            "required_language": opp.required_language,
            "target_level": opp.get_target_level_display(),
            "deadline": (
                opp.deadline.isoformat()
                if opp.deadline
                else None
            ),
            "official_link": opp.official_link,
            "application_link": opp.application_link,
        })

    return Response({
        "status": "success",
        "count": len(data),
        "data": data
    })


# ==========================================
# 2. مطابقة الطالب مع الفرص
# ==========================================

@api_view(['POST'])
def match_opportunities_api(request):

    student_name = request.data.get('name', '')
    student_major = request.data.get('major', '')
    student_gpa = request.data.get('gpa')
    student_lang = request.data.get('language', '')
    student_level = request.data.get('level', '')

    # التحقق من البيانات الأساسية

    if not student_major or student_gpa is None:
        return Response({
            "status": "error",
            "message": "يرجى إدخال التخصص والمعدل الدراسي"
        }, status=status.HTTP_400_BAD_REQUEST)

    # التحقق من صحة المعدل

    try:
        gpa = float(student_gpa)

        if gpa < 0:
            raise ValueError

    except (ValueError, TypeError):
        return Response({
            "status": "error",
            "message": "المعدل الدراسي المدخل غير صحيح"
        }, status=status.HTTP_400_BAD_REQUEST)

    # تشغيل محرك المطابقة الذكية

    recommendations = get_recommendations(
        student_major=student_major,
        student_gpa=gpa,
        student_lang=student_lang,
        student_level=student_level
    )

    return Response({
        "status": "success",

        "student": {
            "name": student_name,
            "major": student_major,
            "gpa": gpa,
            "language": student_lang,
            "level": student_level,
        },

        "total_opportunities": len(recommendations),

        "recommendations": recommendations
    })
