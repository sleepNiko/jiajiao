import json
import time
import random
import datetime
import base64
from django.core.files.base import ContentFile
from django.http import JsonResponse
from django.views.decorators.csrf import csrf_exempt
from django.utils import timezone
from django.db.models import Q, Count, Sum, Avg
from .models import UserInfo, Order, Message, Feedback

# Helper function: Generate unique order SN
def generate_order_sn():
    return str(int(time.time() * 1000)) + str(random.randint(1000, 9999))

# =======================
# 1. Binding Function
# =======================
@csrf_exempt
def bind_student(request):
    if request.method == 'POST':
        try:
            data = json.loads(request.body)
            parent_id = data.get('parentId')
            student_username = data.get('studentName')
            parent = UserInfo.objects.get(id=parent_id)
            if parent.role != 'parent':
                return JsonResponse({'answer': 'false', 'msg': 'Only parents can bind students'})
            student = UserInfo.objects.filter(username=student_username).first()
            if not student:
                return JsonResponse({'answer': 'false', 'msg': 'Student account not found'})
            if student.role != 'student':
                 return JsonResponse({'answer': 'false', 'msg': 'Target account is not a student'})
            parent.bound_student = student
            parent.save()
            child_name = student.real_name or student.username
            return JsonResponse({'answer': 'true', 'msg': f'Bound successfully! Child: {child_name}'})
        except Exception as e:
            return JsonResponse({'answer': 'false', 'msg': str(e)})
    return JsonResponse({'answer': 'false'})

# =======================
# 2. Learning Feedback
# =======================
@csrf_exempt
def create_feedback(request):
    if request.method == 'POST':
        try:
            data = json.loads(request.body)
            stu = UserInfo.objects.filter(username=data['studentName']).first()
            if not stu:
                return JsonResponse({'answer': 'false', 'msg': 'Student not found'})
            Feedback.objects.create(teacher_id=data['teacherId'], student=stu, content=data['content'], score=int(data.get('score', 100)))
            return JsonResponse({'answer': 'true'})
        except Exception as e:
            return JsonResponse({'answer': 'false', 'msg': str(e)})
    return JsonResponse({'answer': 'false'})

@csrf_exempt
def get_my_feedbacks(request):
    if request.method == 'POST':
        try:
            data = json.loads(request.body)
            uid = data.get('userId')
            user = UserInfo.objects.get(id=uid)
            target_student_id = uid
            if user.role == 'parent':
                if not user.bound_student:
                    return JsonResponse({'answer': 'true', 'data': [], 'msg': 'Please bind a child account first'})
                target_student_id = user.bound_student.id
            feeds = Feedback.objects.filter(student_id=target_student_id).order_by('-create_time')
            res = []
            for f in feeds:
                res.append({'teacher': f.teacher.real_name or f.teacher.username, 'content': f.content, 'score': f.score, 'time': f.create_time.strftime('%Y-%m-%d')})
            return JsonResponse({'answer': 'true', 'data': res})
        except Exception as e:
            return JsonResponse({'answer': 'false', 'msg': str(e)})
    return JsonResponse({'answer': 'false'})

# =======================
# 3. Messages & Notifications
# =======================
@csrf_exempt
def get_my_messages(request):
    if request.method == 'POST':
        try:
            data = json.loads(request.body)
            u = UserInfo.objects.get(id=data.get('userId'))
            msgs = []
            msgs.append({'title': 'System', 'content': f'Welcome {u.username}', 'time': u.create_time.strftime('%Y-%m-%d')})
            target_u = u
            if u.role == 'parent':
                if u.bound_student:
                    target_u = u.bound_student
                    msgs.append({'title': 'Binding Status', 'content': f'Receiving notifications for child [{target_u.real_name or target_u.username}]', 'time': timezone.now().strftime('%Y-%m-%d')})
                else:
                    msgs.append({'title': 'Tip', 'content': 'You have not bound a child account yet', 'time': timezone.now().strftime('%Y-%m-%d')})
            orders = Order.objects.filter(user=target_u) 
            now = timezone.now()
            for o in orders:
                if o.status == 'refunded':
                    msgs.append({'title': 'Refund Notice', 'content': f'Order {o.title} has been refunded', 'time': timezone.now().strftime('%m-%d')})
                elif o.scheduled_time:
                    time_diff = o.scheduled_time - now
                    if datetime.timedelta(0) < time_diff < datetime.timedelta(hours=24):
                        prefix = "⏰ Child Class Reminder" if u.role == 'parent' else "⏰ Class Reminder"
                        msgs.append({'title': prefix, 'content': f'Course {o.teacher_name} starts at {o.scheduled_time.strftime("%H:%M")}.', 'time': now.strftime('%H:%M')})
                    msgs.append({'title': 'Booking Record', 'content': f'Booked {o.teacher_name} for {o.scheduled_time.strftime("%Y-%m-%d")}', 'time': o.create_time.strftime('%Y-%m-%d')})
            feeds = Feedback.objects.filter(student=target_u).order_by('-create_time')
            for f in feeds:
                msgs.append({'title': '📝 Report', 'content': f'Teacher {f.teacher.real_name or f.teacher.username} posted a new report.', 'time': f.create_time.strftime('%Y-%m-%d')})
            msgs.reverse()
            return JsonResponse({'answer': 'true', 'data': msgs})
        except Exception as e:
            return JsonResponse({'answer': 'false', 'msg': str(e)})
    return JsonResponse({'answer': 'false'})

# =======================
# 4. Profile
# =======================
@csrf_exempt
def get_profile(request):
    if request.method == 'POST':
        try:
            data = json.loads(request.body)
            u = UserInfo.objects.get(id=data.get('userId'))
            child_name = ''
            if u.bound_student:
                child_name = u.bound_student.real_name or u.bound_student.username
            return JsonResponse({'answer': 'true', 'phone': u.phone_number or '', 'address': u.address or '', 'realName': u.real_name or '', 'idCard': u.identity_card or '', 'isAuth': True if u.real_name else False, 'role': u.role, 'qualStatus': u.qual_status, 'qualImg': u.qualification_img.url if u.qualification_img else '', 'boundChild': child_name})
        except:
            return JsonResponse({'answer': 'false'})
    return JsonResponse({'answer': 'false'})

# =======================
# 5. Basic Interfaces
# =======================
@csrf_exempt
def register(request):
    if request.method=='POST':
        try:
            data=json.loads(request.body)
            if UserInfo.objects.filter(username=data.get('username')).exists(): return JsonResponse({'answer':'false','msg':'Username exists'})
            UserInfo.objects.create(username=data.get('username'),password=data.get('password'),role=data.get('role','student'),subject=data.get('subject',''),balance=0)
            return JsonResponse({'answer':'true'})
        except: return JsonResponse({'answer':'false'})
    return JsonResponse({'answer':'false'})

@csrf_exempt
def login_json(request):
    if request.method=='POST':
        data=json.loads(request.body); u=UserInfo.objects.filter(username=data.get('user'),password=data.get('password')).first()
        if u: return JsonResponse({'answer':'true','userId':u.id,'userName':u.username,'userRole':u.role,'balance':float(u.balance)})
        return JsonResponse({'answer':'false'})
    return JsonResponse({'answer':'false'})

@csrf_exempt
def real_name_auth(request):
    if request.method=='POST':
        try:
            data=json.loads(request.body); u=UserInfo.objects.get(id=data.get('userId'))
            u.real_name=data.get('realName'); u.identity_card=data.get('idCard')
            img=data.get('qualImage')
            if u.role=='teacher' and img and ';base64,' in img:
                fmt,imgstr=img.split(';base64,'); ext=fmt.split('/')[-1]
                u.qualification_img=ContentFile(base64.b64decode(imgstr),name=f'{u.id}.{ext}'); u.qual_status='pending'
            u.save()
            return JsonResponse({'answer':'true'})
        except: return JsonResponse({'answer':'false'})
    return JsonResponse({'answer':'false'})

@csrf_exempt
def update_profile(request):
    data=json.loads(request.body); UserInfo.objects.filter(id=data['userId']).update(phone_number=data['phone'],address=data['address']); return JsonResponse({'answer':'true'})

@csrf_exempt
def search_teachers(request):
    if request.method=='POST':
        data=json.loads(request.body); sub=data.get('subject')
        q=UserInfo.objects.filter(role='teacher')
        if sub and sub!='全部': q=q.filter(subject=sub)
        res=[{'id':t.id,'name':t.username,'realName':t.real_name or t.username,'subject':t.subject or '全科','avatar':t.avatar.url if t.avatar else ''} for t in q]
        return JsonResponse({'answer':'true','data':res})
    return JsonResponse({'answer':'false'})

@csrf_exempt
def get_wallet_info(request):
    data=json.loads(request.body); u=UserInfo.objects.get(id=data.get('userId')); return JsonResponse({'answer':'true','balance':float(u.balance)})

@csrf_exempt
def recharge(request):
    data=json.loads(request.body); u=UserInfo.objects.get(id=data.get('userId')); amt=float(data.get('amount'))
    u.balance=float(u.balance)+amt; u.save(); Order.objects.create(order_sn=generate_order_sn(),user=u,title="Recharge",amount=amt); return JsonResponse({'answer':'true'})

@csrf_exempt
def create_order(request):
    if request.method=='POST':
        data=json.loads(request.body); uid=data.get('userId')
        u=UserInfo.objects.get(id=uid); amt=float(data.get('amount')); days=int(data.get('days',0))
        if float(u.balance)<amt: return JsonResponse({'answer':'false','msg':'Insufficient balance'})
        u.balance=float(u.balance)-amt; u.save(); sch=timezone.now()+datetime.timedelta(days=days) if days>0 else None
        Order.objects.create(order_sn=generate_order_sn(),user=u,title=data.get('title'),teacher_name=data.get('teacherName',''),amount=amt,scheduled_time=sch)
        return JsonResponse({'answer':'true'})
    return JsonResponse({'answer':'false'})

@csrf_exempt
def get_my_orders(request):
    data=json.loads(request.body); u=UserInfo.objects.get(id=data.get('userId'))
    orders=Order.objects.filter(user=u).order_by('-create_time')
    res=[]; now=timezone.now()
    for o in orders:
        can=False
        if o.status=='paid' and o.scheduled_time and o.scheduled_time>now: can=True
        res.append({'id':o.id,'title':o.title,'amount':float(o.amount),'time':o.create_time.strftime('%Y-%m-%d'),'status':o.status,'canRefund':can})
    return JsonResponse({'answer':'true','data':res})

@csrf_exempt
def refund_order(request):
    data=json.loads(request.body); o=Order.objects.get(id=data.get('orderId'))
    if o.status!='paid': return JsonResponse({'answer':'false'})
    u=o.user; u.balance=float(u.balance)+float(o.amount); u.save(); o.status='refunded'; o.save()
    return JsonResponse({'answer':'true'})

@csrf_exempt
def send_chat_msg(request):
    if request.method=='POST':
        data=json.loads(request.body)
        Message.objects.create(sender_id=data['senderId'],receiver_id=data['receiverId'],content=data['content'])
        return JsonResponse({'answer':'true'})
    return JsonResponse({'answer':'false'})

@csrf_exempt
def get_contact_list(request):
    if request.method=='POST':
        data=json.loads(request.body); u=UserInfo.objects.get(id=data.get('userId'))
        msgs=Message.objects.filter(Q(sender=u)|Q(receiver=u)).order_by('-create_time')
        contacts={}
        for m in msgs:
            other=m.sender if m.receiver==u else m.receiver
            if other.id not in contacts:
                contacts[other.id]={'id':other.id,'name':other.real_name or other.username,'role':other.role,'avatar':other.avatar.url if other.avatar else '','lastMsg':m.content,'time':m.create_time.strftime('%m-%d %H:%M')}
        return JsonResponse({'answer':'true','data':list(contacts.values())})
    return JsonResponse({'answer':'false'})

@csrf_exempt
def get_chat_history(request):
    if request.method=='POST':
        data=json.loads(request.body); my=data['senderId']; to=data['receiverId']
        msgs=Message.objects.filter((Q(sender_id=my)&Q(receiver_id=to))|(Q(sender_id=to)&Q(receiver_id=my))).order_by('create_time')
        res=[{'content':m.content,'isSelf':m.sender_id==my,'time':m.create_time.strftime('%H:%M')} for m in msgs]
        return JsonResponse({'answer':'true','data':res})
    return JsonResponse({'answer':'false'})

# =======================
# 6. AI Analysis Data (Fixed: Dynamic Refund Rate)
# =======================
@csrf_exempt
def get_analysis_data(request):
    if request.method == 'POST':
        try:
            print("----- START AI ANALYSIS -----")
            
            # 1. Core Data
            total_users = UserInfo.objects.count()
            total_orders = Order.objects.count()
            gmv_data = Order.objects.all().aggregate(sum=Sum('amount'))
            gmv = gmv_data['sum'] or 0.0

            # 2. Repurchase Rate
            ordering_users = Order.objects.values('user').annotate(order_count=Count('id'))
            total_buying_users = len(ordering_users)
            repeat_users = len([u for u in ordering_users if u['order_count'] > 1])
            repurchase_rate = round((repeat_users / total_buying_users * 100), 1) if total_buying_users > 0 else 0

            # 3. Hot Subjects (Supports Pinyin & Chinese)
            subject_keywords = {
                '语文': ['语文', 'yuwen'],
                '数学': ['数学', 'shuxue', 'math'],
                '英语': ['英语', 'yingyu', 'english'],
                '物理': ['物理', 'wuli'],
                '化学': ['化学', 'huaxue'],
                '生物': ['生物', 'shengwu'],
                '历史': ['历史', 'lishi'],
                '地理': ['地理', 'dili'],
                '政治': ['政治', 'zhengzhi']
            }
            
            hot_subjects = []
            
            for display_name, keywords in subject_keywords.items():
                query = Q()
                for k in keywords:
                    query |= Q(title__icontains=k)
                
                count = Order.objects.filter(query).count()
                
                if count > 0:
                    hot_subjects.append({'name': display_name, 'value': count})
            
            hot_subjects.sort(key=lambda x: x['value'], reverse=True)

            # 4. ★★★ DYNAMIC REFUND RATE CALCULATION (FIXED) ★★★
            refund_count = Order.objects.filter(status='refunded').count()
            current_refund_rate = 0.0
            if total_orders > 0:
                current_refund_rate = round((refund_count / total_orders * 100), 1)
            
            print(f"DEBUG: Total Orders: {total_orders}, Refunds: {refund_count}, Rate: {current_refund_rate}%")

            return JsonResponse({
                'answer': 'true',
                'core': {
                    'users': total_users,
                    'orders': total_orders,
                    'gmv': float(gmv),
                    'repurchase': repurchase_rate
                },
                'tutor': {
                    'positive': 98, 
                    'accept': 95, 
                    # ★ Return the calculated rate, NOT 0
                    'refund': current_refund_rate 
                },
                'demand': {'subjects': hot_subjects, 'price_sensitive': 'Medium'},
                'ai_msg': f"Analysis complete: {total_orders} total transactions. {refund_count} refunds processed."
            })
        except Exception as e:
            print(f"【ERROR】: {str(e)}") 
            return JsonResponse({'answer': 'false', 'msg': str(e)})
    return JsonResponse({'answer': 'false'})