
from rest_framework.decorators import api_view
from rest_framework.response import Response
from .models import Opportunity
from .ai_engine import get_recommendations

@api_view(['GET'])
def get_all_opportunities_api(request):
    opps = Opportunity.objects.all()
    data = []
    for opp in opps:
        data.append({
            "id": opp.id,
            "title": opp.title,
            "description": opp.description,
            "type": opp.get_opp_type_display(),
            "country": opp.country,
        })
    return Response({"status": "success", "data": data})

@api_view(['POST'])
def match_opportunities_api(request):
    student_name = request.data.get('name')
    student_major = request.data.get('major')
    student_gpa = request.data.get('gpa')
    student_lang = request.data.get('language')

    recommendations = get_recommendations(student_major, student_gpa, student_lang)
    return Response({"status": "success", "student": student_name, "recommendations": recommendations})
