import router from '@ohos.router'
import http from '@ohos.net.http'
import promptAction from '@ohos.promptAction'

// 接口结构定义
class CoreData { users: number = 0; orders: number = 0; gmv: number = 0; repurchase: number = 0 }
class TutorData { positive: number = 0; accept: number = 0; refund: number = 0 }
class SubjectItem { name: string = ''; value: number = 0 }
class DemandData { subjects: SubjectItem[] = []; price_sensitive: string = '' }
class AnalysisResp { answer: string = ''; core: CoreData = new CoreData(); tutor: TutorData = new TutorData(); demand: DemandData = new DemandData(); ai_msg: string = '' }

@Entry
@Component
struct AnalysisPage {
  // ★★★ 核心修复：把变量拆开，不要用对象，保证 UI 100% 刷新 ★★★
  @State _users: number = 0
  @State _orders: number = 0
  @State _gmv: number = 0
  @State _repurchase: number = 0

  @State _positive: number = 0
  @State _accept: number = 0
  @State _refund: number = 0

  @State _subjects: SubjectItem[] = []
  @State _aiMsg: string = '正在获取数据...'

  private BASE_URL = 'http://172.20.10.2:8000'; // ★ 请确认IP正确

  onPageShow() {
    this.fetchData()
  }

  async fetchData() {
    let req = http.createHttp();
    try {
      let res = await req.request(`${this.BASE_URL}/login/get_analysis_data/`, {
        method: http.RequestMethod.POST,
        header: { 'Content-Type': 'application/json' }
      });

      if (res.responseCode === 200) {
        let d = JSON.parse(res.result as string) as AnalysisResp;
        if (d.answer === 'true') {
          // ★★★ 强制拆解赋值，解决显示为 0 的问题 ★★★
          this._users = d.core.users;
          this._orders = d.core.orders;
          this._gmv = d.core.gmv;
          this._repurchase = d.core.repurchase;

          this._positive = d.tutor.positive;
          this._accept = d.tutor.accept;
          this._refund = d.tutor.refund;

          this._subjects = d.demand.subjects;
          this._aiMsg = d.ai_msg;

          promptAction.showToast({ message: '数据同步成功' });
        }
      }
    } catch(e) {
      this._aiMsg = "网络连接失败，请检查IP";
    }
  }

  build() {
    Column() {
      // 标题栏
      Row() {
        Text('<').fontSize(24).padding(10).onClick(() => router.back())
        Text('AI 智能增值分析').fontSize(18).fontWeight(FontWeight.Bold)
      }.width('100%').backgroundColor(Color.White)

      Scroll() {
        Column() {
          // 1. AI 气泡
          Row() {
            Text('🤖').fontSize(30).margin({right:10})
            Text(this._aiMsg).fontSize(14).fontColor('#333').layoutWeight(1).lineHeight(20)
          }.width('95%').padding(15).backgroundColor('#E3F2FD').borderRadius(10).margin({top: 15})

          // 2. 核心数据 (绑定新变量)
          Text('核心经营数据').fontSize(16).fontWeight(FontWeight.Bold).width('90%').margin({top: 20, bottom: 10})

          Flex({ wrap: FlexWrap.Wrap, justifyContent: FlexAlign.SpaceBetween }) {
            // 用户数
            Column() {
              Text(this._users.toString()).fontSize(20).fontWeight(FontWeight.Bold).fontColor('#007DFF')
              Text('用户增长数').fontSize(12).fontColor('#666').margin({top: 5})
            }.width('45%').padding(15).backgroundColor(Color.White).borderRadius(10).margin(5)

            // 订单数
            Column() {
              Text(this._orders.toString()).fontSize(20).fontWeight(FontWeight.Bold).fontColor('#E65100')
              Text('总订单量').fontSize(12).fontColor('#666').margin({top: 5})
            }.width('45%').padding(15).backgroundColor(Color.White).borderRadius(10).margin(5)

            // GMV
            Column() {
              Text(`¥${this._gmv}`).fontSize(20).fontWeight(FontWeight.Bold).fontColor('#00C853')
              Text('交易总额(GMV)').fontSize(12).fontColor('#666').margin({top: 5})
            }.width('45%').padding(15).backgroundColor(Color.White).borderRadius(10).margin(5)

            // 复购率
            Column() {
              Text(`${this._repurchase}%`).fontSize(20).fontWeight(FontWeight.Bold).fontColor('#FF4D4F')
              Text('复购率').fontSize(12).fontColor('#666').margin({top: 5})
            }.width('45%').padding(15).backgroundColor(Color.White).borderRadius(10).margin(5)
          }.width('95%')

          // 3. 家教分析
          Text('家教表现分析').fontSize(16).fontWeight(FontWeight.Bold).width('90%').margin({top: 20, bottom: 10})
          Column() {
            // 好评率
            Column() {
              Row() { Text('综合好评率').fontSize(14); Blank(); Text(this._positive + '%').fontWeight(FontWeight.Bold).fontColor('#FFC107') }.width('100%').margin({bottom: 5})
              Stack({ alignContent: Alignment.Start }) { Rect().width('100%').height(8).fill('#F0F0F0').radius(4); Rect().width(`${this._positive}%`).height(8).fill('#FFC107').radius(4) }.width('100%')
            }.margin({bottom: 15})

            // 响应率
            Column() {
              Row() { Text('接单响应率').fontSize(14); Blank(); Text(this._accept + '%').fontWeight(FontWeight.Bold).fontColor('#007DFF') }.width('100%').margin({bottom: 5})
              Stack({ alignContent: Alignment.Start }) { Rect().width('100%').height(8).fill('#F0F0F0').radius(4); Rect().width(`${this._accept}%`).height(8).fill('#007DFF').radius(4) }.width('100%')
            }.margin({bottom: 15})

            // 退课率
            Column() {
              Row() { Text('课程退课率').fontSize(14); Blank(); Text(this._refund + '%').fontWeight(FontWeight.Bold).fontColor('#999') }.width('100%').margin({bottom: 5})
              Stack({ alignContent: Alignment.Start }) { Rect().width('100%').height(8).fill('#F0F0F0').radius(4); Rect().width(`${this._refund}%`).height(8).fill('#999').radius(4) }.width('100%')
            }
          }.width('95%').padding(15).backgroundColor(Color.White).borderRadius(10)

          // 4. 学科分布
          Text('热门学科分布').fontSize(16).fontWeight(FontWeight.Bold).width('90%').margin({top: 20, bottom: 10})
          Column() {
            if (this._subjects.length > 0) {
              ForEach(this._subjects, (item: SubjectItem) => {
                Row() {
                  Text(item.name).width(40).fontSize(12).fontColor('#666')
                  Rect().width(`${(item.value / (this._subjects[0].value || 1)) * 60}%`).height(15).fill('#7E57C2').radius(3).margin({left: 10, right: 10})
                  Text(`${item.value}单`).fontSize(12).fontColor('#333')
                }.width('100%').margin({bottom: 12})
              })
            } else { Text('暂无学科数据').fontSize(12).fontColor('#999') }
          }.width('95%').padding(15).backgroundColor(Color.White).borderRadius(10)

          Blank().height(50)
        }
      }.layoutWeight(1)
    }.width('100%').height('100%').backgroundColor('#F5F5F5')
  }
}