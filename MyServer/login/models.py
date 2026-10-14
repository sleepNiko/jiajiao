from django.db import models
from django.utils import timezone

# 用户表
class UserInfo(models.Model):
    # 基础信息
    username = models.CharField(max_length=50, unique=True, verbose_name="用户名")
    password = models.CharField(max_length=255, verbose_name="密码")
    role = models.CharField(max_length=20, default='student', verbose_name="角色") # student, teacher, parent, admin
    
    # 资产
    balance = models.DecimalField(max_digits=10, decimal_places=2, default=0.00, verbose_name="余额")
    
    # 个人资料
    phone_number = models.CharField(max_length=20, null=True, blank=True, verbose_name="手机号")
    address = models.CharField(max_length=255, null=True, blank=True, verbose_name="地址")
    avatar = models.ImageField(upload_to='avatars/', null=True, blank=True, verbose_name="头像")
    
    # 实名与资质
    real_name = models.CharField(max_length=50, null=True, blank=True, verbose_name="真实姓名")
    identity_card = models.CharField(max_length=20, null=True, blank=True, verbose_name="身份证号")
    
    # 教师特有
    qualification_img = models.ImageField(upload_to='qualifications/', null=True, blank=True, verbose_name="资质证书")
    qual_status = models.CharField(max_length=20, default='none', verbose_name="审核状态") # none, pending, approved
    subject = models.CharField(max_length=20, null=True, blank=True, verbose_name="科目")
    
    # ★★★ 新增：家长绑定的学生 (自关联外键) ★★★
    # 只有 role='parent' 时这个字段才有意义，指向另一个 UserInfo (学生)
    bound_student = models.ForeignKey('self', null=True, blank=True, on_delete=models.SET_NULL, related_name='parents', verbose_name="绑定的孩子")

    create_time = models.DateTimeField(default=timezone.now, verbose_name="注册时间")

    def __str__(self):
        return self.username

# 订单表
class Order(models.Model):
    order_sn = models.CharField(max_length=50, unique=True)
    user = models.ForeignKey(UserInfo, on_delete=models.CASCADE)
    title = models.CharField(max_length=100)
    teacher_name = models.CharField(max_length=50, null=True, blank=True)
    amount = models.DecimalField(max_digits=10, decimal_places=2)
    status = models.CharField(max_length=20, default='paid')
    scheduled_time = models.DateTimeField(null=True, blank=True) # 上课时间
    create_time = models.DateTimeField(default=timezone.now)

# 聊天记录表
class Message(models.Model):
    sender = models.ForeignKey(UserInfo, related_name='sent_msgs', on_delete=models.CASCADE)
    receiver = models.ForeignKey(UserInfo, related_name='received_msgs', on_delete=models.CASCADE)
    content = models.TextField()
    create_time = models.DateTimeField(default=timezone.now)

# 学习反馈表
class Feedback(models.Model):
    teacher = models.ForeignKey(UserInfo, related_name='teacher_feeds', on_delete=models.CASCADE)
    student = models.ForeignKey(UserInfo, related_name='student_feeds', on_delete=models.CASCADE)
    content = models.TextField() # 学习报告内容
    score = models.IntegerField(default=100) # 评分
    create_time = models.DateTimeField(default=timezone.now)