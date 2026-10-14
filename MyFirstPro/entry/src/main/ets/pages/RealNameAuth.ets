import router from '@ohos.router'
import http from '@ohos.net.http'
import promptAction from '@ohos.promptAction'

class BasicResponse {
  answer: string = ''
  msg: string = ''
}

@Entry
@Component
struct RealNameAuth {
  @StorageLink('currentUserId') userId: number = 0
  @StorageLink('currentUserRole') userRole: string = 'student' // 获取角色

  @State realName: string = ''
  @State idCard: string = ''

  // 资质图片相关
  @State qualImage: string = '' // 存Base64
  @State hasImage: boolean = false // 是否已选图片

  private BASE_URL = 'http://172.20.10.2:8000';

  // ★ 模拟一张图片的Base64 (为了方便测试，点击上传时直接用这个)
  private MOCK_IMAGE_BASE64 = 'data:image/png;base64,iVBORw0KGgoAAAANSUhEUgAAADIAAAAyCAYAAAAeP4ixAAAAAXNSR0IArs4c6QAAAARnQU1BAACxjwv8YQUAAAAJcEhZcwAADsMAAA7DAcdvqGQAAACZSURBVGhD7dnBCQAgDAXR9v6L2kVQSvF4Bxb2/74z82R31x7281572M977WE/77WH/bzXHvbzXnvYz3vtYT/vtYf9vNce9vNee9jPe+1hP++1h/281x7281572M977WE/77WH/bzXHvbzXnvYz3vtYT/vtYf9vNce9vNee9jPe+1hP++1h/281x7281572M977WE/77WH/bzXHvbzXnvYzz/tAc6Bvx39vX0WAAAAAElFTkSuQmCC';

  async submit() {
    if (!this.realName || !this.idCard) {
      promptAction.showToast({message:'请填写完整'}); return;
    }

    // 如果是老师，强制要求传图片
    if (this.userRole === 'teacher' && !this.qualImage) {
      promptAction.showToast({message:'教师必须上传资质证书'}); return;
    }

    let httpRequest = http.createHttp();
    try {
      let res = await httpRequest.request(`${this.BASE_URL}/login/real_name_auth/`, {
        method: http.RequestMethod.POST,
        header: {'Content-Type': 'application/json'},
        extraData: {
          userId: this.userId,
          realName: this.realName,
          idCard: this.idCard,
          qualImage: this.qualImage // 传给后端
        }
      });

      let data = JSON.parse(res.result as string) as BasicResponse;
      if (data.answer === 'true') {
        promptAction.showToast({ message: '提交成功！' });
        router.back();
      } else {
        promptAction.showToast({ message: '失败: ' + data.msg });
      }
    } catch(e) { promptAction.showToast({ message: '网络错误' }); }
  }

  // 模拟选择图片
  pickImage() {
    // 实际开发需要调用 filePicker，这里为了作业演示，点击直接模拟选中
    this.qualImage = this.MOCK_IMAGE_BASE64;
    this.hasImage = true;
    promptAction.showToast({ message: '图片选择成功 (模拟)' });
  }

  build() {
    Column() {
      // 标题
      Row() {
        Text('<').fontSize(24).padding(10).onClick(() => router.back())
        Text('实名认证').fontSize(18).fontWeight(FontWeight.Bold)
      }.width('100%').backgroundColor(Color.White)

      Column({ space: 20 }) {
        Text('请填写真实信息').fontColor('red').fontSize(12)

        TextInput({ placeholder: '真实姓名' }).height(50).backgroundColor(Color.White)
          .onChange((v:string) => this.realName = v)

        TextInput({ placeholder: '身份证号' }).height(50).backgroundColor(Color.White)
          .onChange((v:string) => this.idCard = v)

        // ★★★ 教师专属：资质上传区域 ★★★
        if (this.userRole === 'teacher') {
          Column() {
            Text('教师资质认证 (必填)').fontSize(14).fontColor('#333').width('100%').margin({bottom:10})

            // 上传框
            if (this.hasImage) {
              // 显示已选图片 (这里为了防止base64太长导致渲染卡顿，只显示一个图标示意)
              Column() {
                Text('✅ 已选择图片').fontSize(16).fontColor('green').fontWeight(FontWeight.Bold)
                Text('点击重新上传').fontSize(12).fontColor('#999').margin({top:5})
              }
              .width('100%').height(100).backgroundColor('#F0FFF0')
              .justifyContent(FlexAlign.Center)
              .borderRadius(10)
              .onClick(() => this.pickImage())
            } else {
              // 显示加号
              Column() {
                Text('+').fontSize(40).fontColor('#CCC')
                Text('上传教师资格证').fontSize(12).fontColor('#999')
              }
              .width('100%').height(100).backgroundColor(Color.White)
              .border({width:1, style:BorderStyle.Dashed, color:'#CCC'})
              .justifyContent(FlexAlign.Center)
              .borderRadius(10)
              .onClick(() => this.pickImage())
            }
          }.width('100%')
        }

        Button('提交认证').width('100%').height(50).backgroundColor('#007DFF')
          .onClick(() => this.submit())

      }.padding(20)

    }.width('100%').height('100%').backgroundColor('#F5F5F5')
  }
}