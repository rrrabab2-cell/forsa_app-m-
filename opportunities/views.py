
from django.shortcuts import render, redirect, get_object_or_404
from django.contrib.auth.decorators import login_required
from django.contrib.auth import authenticate, login
from django.contrib import messages
from django.shortcuts import get_object_or_404
from .models import Opportunity
from .ai_engine import get_recommendations


def home(request):
    """
    الصفحة الرئيسية.
    """
    featured_opportunities = Opportunity.objects.all()[:6]

    return render(
        request,
        'index.html',
        {
            'opportunities': featured_opportunities
        }
    )


def profile(request):
    """
    صفحة بيانات الطالب.
    """
    return render(request, 'profile.html')



def all_opportunities(request):
    opp_type = request.GET.get('type')
    if opp_type:
        all_opps = Opportunity.objects.filter(opp_type=opp_type)
    else:
        all_opps = Opportunity.objects.all()
    return render(request, 'all_opportunities.html', {'opportunities': all_opps})

    if search:
        opportunities = opportunities.filter(
            title__icontains=search
        )

    if opp_type:
        opportunities = opportunities.filter(
            opp_type=opp_type
        )

    return render(
        request,
        'all_opportunities.html',
        {
            'opportunities': opportunities,
            'search': search,
            'selected_type': opp_type,
            'opportunity_types': Opportunity.OPPORTUNITY_TYPES,
        }
    )


def opportunity_detail(request, pk):
    """
    تفاصيل فرصة معينة.
    """

    opportunity = get_object_or_404(
        Opportunity,
        pk=pk
    )

    return render(
        request,
        'opportunity_detail.html',
        {
            'opportunity': opportunity
        }
    )


def results(request):
    """
    استقبال بيانات الطالب وتشغيل محرك المطابقة.
    """

    if request.method == 'POST':

        student_name = request.POST.get(
            'student_name',
            ''
        )

        student_major = request.POST.get(
            'major',
            ''
        )

        student_gpa = request.POST.get(
            'gpa',
            '0'
        )

        student_lang = request.POST.get(
            'language',
            ''
        )

        student_level = request.POST.get(
            'level',
            ''
        )

        matched_opportunities = get_recommendations(
            student_major,
            student_gpa,
            student_lang,
            student_level
        )

        context = {
            'name': student_name,
            'major': student_major,
            'gpa': student_gpa,
            'language': student_lang,
            'level': student_level,
            'opportunities': matched_opportunities
        }

        return render(
            request,
            'results.html',
            context
        )

    return redirect('/profile/')


def login_view(request):
    """
    تسجيل دخول المشرف.
    """

    if request.method == 'POST':

        username = request.POST.get(
            'username'
        )

        password = request.POST.get(
            'password'
        )

        user = authenticate(
            request,
            username=username,
            password=password
        )

        if user is not None:

            login(request, user)

            return redirect('/dashboard/')

        return render(
            request,
            'login.html',
            {
                'error':
                'اسم المستخدم أو كلمة المرور غير صحيحة'
            }
        )

    return render(
        request,
        'login.html'
    )


@login_required(login_url='/login/')
def dashboard(request):
    """
    لوحة تحكم المشرف وإضافة الفرص.
    """

    if request.method == 'POST':

        title = request.POST.get(
            'title'
        )

        description = request.POST.get(
            'description'
        )

        opp_type = request.POST.get(
            'opp_type'
        )

        provider = request.POST.get(
            'provider'
        )

        country = request.POST.get(
            'country'
        )

        target_major = request.POST.get(
            'target_major'
        )

        min_gpa = request.POST.get(
            'min_gpa'
        ) or 0

        required_language = request.POST.get(
            'required_language'
        )

        deadline = request.POST.get(
            'deadline'
        ) or None

        official_link = request.POST.get(
            'official_link'
        )

        application_link = request.POST.get(
            'application_link'
        )

        if title and description:

            Opportunity.objects.create(
                title=title,
                description=description,
                opp_type=opp_type,
                provider=provider,
                country=country,
                target_major=target_major,
                min_gpa=min_gpa,
                required_language=required_language,
                deadline=deadline,
                official_link=official_link,
                application_link=application_link,
            )

            messages.success(
                request,
                'تمت إضافة الفرصة بنجاح ✓'
            )

            return redirect(
                '/dashboard/'
            )

        messages.error(
            request,
            'يرجى إدخال اسم الفرصة والوصف.'
        )

    all_opportunities = Opportunity.objects.all()

    return render(
        request,
        'dashboard.html',
        {
            'opportunities':
            all_opportunities,

            'total_opps':
            all_opportunities.count(),

            'opportunity_types':
            Opportunity.OPPORTUNITY_TYPES,
        }
    )

def delete_opportunity(request, opp_id):
    opp = get_object_or_404(Opportunity, id=opp_id)
    opp.delete()
    return redirect('/dashboard/')
