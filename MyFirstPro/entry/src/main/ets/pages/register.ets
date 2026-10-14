import router from '@ohos.router'
import promptAction from '@ohos.promptAction'
import http from '@ohos.net.http'

class RegisterReq {
  username: string = ''
  password: string = ''
  role: string = ''
  subject: string = '' // 新增科目字段
}

// 角色选项
interface OptionItem { label: string; value: string; }

@Entry
@Component
struct Register {
  @State username: string = ''
  @State password: string = ''
  @State selectedRoleValue: string = 'student'
  @State selectedSubject: string = '' // 选中的科目

  private BASE_URL = 'http://172.20.10.2:8000';

  private roles: OptionItem[] = [
    { label: '学生', value: 'student' },
    { label: '教师', value: 'teacher' }, // 只有选这个才显示科目
    { label: '家长', value: 'parent' }
  ]

  // 9大科目
  private subjects: string[] = ['语文','数学','英语','物理','化学','生物','政治','历史','地理']

  async sendRegisterRequest() {
    let httpRequest = http.createHttp();

    // 如果是老师，必须选科目
    if (this.selectedRoleValue === 'teacher' && !this.selectedSubject) {
      promptAction.showToast({ message: '请选择任教科目' });
      return;
    }

    let req: RegisterReq = {
      username: this.username,
      password: this.password,
      role: this.selectedRoleValue,
      subject: this.selectedSubject
    };

    try {
      let response = await httpRequest.request(`${this.BASE_URL}/login/register/`, {
        method: http.RequestMethod.POST,
        header: { 'Content-Type': 'application/json' },
        extraData: req
      });
      let res = JSON.parse(response.result as string) as Record<string, Object>;
      if (res['answer'] === 'true') {
        promptAction.showToast({ message: '注册成功' });
        setTimeout(() => router.back(), 1000);
      } else {
        promptAction.showToast({ message: '注册失败: ' + res['msg'] });
      }
    } catch (err) { promptAction.showToast({ message: '网络错误' }); }
  }

  build() {
    Column() {
      Row() {
        Text('<').fontSize(24).onClick(() => router.back())
        Text('注册').fontSize(20).fontWeight(FontWeight.Bold).margin({left:20})
      }.width('100%').padding(20)

      Column({ space: 15 }) {
        // 1. 选身份
        Text('身份选择').width('100%').fontColor('#666')
        Flex({ wrap: FlexWrap.Wrap, justifyContent: FlexAlign.SpaceBetween }) {
          ForEach(this.roles, (role: OptionItem) => {
            Button(role.label).width('30%').height(40)
              .backgroundColor(this.selectedRoleValue === role.value ? '#007DFF' : '#F0F0F0')
              .fontColor(this.selectedRoleValue === role.value ? Color.White : '#333')
              .onClick(() => this.selectedRoleValue = role.value)
          })
        }

        // 2. ★★★ 选科目 (仅老师显示) ★★★
        if (this.selectedRoleValue === 'teacher') {
          Text('任教科目').width('100%').fontColor('#666').margin({top:10})
          Flex({ wrap: FlexWrap.Wrap }) {
            ForEach(this.subjects, (sub: string) => {
              Button(sub).height(30).fontSize(12).margin({right:10, bottom:10})
                .backgroundColor(this.selectedSubject === sub ? '#E65100' : '#F0F0F0')
                .fontColor(this.selectedSubject === sub ? Color.White : '#333')
                .onClick(() => this.selectedSubject = sub)
            })
          }
        }

        // 3. 账号密码
        TextInput({ placeholder: '用户名' }).height(50).backgroundColor('#F5F5F5').onChange(v => this.username = v)
        TextInput({ placeholder: '密码' }).type(InputType.Password).height(50).backgroundColor('#F5F5F5').onChange(v => this.password = v)

        Button('注册').width('100%').height(50).backgroundColor('#007DFF').margin({top: 20})
          .onClick(() => this.sendRegisterRequest())
      }.padding(20)
    }.width('100%').height('100%').backgroundColor(Color.White)
  }
}