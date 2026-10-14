import router from '@ohos.router'
import http from '@ohos.net.http'
import promptAction from '@ohos.promptAction'

// =======================
// 1. 数据结构定义
// =======================

class TeacherItem {
  id: number = 0
  name: string = ''
  realName: string = ''
  subject: string = ''
  avatar: string = ''
}

class MessageItem {
  title: string = ''
  content: string = ''
  time: string = ''
}

// 聊天会话
class ContactItem {
  id: number = 0
  name: string = ''
  role: string = ''
  avatar: string = ''
  lastMsg: string = ''
  time: string = ''
}

class OrderItem {
  id: number = 0
  title: string = ''
  amount: number = 0
  time: string = ''
  status: string = ''
  canRefund: boolean = false
}

// =======================
// 2. 接口响应结构定义
// =======================

class TeacherListResp { answer: string = ''; data: TeacherItem[] = [] }
class MessageResp { answer: string = ''; data: MessageItem[] = [] }
class ContactResp { answer: string = ''; data: ContactItem[] = [] }
class OrderResp { answer: string = ''; data: OrderItem[] = [] }
class WalletResp { answer: string = ''; balance: number = 0 }
class BasicResp { answer: string = ''; msg: string = '' }

@Entry
@Component
struct TheMainPage {
  // --- 全局状态 ---
  @StorageLink('currentUserName') userName: string = '游客'
  @StorageLink('currentUserRole') userRole: string = '未登录'
  @StorageLink('currentUserId') userId: number = 0
  @StorageLink('isLogin') isLogin: boolean = false

  // --- 页面内部状态 ---
  @State balance: number = 0.00
  @State teacherList: TeacherItem[] = []
  @State messageList: MessageItem[] = [] // 系统通知
  @State contactList: ContactItem[] = [] // 聊天列表
  @State orderList: OrderItem[] = []     // 订单列表
  @State currentIndex: number = 0

  private BASE_URL = 'http://172.20.10.2:8000'; // 请确保IP正确
  private controller: TabsController = new TabsController()

  // --- 生命周期 ---
  onPageShow() {
    if (this.isLogin && this.userId) {
      this.refreshAllData()
    }
  }

  refreshAllData() {
    this.fetchWallet()
    this.fetchTeachers()
    this.fetchMessages()
    this.fetchContacts()
    this.fetchOrders()
  }

  // =======================
  // 3. 网络请求方法
  // =======================

  // (1) 获取钱包余额
  async fetchWallet() {
    let req = http.createHttp();
    try {
      let res = await req.request(`${this.BASE_URL}/login/get_wallet_info/`, {
        method: http.RequestMethod.POST,
        header: {'Content-Type': 'application/json'},
        extraData: { userId: this.userId }
      });
      let data = JSON.parse(res.result as string) as WalletResp;
      if (data.answer === 'true') this.balance = data.balance;
    } catch(e) {}
  }

  // (2) 获取老师列表
  async fetchTeachers() {
    let req = http.createHttp();
    try {
      let res = await req.request(`${this.BASE_URL}/login/search_teachers/`, {
        method: http.RequestMethod.POST,
        header: {'Content-Type': 'application/json'},
        extraData: { subject: '全部' }
      });
      let data = JSON.parse(res.result as string) as TeacherListResp;
      if (data.answer === 'true') this.teacherList = data.data;
    } catch(e) {}
  }

  // (3) 获取系统通知
  async fetchMessages() {
    let req = http.createHttp();
    try {
      let res = await req.request(`${this.BASE_URL}/login/get_my_messages/`, {
        method: http.RequestMethod.POST,
        header: {'Content-Type': 'application/json'},
        extraData: { userId: this.userId }
      });
      let data = JSON.parse(res.result as string) as MessageResp;
      if (data.answer === 'true') this.messageList = data.data;
    } catch(e) {}
  }

  // (4) 获取聊天列表
  async fetchContacts() {
    let req = http.createHttp();
    try {
      let res = await req.request(`${this.BASE_URL}/login/get_contact_list/`, {
        method: http.RequestMethod.POST,
        header: {'Content-Type': 'application/json'},
        extraData: { userId: this.userId }
      });
      let data = JSON.parse(res.result as string) as ContactResp;
      if (data.answer === 'true') this.contactList = data.data;
    } catch(e) {}
  }

  // (5) 获取订单
  async fetchOrders() {
    let req = http.createHttp();
    try {
      let res = await req.request(`${this.BASE_URL}/login/get_my_orders/`, {
        method: http.RequestMethod.POST,
        header: {'Content-Type': 'application/json'},
        extraData: { userId: this.userId }
      });
      let data = JSON.parse(res.result as string) as OrderResp;
      if (data.answer === 'true') this.orderList = data.data;
    } catch(e) {}
  }

  // (6) 退课请求
  async refundOrder(orderId: number) {
    let req = http.createHttp();
    try {
      let res = await req.request(`${this.BASE_URL}/login/refund_order/`, {
        method: http.RequestMethod.POST,
        header: {'Content-Type': 'application/json'},
        extraData: { orderId: orderId }
      });
      let data = JSON.parse(res.result as string) as BasicResp;
      if (data.answer === 'true') {
        promptAction.showToast({ message: '退课成功，资金已退回余额' });
        this.refreshAllData(); // 刷新所有数据
      } else {
        promptAction.showToast({ message: '退课失败: ' + data.msg });
      }
    } catch(e) {
      promptAction.showToast({ message: '网络错误' });
    }
  }

  // (7) 下单请求
  async buyCourse(teacherName: string, price: number, title: string, days: number) {
    if (this.balance < price) {
      promptAction.showToast({ message: '余额不足，请先充值' });
      return;
    }

    let req = http.createHttp();
    try {
      let res = await req.request(`${this.BASE_URL}/login/create_order/`, {
        method: http.RequestMethod.POST,
        header: {'Content-Type': 'application/json'},
        extraData: {
          userId: this.userId,
          amount: price,
          title: `${title} - ${teacherName}`,
          teacherName: teacherName,
          days: days
        }
      });
      let data = JSON.parse(res.result as string) as BasicResp;
      if (data.answer === 'true') {
        promptAction.showToast({ message: '预约成功！' });
        this.refreshAllData();
      } else {
        promptAction.showToast({ message: '失败: ' + data.msg });
      }
    } catch(e) {
      promptAction.showToast({ message: '网络错误' });
    }
  }

  // =======================
  // 4. 交互逻辑 (弹窗)
  // =======================

  // 步骤1: 选套餐
  showBuyDialog(teacherName: string) {
    if (this.userRole !== 'student' && this.userRole !== 'parent') {
      promptAction.showToast({ message: '仅学生或家长可预约' });
      return;
    }
    ActionSheet.show({
      title: `预约老师：${teacherName}`,
      message: '第一步：请选择课程类型',
      autoCancel: true,
      confirm: { value: '取消', action: () => {} },
      sheets: [
        { title: '单次课程 (¥200)', action: () => this.showTimeDialog(teacherName, 200, '单次课程') },
        { title: '10次套餐 (¥1500) [优惠]', action: () => this.showTimeDialog(teacherName, 1500, '10次套餐') }
      ]
    })
  }

  // 步骤2: 选时间
  showTimeDialog(teacherName: string, price: number, title: string) {
    ActionSheet.show({
      title: '第二步：选择上课时间',
      message: `您选择了: ${title}`,
      autoCancel: true,
      confirm: { value: '取消', action: () => {} },
      sheets: [
        { title: '1天后 (明天)', action: () => this.buyCourse(teacherName, price, title, 1) },
        { title: '2天后 (后天)', action: () => this.buyCourse(teacherName, price, title, 2) },
        { title: '3天后', action: () => this.buyCourse(teacherName, price, title, 3) },
        { title: '1周后', action: () => this.buyCourse(teacherName, price, title, 7) }
      ]
    })
  }

  // =======================
  // 5. 界面构建
  // =======================

  @Builder TabBuilder(title: string, idx: number, icon: string) {
    Column() {
      Text(icon).fontSize(20).margin({top: 5})
      Text(title).fontColor(this.currentIndex === idx ? '#007DFF' : '#999').fontSize(12)
    }
    .width('100%').height(50)
    .backgroundColor(Color.White)
    .onClick(() => {
      this.currentIndex = idx
      this.controller.changeIndex(idx)
    })
  }

  build() {
    Tabs({ barPosition: BarPosition.End, controller: this.controller }) {

      // ----------------------------------------------------------------
      // Tab 1: 首页 (找老师)
      // ----------------------------------------------------------------
      TabContent() {
        Column() {
          Text('名师预约').fontSize(20).fontWeight(FontWeight.Bold).margin({top: 15, bottom: 10})

          if (this.teacherList.length === 0) {
            Text('暂无老师数据').fontColor('#999').margin({top: 50})
          } else {
            List({ space: 10 }) {
              ForEach(this.teacherList, (item: TeacherItem) => {
                ListItem() {
                  Row() {
                    // 头像
                    Image($r('app.media.kato')).width(60).height(60).borderRadius(10)

                    // 信息
                    Column({space: 5}) {
                      Text(item.realName || item.name).fontSize(16).fontWeight(FontWeight.Bold)
                      Text(item.subject).fontSize(12).fontColor('white').backgroundColor('#00C9FF').padding({left:5, right:5, top:2, bottom:2}).borderRadius(4)
                    }
                    .alignItems(HorizontalAlign.Start)
                    .margin({left: 10})
                    .layoutWeight(1)

                    // 按钮组
                    if (this.userRole === 'student' || this.userRole === 'parent') {
                      Column({space: 5}) {
                        // 预约按钮
                        Button('预约').height(26).backgroundColor('#E65100').fontSize(12)
                          .onClick(() => this.showBuyDialog(item.realName || item.name))

                        // 咨询按钮 (跳聊天)
                        Button('咨询').height(26).backgroundColor('#007DFF').fontSize(12)
                          .onClick(() => {
                            router.pushUrl({
                              url: 'pages/ChatPage',
                              params: { targetId: item.id, targetName: item.realName || item.name }
                            })
                          })
                      }
                    }
                  }
                  .width('100%').padding(15).backgroundColor(Color.White).borderRadius(12)
                }
              })
            }
            .width('95%').layoutWeight(1)
          }
        }
        .width('100%').height('100%').backgroundColor('#F5F5F5')
      }.tabBar(this.TabBuilder('首页', 0, '🏠'))

      // ----------------------------------------------------------------
      // Tab 2: 消息 (系统通知 + 聊天列表)
      // ----------------------------------------------------------------
      TabContent() {
        Column() {
          Text('消息中心').fontSize(20).fontWeight(FontWeight.Bold).margin({top: 15, bottom: 10})

          List({ space: 10 }) {
            // 区块1：系统通知
            if (this.messageList.length > 0) {
              ListItem() {
                Column() {
                  Text('系统通知').fontSize(14).fontColor('#666').margin({bottom: 5})
                  ForEach(this.messageList, (msg: MessageItem) => {
                    Column({space: 5}) {
                      Row() {
                        Text(msg.title).fontWeight(FontWeight.Bold)
                        Blank()
                        Text(msg.time).fontSize(12).fontColor('#999')
                      }.width('100%')
                      Text(msg.content).fontSize(14).fontColor('#333')
                    }
                    .width('100%').padding(10).backgroundColor(Color.White).borderRadius(8).margin({bottom: 5})
                  })
                }.alignItems(HorizontalAlign.Start).width('100%')
              }
            }

            // 区块2：最近联系人
            ListItem() {
              Text('最近联系人').fontSize(14).fontColor('#666').margin({top: 10, bottom: 5})
            }

            if (this.contactList.length === 0) {
              ListItem() {
                Text('暂无聊天记录').fontColor('#999').fontSize(12).width('100%').textAlign(TextAlign.Center)
              }
            } else {
              ForEach(this.contactList, (c: ContactItem) => {
                ListItem() {
                  Row() {
                    Image($r('app.media.kato')).width(50).height(50).borderRadius(25)
                    Column({space: 5}) {
                      Row() {
                        Text(c.name).fontSize(16).fontWeight(FontWeight.Bold)
                        Text(c.role === 'teacher' ? ' [老师]' : ' [家长/学生]').fontSize(12).fontColor('#999')
                        Blank()
                        Text(c.time).fontSize(12).fontColor('#AAA')
                      }.width('100%')
                      Text(c.lastMsg).fontSize(14).fontColor('#666').maxLines(1).textOverflow({overflow: TextOverflow.Ellipsis})
                    }
                    .layoutWeight(1).alignItems(HorizontalAlign.Start).margin({left: 10})
                  }
                  .width('100%').padding(15).backgroundColor(Color.White).borderRadius(12)
                  .onClick(() => {
                    // ★ 点击联系人，跳转到聊天页
                    router.pushUrl({
                      url: 'pages/ChatPage',
                      params: { targetId: c.id, targetName: c.name }
                    })
                  })
                }
              })
            }
          }
          .width('95%').layoutWeight(1)
        }
        .width('100%').height('100%').backgroundColor('#F5F5F5')
      }.tabBar(this.TabBuilder('消息', 1, '💬'))

      // ----------------------------------------------------------------
      // Tab 3: 我的 (个人中心 + 订单 + 退课 + AI分析)
      // ----------------------------------------------------------------
      TabContent() {
        Scroll() {
          Column() {
            // 1. 黑金卡片
            Stack({ alignContent: Alignment.TopStart }) {
              Rect().width('90%').height(160).fill('#222').radius(15)
              Row() {
                Image($r('app.media.kato')).width(60).height(60).borderRadius(30)
                Column({space: 5}) {
                  Text(this.userName).fontColor('white').fontSize(20).fontWeight(FontWeight.Bold)
                  Text(this.userRole).fontColor('#AAA').fontSize(12)
                  Text('点击编辑资料 >').fontColor('#00C9FF').fontSize(12).margin({top: 5})
                }
                .alignItems(HorizontalAlign.Start).margin({left: 15})
              }
              .padding({top: 40, left: 20})
              .onClick(() => router.pushUrl({ url: 'pages/UserProfile' }))
            }
            .width('100%').margin({top: 20})

            // 2. 钱包区域
            Column() {
              Row() {
                Text('余额').fontWeight(FontWeight.Bold)
                Blank()
                Text(`¥${this.balance}`).fontColor('red').fontSize(18)
              }.width('100%').padding(15)

              Button('充值').width('90%').backgroundColor('#E65100')
                .onClick(() => router.pushUrl({ url: 'pages/RechargePage' }))
            }
            .width('90%').backgroundColor('white').borderRadius(15).margin({top: 20}).padding({bottom: 15})

            // 3. ★★★ AI 经营分析入口 ★★★
            Row() {
              Row() {
                Text('📊').fontSize(18).margin({right: 10})
                Text('AI 经营分析看板').fontSize(16)
              }
              Blank()
              Text(' > ').fontColor('#999')
            }
            .width('90%').padding(15).backgroundColor(Color.White).borderRadius(10).margin({top: 15})
            .onClick(() => router.pushUrl({ url: 'pages/AnalysisPage' }))

            // 4. 学习报告入口
            Row() {
              Text(this.userRole === 'teacher' ? '写学习报告' : '查看学习报告').fontSize(16)
              Blank()
              Text(' > ').fontColor('#999')
            }
            .width('90%').padding(15).backgroundColor(Color.White).borderRadius(10).margin({top: 15})
            .onClick(() => router.pushUrl({ url: 'pages/FeedbackPage' }))

            // 5. 订单与退课
            Text('我的订单').fontSize(16).fontWeight(FontWeight.Bold).width('90%').margin({top: 20, bottom: 10})

            if (this.orderList.length === 0) {
              Text('暂无订单').fontColor('#999').margin({bottom: 20})
            } else {
              List({ space: 10 }) {
                ForEach(this.orderList, (item: OrderItem) => {
                  ListItem() {
                    Row() {
                      Column({space: 5}) {
                        Text(item.title).fontSize(14).fontWeight(FontWeight.Bold)
                        Text(item.time).fontSize(12).fontColor('#999')

                        if (item.status === 'refunded') {
                          Text('已退款').fontSize(12).fontColor('red')
                        } else {
                          Text('已支付').fontSize(12).fontColor('green')
                        }
                      }
                      .alignItems(HorizontalAlign.Start).layoutWeight(1)

                      Text(`-¥${item.amount}`).fontWeight(FontWeight.Bold).margin({right: 10})

                      // ★ 退课按钮 (仅当 canRefund 为 true 时显示)
                      if (item.canRefund) {
                        Button('退课')
                          .height(26).fontSize(12).backgroundColor('#FF4D4F')
                          .onClick(() => {
                            AlertDialog.show({
                              title: '确认退课',
                              message: '退课后金额将返回余额，确定吗？',
                              primaryButton: { value: '取消', action: () => {} },
                              secondaryButton: { value: '确定', action: () => this.refundOrder(item.id) }
                            })
                          })
                      }
                    }
                    .width('100%').padding(15).backgroundColor(Color.White).borderRadius(12)
                  }
                })
              }
              .width('95%').height(300) // 限制高度，内部滚动
            }

            // 6. 退出登录
            Button('退出登录').width('90%').backgroundColor('#FF4D4F').margin({top: 40, bottom: 50})
              .onClick(() => {
                AppStorage.Set('isLogin', false);
                AppStorage.Set('currentUserId', 0);
                AppStorage.Set('currentUserName', '游客');
                router.back();
              })
          }
          .constraintSize({ minHeight: '100%' })
        }
        .width('100%').height('100%').backgroundColor('#F5F5F5')
      }.tabBar(this.TabBuilder('我的', 2, '👤'))

    }
    .onChange((i) => this.currentIndex = i)
    .backgroundColor(Color.White)
  }
}