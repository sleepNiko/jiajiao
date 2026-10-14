import router from '@ohos.router'
import http from '@ohos.net.http'
import promptAction from '@ohos.promptAction'

class ChatMsg {
  content: string = ''
  isSelf: boolean = false
  time: string = ''
}
class ChatResp { answer: string = ''; data: ChatMsg[] = [] }

@Entry
@Component
struct ChatPage {
  @StorageLink('currentUserId') userId: number = 0

  // 接收上个页面传来的参数 (老师的ID和名字)
  @State targetId: number = 0
  @State targetName: string = '老师'

  @State msgInput: string = ''
  @State msgList: ChatMsg[] = []
  private timer: number = -1
  private scroller: Scroller = new Scroller()
  private BASE_URL = 'http://172.20.10.2:8000';

  aboutToAppear() {
    let params = router.getParams() as Record<string, Object>;
    if (params) {
      this.targetId = params['targetId'] as number;
      this.targetName = params['targetName'] as string;
    }
    this.refreshMsg();
    // ★★★ 启动轮询：每2秒刷一次新消息 ★★★
    this.timer = setInterval(() => {
      this.refreshMsg();
    }, 2000);
  }

  aboutToDisappear() {
    clearInterval(this.timer); // 退出页面停止轮询
  }

  async refreshMsg() {
    let httpRequest = http.createHttp();
    try {
      let res = await httpRequest.request(`${this.BASE_URL}/login/get_chat_history/`, {
        method: http.RequestMethod.POST,
        header: {'Content-Type': 'application/json'},
        extraData: { senderId: this.userId, receiverId: this.targetId }
      });
      let data = JSON.parse(res.result as string) as ChatResp;
      if (data.answer === 'true') {
        this.msgList = data.data;
      }
    } catch(e) {}
  }

  async send() {
    if (!this.msgInput) return;
    let httpRequest = http.createHttp();
    await httpRequest.request(`${this.BASE_URL}/login/send_chat_msg/`, {
      method: http.RequestMethod.POST,
      header: {'Content-Type': 'application/json'},
      extraData: { senderId: this.userId, receiverId: this.targetId, content: this.msgInput }
    });
    this.msgInput = '';
    this.refreshMsg();
    this.scroller.scrollEdge(Edge.Bottom); // 滚动到底部
  }

  // 模拟音视频通话
  mockCall(type: string) {
    AlertDialog.show({
      title: type === 'voice' ? '语音通话' : '视频通话',
      message: `正在呼叫 ${this.targetName}...\n(模拟功能)`,
      confirm: { value: '挂断', action: () => {} }
    })
  }

  build() {
    Column() {
      // 标题栏
      Row() {
        Text('<').fontSize(24).padding(10).onClick(() => router.back())
        Text(this.targetName).fontSize(18).fontWeight(FontWeight.Bold)
        Blank()
        // ★★★ 语音/视频 按钮 ★★★
        Text('📞').fontSize(20).margin({right:15}).onClick(() => this.mockCall('voice'))
        Text('📹').fontSize(22).margin({right:10}).onClick(() => this.mockCall('video'))
      }.width('100%').backgroundColor('#F0F0F0')

      // 消息列表
      List({ scroller: this.scroller }) {
        ForEach(this.msgList, (item: ChatMsg) => {
          ListItem() {
            if (item.isSelf) {
              // 我发的消息（右边，绿色）
              Row() {
                Blank()
                Text(item.content).fontSize(16).fontColor('black')
                  .padding(10).backgroundColor('#95EC69').borderRadius(8)
                Image($r('app.media.kato')).width(40).height(40).borderRadius(20).margin({left:10})
              }.width('100%').padding(10)
            } else {
              // 对方发的消息（左边，白色）
              Row() {
                // 这里应该用对方头像，简化用默认图
                Image($r('app.media.kato')).width(40).height(40).borderRadius(20).margin({right:10})
                Text(item.content).fontSize(16).fontColor('black')
                  .padding(10).backgroundColor(Color.White).borderRadius(8)
                Blank()
              }.width('100%').padding(10)
            }
          }
        })
      }.layoutWeight(1).backgroundColor('#F5F5F5')

      // 底部输入框
      Row() {
        TextInput({ text: this.msgInput, placeholder: '发送消息...' })
          .layoutWeight(1).backgroundColor(Color.White).height(40)
          .onChange((v:string) => this.msgInput = v)
        Button('发送').height(40).backgroundColor('#007DFF').margin({left:10})
          .onClick(() => this.send())
      }.width('100%').padding(10).backgroundColor('#F0F0F0')
    }
    .width('100%').height('100%')
  }
}