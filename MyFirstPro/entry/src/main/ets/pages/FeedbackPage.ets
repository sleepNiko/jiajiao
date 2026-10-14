import router from '@ohos.router'
import http from '@ohos.net.http'
import promptAction from '@ohos.promptAction'

class FeedItem {
  teacher: string = ''
  content: string = ''
  score: number = 0
  time: string = ''
}
class FeedResp { answer: string = ''; data: FeedItem[] = [] }
class BasicResp { answer: string = ''; msg: string = '' }

@Entry
@Component
struct FeedbackPage {
  @StorageLink('currentUserId') userId: number = 0
  @StorageLink('currentUserRole') userRole: string = 'student'

  // 老师写反馈用
  @State studentNameInput: string = ''
  @State contentInput: string = ''
  @State scoreInput: string = ''

  // 家长看反馈用
  @State feedList: FeedItem[] = []

  private BASE_URL = 'http://172.20.10.2:8000';

  onPageShow() {
    if (this.userRole === 'student' || this.userRole === 'parent') {
      this.fetchFeeds()
    }
  }

  // 1. 获取反馈列表
  async fetchFeeds() {
    let req = http.createHttp();
    let res = await req.request(`${this.BASE_URL}/login/get_my_feedbacks/`, {
      method: http.RequestMethod.POST, extraData: { userId: this.userId }
    });
    let d = JSON.parse(res.result as string) as FeedResp;
    if (d.answer === 'true') this.feedList = d.data;
  }

  // 2. 老师提交反馈
  async submitFeed() {
    let req = http.createHttp();
    let res = await req.request(`${this.BASE_URL}/login/create_feedback/`, {
      method: http.RequestMethod.POST, header: {'Content-Type': 'application/json'},
      extraData: {
        teacherId: this.userId,
        studentName: this.studentNameInput,
        content: this.contentInput,
        score: parseInt(this.scoreInput) || 100
      }
    });
    let d = JSON.parse(res.result as string) as BasicResp;
    if (d.answer === 'true') {
      promptAction.showToast({ message: '发送成功' });
      router.back();
    } else {
      promptAction.showToast({ message: '失败: ' + (d.msg || '学生不存在') });
    }
  }

  build() {
    Column() {
      Row() {
        Text('<').fontSize(24).padding(10).onClick(() => router.back())
        Text('学习反馈报告').fontSize(18).fontWeight(FontWeight.Bold)
      }.width('100%').backgroundColor(Color.White)

      // ★★★ 老师视图：写反馈 ★★★
      if (this.userRole === 'teacher') {
        Column({ space: 15 }) {
          Text('发送学习报告').fontSize(18).fontWeight(FontWeight.Bold).margin({top:20})
          TextInput({ placeholder: '学生用户名' }).backgroundColor(Color.White).onChange(v => this.studentNameInput = v)
          TextInput({ placeholder: '本次课堂评分 (0-100)' }).type(InputType.Number).backgroundColor(Color.White).onChange(v => this.scoreInput = v)
          TextArea({ placeholder: '请输入课堂表现分析、建议...' }).height(150).backgroundColor(Color.White).onChange(v => this.contentInput = v)
          Button('发送报告').width('100%').onClick(() => this.submitFeed())
        }.padding(20)
      }
      // ★★★ 家长视图：看列表 ★★★
      else {
        List({ space: 10 }) {
          if (this.feedList.length === 0) {
            ListItem() { Text('暂无反馈报告').width('100%').textAlign(TextAlign.Center).fontColor('#999').margin({top:50}) }
          }
          ForEach(this.feedList, (item: FeedItem) => {
            ListItem() {
              Column({ space: 5 }) {
                Row() {
                  Text(item.teacher + ' 老师').fontWeight(FontWeight.Bold)
                  Blank()
                  Text(item.time).fontColor('#999').fontSize(12)
                }.width('100%')

                Text(`评分: ${item.score}`).fontColor('#E65100').fontWeight(FontWeight.Bold)
                Text(item.content).fontColor('#333').lineHeight(20).margin({top: 5})
              }.width('100%').padding(15).backgroundColor(Color.White).borderRadius(10).alignItems(HorizontalAlign.Start)
            }
          })
        }.width('95%').layoutWeight(1).margin({top: 10})
      }
    }.width('100%').height('100%').backgroundColor('#F5F5F5')
  }
}