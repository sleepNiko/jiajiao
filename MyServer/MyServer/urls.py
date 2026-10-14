from django.urls import path
from login import views

urlpatterns = [
    # 基础
    path('login/json/', views.login_json),
    path('login/register/', views.register),
    path('login/get_profile/', views.get_profile),
    path('login/update_profile/', views.update_profile),
    path('login/real_name_auth/', views.real_name_auth),
    
    # 业务
    path('login/search_teachers/', views.search_teachers),
    path('login/get_wallet_info/', views.get_wallet_info),
    path('login/recharge/', views.recharge),
    path('login/create_order/', views.create_order),
    path('login/get_my_orders/', views.get_my_orders),
    path('login/refund_order/', views.refund_order),
    
    # 消息与反馈
    path('login/get_my_messages/', views.get_my_messages),
    path('login/send_chat_msg/', views.send_chat_msg),
    path('login/get_contact_list/', views.get_contact_list),
    path('login/get_chat_history/', views.get_chat_history),
    path('login/create_feedback/', views.create_feedback),
    path('login/get_my_feedbacks/', views.get_my_feedbacks),

    path('login/bind_student/', views.bind_student),
    path('login/get_analysis_data/', views.get_analysis_data),
]