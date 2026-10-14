import router from '@ohos.router'
import http from '@ohos.net.http'
import promptAction from '@ohos.promptAction'

// 1. 定义通用响应结构
class BasicResponse {
  answer: string = ''
  msg: string = ''
}

@Entry
@Component
struct RechargePage {

  @State amount: string = ''
  @StorageLink('currentUserId') userId: number = 0
  private BASE_URL = 'http://172.20.10.2:8000';
  private moneyList: number[] = [50, 100, 300, 500, 1000, 5000]

  async doRecharge() {
    let val = parseFloat(this.amount);
    if (!val || val <= 0) {
      promptAction.showToast({ message: '请输入正确金额' }); return;
    }

    let httpRequest = http.createHttp();
    try {
      let res = await httpRequest.request(`${this.BASE_URL}/login/recharge/`, {
        method: http.RequestMethod.POST,
        header: { 'Content-Type': 'application/json' },
        extraData: { userId: this.userId, amount: val }
      });

      // ★★★ 核心修复：类型转换 ★★★
      let data = JSON.parse(res.result as string) as BasicResponse;

      if (data.answer === 'true') {
        promptAction.showToast({ message: '充值成功' });
        setTimeout(() => router.back(), 500);
      } else {
        promptAction.showToast({ message: '充值失败: ' + data.msg });
      }
    } catch(e) {
      promptAction.showToast({ message: '网络错误' });
    }
  }

  build() {
    Column() {
      Row() {
        Text('<').fontSize(24).padding(10).onClick(() => router.back())
        Text('账户充值').fontSize(18).fontWeight(FontWeight.Bold)
      }.width('100%')

      Column() {
        Text('充值金额').fontColor('#666').margin({bottom: 10}).width('100%')

        Row() {
          Text('¥').fontSize(30).fontWeight(FontWeight.Bold)
          TextInput({ text: this.amount, placeholder: '0.00' })
            .fontSize(30).fontWeight(FontWeight.Bold)
            .type(InputType.Number)
            .backgroundColor(Color.Transparent)
            .layoutWeight(1)
            .onChange((v: string) => this.amount = v)
        }.border({ width: { bottom: 1 }, color: '#EEE' }).padding({bottom: 5})

        Flex({ wrap: FlexWrap.Wrap, justifyContent: FlexAlign.SpaceBetween }) {
          ForEach(this.moneyList, (m: number) => {
            Button(`¥${m}`)
              .width('30%').margin({ top: 15 })
              .backgroundColor(this.amount === m.toString() ? '#E65100' : '#F0F0F0')
              .fontColor(this.amount === m.toString() ? Color.White : '#333')
              .onClick(() => this.amount = m.toString())
          })
        }.margin({top: 10})

        Button('确认支付').width('100%').height(50).backgroundColor('#E65100').margin({top: 40})
          .onClick(() => this.doRecharge())

      }.padding(20).backgroundColor(Color.White).margin(15).borderRadius(10)

    }.width('100%').height('100%').backgroundColor('#F5F5F5')
  }
}