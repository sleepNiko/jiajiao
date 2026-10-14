import router from '@ohos.router'
import promptAction from '@ohos.promptAction'
import http from '@ohos.net.http'

// 1. 定义发送的数据结构
class LoginReq {
  user: string = ''
  password: string = ''
  login_type: string = ''
}

// 2. ★★★ 核心修复：定义后端返回的数据结构 ★★★
// 只有定义了这个，编译器才知道 res.userId 是存在的，才不会报错
class LoginResponse {
  answer: string = ''
  msg: string = ''
  userId: number = 0
  userName: string = ''
  userRole: string = ''
  balance: number = 0
}

@Entry
@Component
struct Login {
  @State USERNAME: string = ''
  @State PASSWORD: string = ''

  // 请确认这是你的电脑IP
  private BASE_URL = 'http://172.20.10.2:8000';

  async sendLoginRequest(loginType: string) {
    let httpRequest = http.createHttp();

    // 构造请求对象
    let reqData: LoginReq = {
      user: this.USERNAME,
      password: this.PASSWORD,
      login_type: loginType
    };

    try {
      let response = await httpRequest.request(`${this.BASE_URL}/login/json/`, {
        method: http.RequestMethod.POST,
        header: { 'Content-Type': 'application/json' },
        extraData: reqData
      });

      if (response.responseCode === 200) {
        // ★★★ 核心修复：强制转换为 LoginResponse 类型 ★★★
        let res = JSON.parse(response.result as string) as LoginResponse;

        if (res.answer === 'true') {
          // 保存数据到全局
          AppStorage.SetOrCreate('currentUserId', res.userId);
          AppStorage.SetOrCreate('currentUserName', res.userName);
          AppStorage.SetOrCreate('currentUserRole', res.userRole);
          AppStorage.SetOrCreate('isLogin', true);

          promptAction.showToast({ message: '登录成功' });
          router.pushUrl({ url: "pages/theMainPage" });
        } else {
          promptAction.showToast({ message: '登录失败: ' + res.msg });
        }
      }
    } catch (err) {
      promptAction.showToast({ message: '连接服务器失败' });
    }
  }

  build() {
    Stack() {
      // 背景
      Column().width('100%').height('100%').backgroundColor('#141E30')

      // 光晕装饰
      Circle({ width: 200, height: 200 }).fill('#0000FF').opacity(0.2).blur(60).position({x: -50, y: 50})

      Column() {
        Image($r('app.media.kato')).width(80).height(80).borderRadius(40).margin({top: 100, bottom: 20})
        Text('WELCOME BACK').fontSize(20).fontWeight(FontWeight.Bold).fontColor(Color.White).margin({bottom: 40})

        Column({space: 15}) {
          TextInput({ placeholder: '请输入账号' })
            .height(50).backgroundColor('#22FFFFFF').fontColor(Color.White)
            .onChange((v: string) => this.USERNAME = v)

          TextInput({ placeholder: '请输入密码' }).type(InputType.Password)
            .height(50).backgroundColor('#22FFFFFF').fontColor(Color.White)
            .onChange((v: string) => this.PASSWORD = v)
        }.width('80%')

        Button('登  录')
          .width('80%').height(50).backgroundColor('#00C9FF').margin({top: 40})
          .onClick(() => {
            if(!this.USERNAME || !this.PASSWORD) {
              promptAction.showToast({message:'请输入账号密码'}); return;
            }
            this.sendLoginRequest('账号');
          })

        Text('注册新账号').fontColor('#00C9FF').margin({top: 20})
          .onClick(() => router.pushUrl({ url: 'pages/register' }))
      }
    }.width('100%').height('100%')
  }
}