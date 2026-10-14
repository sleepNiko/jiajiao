from pathlib import Path
import os

# 构建项目的基础路径
BASE_DIR = Path(__file__).resolve().parent.parent

# =========================================================
# 1. 基础安全配置
# =========================================================

# 安全密钥：通过环境变量 DJANGO_SECRET_KEY 注入，切勿提交真实密钥
SECRET_KEY = os.environ.get(
    'DJANGO_SECRET_KEY',
    'django-insecure-change-me-in-production'
)

# 开启调试模式 (方便看报错)；生产环境请用环境变量 DJANGO_DEBUG=False 关闭
DEBUG = os.environ.get('DJANGO_DEBUG', 'True').lower() == 'true'

# 允许访问的主机，逗号分隔 (默认 '*' 以便手机/模拟器联调)
ALLOWED_HOSTS = os.environ.get('DJANGO_ALLOWED_HOSTS', '*').split(',')

# =========================================================
# 2. 应用配置 (INSTALLED_APPS)
# =========================================================

INSTALLED_APPS = [
    'django.contrib.admin',
    'django.contrib.auth',
    'django.contrib.contenttypes',
    'django.contrib.sessions',
    'django.contrib.messages',
    'django.contrib.staticfiles',
    
    # ★★★ 你的应用 ★★★
    'login', 
]

# =========================================================
# 3. 中间件配置 (MIDDLEWARE) - 核心修改区
# =========================================================

MIDDLEWARE = [
    'django.middleware.security.SecurityMiddleware',
    'django.contrib.sessions.middleware.SessionMiddleware',
    'django.middleware.common.CommonMiddleware',
    
    # ★★★ 【核心修复】注释掉下面这一行，解决 App 报 403 Forbidden 错误 ★★★
    # 'django.middleware.csrf.CsrfViewMiddleware',
    
    'django.contrib.auth.middleware.AuthenticationMiddleware',
    'django.contrib.messages.middleware.MessageMiddleware',
    'django.middleware.clickjacking.XFrameOptionsMiddleware',
]

ROOT_URLCONF = 'MyServer.urls'

TEMPLATES = [
    {
        'BACKEND': 'django.template.backends.django.DjangoTemplates',
        'DIRS': [],
        'APP_DIRS': True,
        'OPTIONS': {
            'context_processors': [
                'django.template.context_processors.debug',
                'django.template.context_processors.request',
                'django.contrib.auth.context_processors.auth',
                'django.contrib.messages.context_processors.messages',
            ],
        },
    },
]

WSGI_APPLICATION = 'MyServer.wsgi.application'

# =========================================================
# 4. 数据库配置 (MySQL)
# =========================================================

DATABASES = {
    'default': {
        'ENGINE': 'django.db.backends.mysql',
        'NAME': os.environ.get('DB_NAME', 'tutoring_app'),          # 数据库名
        'USER': os.environ.get('DB_USER', 'root'),                  # 账号
        'PASSWORD': os.environ.get('DB_PASSWORD', ''),              # 密码：从环境变量读取
        'HOST': os.environ.get('DB_HOST', '127.0.0.1'),             # 本机
        'PORT': os.environ.get('DB_PORT', '3306'),                  # 端口
    }
}

# =========================================================
# 5. 密码验证
# =========================================================

AUTH_PASSWORD_VALIDATORS = [
    { 'NAME': 'django.contrib.auth.password_validation.UserAttributeSimilarityValidator', },
    { 'NAME': 'django.contrib.auth.password_validation.MinimumLengthValidator', },
    { 'NAME': 'django.contrib.auth.password_validation.CommonPasswordValidator', },
    { 'NAME': 'django.contrib.auth.password_validation.NumericPasswordValidator', },
]

# =========================================================
# 6. 语言与时间
# =========================================================

LANGUAGE_CODE = 'zh-hans'

TIME_ZONE = 'Asia/Shanghai'

USE_I18N = True

# 设为 False，直接使用本地时间写入数据库，避免时区混乱
USE_TZ = False 

# =========================================================
# 7. 静态文件与媒体文件 (Static & Media)
# =========================================================

# 静态文件 (CSS, JS)
STATIC_URL = 'static/'

# ★★★ 媒体文件配置 (新增) ★★★
# 用于存储用户上传的头像、资质证书等图片
MEDIA_URL = '/media/'
MEDIA_ROOT = os.path.join(BASE_DIR, 'media')

# =========================================================
# 8. 其他配置
# =========================================================

# 默认主键类型
DEFAULT_AUTO_FIELD = 'django.db.models.BigAutoField'