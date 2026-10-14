import router from '@ohos.router'
import http from '@ohos.net.http'
import promptAction from '@ohos.promptAction'

class ProfileResponse {
  answer: string = ''
  phone: string = ''
  address: string = ''
  realName: string = ''
  idCard: string = ''
  isAuth: boolean = false
  role: string = ''
  boundChild: string = '' // ★ 后端返回的已绑定孩子名
}

class BasicResponse {
  answer: string = ''
  msg: string = ''
}

@Entry
@Component
struct UserProfile {
  @StorageLink('currentUserId') userId: number = 0

  @State phone: string = ''
  @State address: string = ''
  @State realName: string = ''
  @State idCard: string = ''
  @State isAuth: boolean = false
  @State role: string = ''

  // ★ 家长绑定相关
  @State boundChildName: string = ''
  @State inputChildName: string = ''

  private BASE_URL = 'http://172.20.10.2:8000';

  onPageShow() {
    this.loadData()
  }

  async loadData() {
    let httpRequest = http.createHttp();
    try {
      let res = await httpRequest.request(`${this.BASE_URL}/login/get_profile/`, {
        method: http.RequestMethod.POST,
        header: {'Content-Type': 'application/json'},
        extraData: { userId: this.userId }
      });
      let data = JSON.parse(res.result as string) as ProfileResponse;
      if (data.answer === 'true') {
        this.phone = data.phone;
        this.address = data.address;
        this.realName = data.realName;
        this.idCard = data.idCard;
        this.isAuth = data.isAuth;
        this.role = data.role;
        this.boundChildName = data.boundChild; // 获取已绑定孩子
      }
    } catch(e) {}
  }

  async save() {
    let httpRequest = http.createHttp();
    try {
      let res = await httpRequest.request(`${this.BASE_URL}/login/update_profile/`, {
        method: http.RequestMethod.POST,
        header: {'Content-Type': 'application/json'},
        extraData: { userId: this.userId, phone: this.phone, address: this.address }
      });
      let data = JSON.parse(res.result as string) as BasicResponse;
      if (data.answer === 'true') promptAction.showToast({ message: '保存成功' });
    } catch(e) { promptAction.showToast({ message: '保存失败' }); }
  }

  // ★ 绑定学生方法
  async bindStudent() {
    if (!this.inputChildName) {
      promptAction.showToast({message: '请输入孩子的用户名'}); return;
    }
    let httpRequest = http.createHttp();
    try {
      let res = await httpRequest.request(`${this.BASE_URL}/login/bind_student/`, {
        method: http.RequestMethod.POST,
        header: {'Content-Type': 'application/json'},
        extraData: { parentId: this.userId, studentName: this.inputChildName }
      });
      let data = JSON.parse(res.result as string) as BasicResponse;
      if (data.answer === 'true') {
        promptAction.showToast({ message: '绑定成功' });
        this.loadData(); // 刷新显示
      } else {
        promptAction.showToast({ message: '绑定失败: ' + data.msg });
      }
    } catch(e) { promptAction.showToast({ message: '网络错误' }); }
  }

  build() {
    Column() {
      // 标题
      Row() {
        Text('<').fontSize(24).padding(10).onClick(() => router.back())
        Text('个人信息').fontSize(18).fontWeight(FontWeight.Bold)
      }.width('100%').backgroundColor(Color.White)

      Column({ space: 1 }) {
        // 头像
        Row() {
          Text('头像').fontSize(16)
          Blank()
          Image($r('app.media.kato')).width(40).height(40).borderRadius(20)
        }.width('100%').padding(15).backgroundColor(Color.White)

        // 手机
        Row() {
          Text('手机号').fontSize(16)
          TextInput({ text: this.phone, placeholder: '请输入' })
            .textAlign(TextAlign.End).backgroundColor(Color.Transparent).layoutWeight(1)
            .onChange((v:string) => this.phone = v)
        }.width('100%').padding({left:15}).backgroundColor(Color.White)

        // 地址
        Row() {
          Text('地址').fontSize(16)
          TextInput({ text: this.address, placeholder: '请输入' })
            .textAlign(TextAlign.End).backgroundColor(Color.Transparent).layoutWeight(1)
            .onChange((v:string) => this.address = v)
        }.width('100%').padding({left:15}).backgroundColor(Color.White)

        // 实名认证
        Row() {
          Text('实名认证').fontSize(16)
          Blank()
          Text(this.isAuth ? (this.realName || '已认证') : '未认证 >')
            .fontColor(this.isAuth ? '#999' : 'red')
        }
        .width('100%').padding(15).backgroundColor(Color.White).margin({top: 10})
        .onClick(() => {
          if (!this.isAuth) router.pushUrl({ url: 'pages/RealNameAuth' })
        })

        // ★★★ 家长专属：绑定孩子区域 ★★★
        if (this.role === 'parent') {
          Column() {
            Text('孩子账号绑定').fontSize(14).fontColor('#666').width('100%').margin({bottom: 10, top: 20})

            if (this.boundChildName) {
              Row() {
                Text('当前绑定: ').fontSize(16)
                Text(this.boundChildName).fontSize(18).fontWeight(FontWeight.Bold).fontColor('#007DFF')
              }.width('100%').padding(15).backgroundColor(Color.White).borderRadius(8)
            } else {
              Row() {
                TextInput({ placeholder: '请输入孩子的登录用户名' })
                  .layoutWeight(1).backgroundColor(Color.White).height(45).borderRadius(8)
                  .onChange((v:string) => this.inputChildName = v)

                Button('绑定').height(45).backgroundColor('#007DFF').margin({left: 10})
                  .onClick(() => this.bindStudent())
              }.width('100%')
              Text('注：绑定后可接收孩子的上课提醒和学习报告').fontSize(12).fontColor('#999').margin({top: 5})
            }
          }.padding(15)
        }

      }.margin({top: 10})

      Button('保存修改').width('90%').height(50).backgroundColor('#007DFF').margin({top: 30})
        .onClick(() => this.save())

    }.width('100%').height('100%').backgroundColor('#F5F5F5')
  }
}