
from rest_framework.decorators import api_view
from rest_framework.response import Response

from .models import Opportunity
from .ai_engine import get_recommendations


@api_view(['GET'])
def get_all_opportunities_api(request):
    opportunities = Opportunity.objects.all()

    data = []

    for opp in opportunities:
        data.append({
            "id": opp.id,
            "title": opp.title,
            "description": opp.description,
            "type": opp.get_opp_type_display(),
            "country": opp.country,
            "provider": opp.provider,
            "deadline": opp.deadline,
            "official_link": opp.official_link,
            "application_link": opp.application_link,
        })

    return Response({
        "status": "success",
        "data": data
    })


@api_view(['POST'])
def match_opportunities_api(request):
    student_name = request.data.get('name', '')
    student_major = request.data.get('major', '')
    student_gpa = request.data.get('gpa', 0)
    student_lang = request.data.get('language', '')
    student_level = request.data.get('level', '')

    if not student_major:
        return Response({
            "status": "error",
            "message": "يرجى إدخال التخصص الدراسي."
        }, status=400)

    try:
        student_gpa = float(student_gpa)
    except (TypeError, ValueError):
        return Response({
            "status": "error",
            "message": "المعدل الدراسي غير صحيح."
        }, status=400)

    recommendations = get_recommendations(
        student_major,
        student_gpa,
        student_lang,
        student_level
    )

    return Response({
        "status": "success",
        "student": student_name,
        "recommendations": recommendations
    })
