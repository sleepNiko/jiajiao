# 家教预约平台 · JiaJiao

一个面向 K12 家教场景的 **「鸿蒙客户端 + Django 后端」** 全栈示例项目：学生/家长可浏览名师、预约课程、在线充值、与老师聊天，老师可提交资质认证与学习反馈，家长可绑定孩子账号并查看学习报告。

> 本项目为课程/学习用途的完整实践，前后端代码均可直接运行调试。

---

## 目录

- [功能特性](#功能特性)
- [技术栈](#技术栈)
- [项目结构](#项目结构)
- [快速开始](#快速开始)
  - [1. 启动后端](#1-启动后端django)
  - [2. 启动客户端](#2-启动客户端harmonyos)
- [API 接口一览](#api-接口一览)
- [数据模型](#数据模型)
- [角色与权限](#角色与权限)
- [配置说明](#配置说明)
- [安全提示](#安全提示)

---

## 功能特性

| 模块 | 功能 |
| --- | --- |
| 账号 | 注册、登录、角色区分（学生 / 老师 / 家长）、本地登录态缓存 |
| 名师预约 | 按科目筛选老师、两步式下单（选套餐 → 选上课时间）、余额校验 |
| 钱包 | 余额查询、充值、下单扣款、退课退款 |
| 订单 | 我的订单列表、可退课状态判定（开课前才可退） |
| 实名认证 | 学生/家长实名信息、老师资质证书上传（Base64 → 图片落盘） |
| 聊天 | 联系人列表、聊天记录、发送消息 |
| 学习反馈 | 老师填写学习报告与评分，学生/家长查看 |
| 家长绑定 | 家长绑定孩子账号，共享订单通知与学习报告 |
| 系统通知 | 欢迎消息、上课提醒（24h 内）、退款通知、报告通知 |
| 数据看板 | 用户数 / 订单数 / GMV / 复购率 / 热门科目 / 退款率 |

---

## 技术栈

**客户端**

- HarmonyOS ArkTS / ArkUI（Stage 模型）
- DevEco Studio，compatibleSdkVersion `4.0.0(10)`
- `@ohos.net.http` 网络请求、`@ohos.router` 路由、`@ohos.data.relationalStore` 本地数据库
- `AppStorage` 全局登录态（`currentUserId` / `currentUserName` / `currentUserRole` / `isLogin`）

**后端**

- Python + Django 4.2
- MySQL 8（`mysqlclient` 驱动）
- `Pillow` 处理图片上传
- 纯 JSON 接口，所有业务接口 `POST`

---

## 项目结构

```
jiajiao/
├── README.md
├── .gitignore
│
├── MyFirstPro/                     # 鸿蒙客户端
│   ├── AppScope/
│   │   └── app.json5               # 应用配置（bundleName: com.jiajiao.syk）
│   ├── build-profile.json5         # 构建 / 签名配置（已脱敏）
│   ├── oh-package.json5
│   ├── hvigorfile.ts
│   └── entry/                      # 主模块
│       ├── build-profile.json5
│       ├── oh-package.json5
│       └── src/
│           ├── main/
│           │   ├── module.json5    # 模块声明（INTERNET 权限）
│           │   ├── ets/
│           │   │   ├── entryability/
│           │   │   │   └── EntryAbility.ts    # 应用入口，加载 pages/login
│           │   │   ├── pages/
│           │   │   │   ├── login.ets          # 登录
│           │   │   │   ├── register.ets       # 注册
│           │   │   │   ├── theMainPage.ets    # 主页面（4 个 Tab）
│           │   │   │   ├── RechargePage.ets   # 充值
│           │   │   │   ├── UserProfile.ets    # 个人中心 / 绑定孩子
│           │   │   │   ├── RealNameAuth.ets   # 实名认证 / 资质上传
│           │   │   │   ├── ChatPage.ets       # 聊天
│           │   │   │   ├── FeedbackPage.ets   # 学习反馈
│           │   │   │   └── AnalysisPage.ets   # 数据看板
│           │   │   ├── componemts/
│           │   │   │   ├── pageFoot.ets       # 底部导航
│           │   │   │   └── searchText.ets     # 搜索框
│           │   │   ├── model/
│           │   │   │   └── ServerModels.ets   # 接口响应数据模型
│           │   │   └── utils/
│           │   │       └── DBHelper.ets       # RDB 本地用户表
│           │   └── resources/                 # 图标、图片、字符串
│           └── ohosTest/                      # 单元测试
│
└── MyServer/                       # Django 后端
    ├── manage.py
    ├── requirements.txt
    ├── .env.example                # 环境变量模板
    ├── MyServer/                   # 项目配置
    │   ├── settings.py
    │   ├── urls.py                 # 全部路由
    │   ├── wsgi.py
    │   └── asgi.py
    └── login/                      # 业务应用
        ├── models.py               # 4 张表
        ├── views.py                # 19 个接口
        ├── admin.py
        ├── apps.py
        └── migrations/             # 8 次迁移
```

---

## 快速开始

### 1. 启动后端（Django）

**准备数据库**

```sql
CREATE DATABASE tutoring_app DEFAULT CHARACTER SET utf8mb4;
```

**安装依赖**

```bash
cd MyServer
python -m venv .venv
source .venv/bin/activate          # Windows: .venv\Scripts\activate
pip install -r requirements.txt
```

**配置环境变量**

```bash
cp .env.example .env
# 编辑 .env，填入你的 MySQL 密码等信息
set -a && source .env && set +a    # Windows: 手动设置环境变量
```

**初始化并运行**

```bash
python manage.py makemigrations
python manage.py migrate
python manage.py createsuperuser   # 可选，用于访问 /admin
python manage.py runserver 0.0.0.0:8000
```

> 必须监听 `0.0.0.0`，否则手机/模拟器无法访问。
> 后端已关闭 CSRF 中间件以方便 App 联调，**生产环境请务必恢复**。

### 2. 启动客户端（HarmonyOS）

1. 用 **DevEco Studio** 打开 `MyFirstPro/` 目录。
2. 重新配置签名：`File → Project Structure → Signing Configs`，勾选 **Automatically generate signature**（仓库中的签名信息已清空）。
3. 修改后端地址。客户端中 `BASE_URL` 目前是写死的局域网 IP，**共 9 处**，分别位于：

   ```
   entry/src/main/ets/pages/login.ets
   entry/src/main/ets/pages/register.ets
   entry/src/main/ets/pages/theMainPage.ets
   entry/src/main/ets/pages/RechargePage.ets
   entry/src/main/ets/pages/UserProfile.ets
   entry/src/main/ets/pages/RealNameAuth.ets
   entry/src/main/ets/pages/ChatPage.ets
   entry/src/main/ets/pages/FeedbackPage.ets
   entry/src/main/ets/pages/AnalysisPage.ets
   ```

   把 `private BASE_URL = 'http://172.20.10.2:8000'` 改成你电脑的局域网 IP（`ipconfig` / `ifconfig` 查看），并确保手机与电脑在同一网段。

4. 连接真机或模拟器，点击 **Run**。

---

## API 接口一览

所有接口均为 `POST`，请求体为 JSON，统一返回 `{"answer": "true" | "false", ...}`。

基础路径：`http://<你的IP>:8000`

| 分类 | 接口 | 说明 | 主要参数 |
| --- | --- | --- | --- |
| 账号 | `/login/register/` | 注册 | `username` `password` `role` `subject` |
| | `/login/json/` | 登录 | `user` `password` |
| | `/login/get_profile/` | 获取资料 | `userId` |
| | `/login/update_profile/` | 更新资料 | `userId` `phone` `address` |
| | `/login/real_name_auth/` | 实名/资质认证 | `userId` `realName` `idCard` `qualImage` |
| 业务 | `/login/search_teachers/` | 搜索老师 | `subject` |
| | `/login/get_wallet_info/` | 查询余额 | `userId` |
| | `/login/recharge/` | 充值 | `userId` `amount` |
| | `/login/create_order/` | 下单 | `userId` `amount` `title` `teacherName` `days` |
| | `/login/get_my_orders/` | 我的订单 | `userId` |
| | `/login/refund_order/` | 退课退款 | `orderId` |
| 消息 | `/login/get_my_messages/` | 系统通知 | `userId` |
| | `/login/send_chat_msg/` | 发送消息 | `senderId` `receiverId` `content` |
| | `/login/get_contact_list/` | 联系人列表 | `userId` |
| | `/login/get_chat_history/` | 聊天记录 | `senderId` `receiverId` |
| 反馈 | `/login/create_feedback/` | 老师写反馈 | `teacherId` `studentName` `content` `score` |
| | `/login/get_my_feedbacks/` | 查看反馈 | `userId` |
| 家长 | `/login/bind_student/` | 绑定孩子 | `parentId` `studentName` |
| 看板 | `/login/get_analysis_data/` | 运营数据 | — |

**示例**

```bash
curl -X POST http://127.0.0.1:8000/login/json/ \
  -H 'Content-Type: application/json' \
  -d '{"user":"student01","password":"123456"}'
# → {"answer":"true","userId":1,"userName":"student01","userRole":"student","balance":200.0}
```

---

## 数据模型

```
UserInfo ──┬─< Order        (user)
           ├─< Message      (sender / receiver)
           ├─< Feedback     (teacher / student)
           └─> UserInfo     (bound_student 自关联：家长 → 学生)
```

| 表 | 关键字段 |
| --- | --- |
| `UserInfo` | `username` `password` `role`(student/teacher/parent/admin) `balance` `phone_number` `address` `avatar` `real_name` `identity_card` `qualification_img` `qual_status`(none/pending/approved) `subject` `bound_student` |
| `Order` | `order_sn` `user` `title` `teacher_name` `amount` `status`(paid/refunded) `scheduled_time` |
| `Message` | `sender` `receiver` `content` `create_time` |
| `Feedback` | `teacher` `student` `content` `score` |

---

## 角色与权限

| 角色 | 权限 |
| --- | --- |
| `student` | 浏览/预约老师、充值、退课、聊天、查看自己的学习反馈 |
| `parent` | 学生权限 + 绑定孩子账号 + 查看孩子的订单通知与学习报告 |
| `teacher` | 上传资质证书、查看联系人、给学生写学习反馈 |
| `admin` | 访问 Django Admin 后台 |

> 预约下单仅 `student` / `parent` 可操作；绑定孩子仅 `parent` 可操作。

---

## 配置说明

| 配置项 | 位置 | 默认值 |
| --- | --- | --- |
| 数据库连接 | 环境变量 `DB_*` | `tutoring_app` @ `127.0.0.1:3306` |
| Django 密钥 | 环境变量 `DJANGO_SECRET_KEY` | 占位值（**请替换**） |
| 调试模式 | 环境变量 `DJANGO_DEBUG` | `True` |
| 允许主机 | 环境变量 `DJANGO_ALLOWED_HOSTS` | `*` |
| 媒体文件 | `MEDIA_ROOT = BASE_DIR/media` | 头像、资质证书 |
| 时区 / 语言 | `settings.py` | `Asia/Shanghai` / `zh-hans`，`USE_TZ = False` |
| 后端地址 | 客户端各页面 `BASE_URL` | `http://172.20.10.2:8000` |

---

## 安全提示

本仓库为公开的学习示例，已做以下脱敏处理，**请勿直接用于生产**：

- 数据库密码、Django `SECRET_KEY` 已改为从环境变量读取。
- HarmonyOS 签名证书（`.p12` / `.p7b` / `.cer` / `.csr`）已移除，`build-profile.json5` 中的签名口令已清空。
- 用户上传的资质照片（`media/`）与本地构建产物未纳入版本控制。

若基于本项目二次开发，建议优先修复：

1. **密码明文存储** —— 当前 `UserInfo.password` 为明文，应改用 `django.contrib.auth` 的 `make_password` / `check_password`。
2. **CSRF 已全局关闭** —— `settings.py` 中 `CsrfViewMiddleware` 被注释，生产环境需恢复并对接口做豁免白名单。
3. **接口无鉴权** —— 接口仅凭 `userId` 参数识别身份，可越权访问他人数据，应引入 Token / JWT 校验。
4. **`DEBUG=True` + `ALLOWED_HOSTS=['*']`** —— 仅适用于本地联调。
5. **`BASE_URL` 硬编码** —— 建议抽取为统一配置文件或构建期变量。

---

## License

本项目仅用于学习交流。
