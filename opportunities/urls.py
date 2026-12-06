
from django.urls import path
from . import views
from . import api
from django.contrib.auth import views as auth_views


urlpatterns = [

    path(
        '',
        views.home,
        name='home'
    ),

    path(
        'profile/',
        views.profile,
        name='profile'
    ),

    path(
        'results/',
        views.results,
        name='results'
    ),

    path(
        'opportunities/',
        views.all_opportunities,
        name='all_opportunities'
    ),

    path(
        'opportunity/<int:pk>/',
        views.opportunity_detail,
        name='opportunity_detail'
    ),

    path(
        'login/',
        views.login_view,
        name='login'
    ),

    path(
        'logout/',
        auth_views.LogoutView.as_view(
            next_page='/'
        ),
        name='logout'
    ),

    path(
        'dashboard/',
        views.dashboard,
        name='dashboard'
    ),
    path('delete/<int:opp_id>/', views.delete_opportunity, name='delete_opportunity'),
    
path('api/opportunities/', api.get_all_opportunities_api, name='api_opps'),
path('api/match/', api.match_opportunities_api, name='api_match'),

]
