// 1. 基础响应
export class BasicResponse {
  answer: string = ''
  msg: string = ''
  userId: number = 0
  userName: string = ''
  userPhone: string = ''
  userAddress: string = ''
  userRole: string = ''
  // 个人资料字段
  phone: string = ''
  address: string = ''
  realName: string = ''
  idCard: string = ''
  qualDesc: string = ''
  qualImg: string = ''
  avatar: string = ''
  role: string = ''
}

// 2. 路由参数
export class RouterParams {
  id: string = ''
  name: string = ''
  subject: string = ''
  grade: string = ''
}

// 3. 老师信息
export class TeacherInfo {
  id: string = ''
  name: string = ''
  subject: string = ''
  price: number = 0
  avatar: string = ''
}

// 4. 老师列表响应
export class TeacherListResponse {
  answer: string = ''
  data: TeacherInfo[] = []
}

// 5. 订单信息 (已升级支持明细 )
export class OrderInfo {
  id: number = 0
  title: string = ''
  amount: number = 0
  status: string = ''
  otherParty: string = ''
  time: string = ''
  // 新增字段
  classHours: number = 1
  paymentMethod: string = 'wechat'
  orderType: number = 0
}

// 6. 订单列表响应
export class OrderListResponse {
  answer: string = ''
  data: OrderInfo[] = []
}

// 7. 审核/看板相关 (如果你还没做管理员部分可忽略，但建议保留以防报错)
export class AuditTeacherInfo { id:number=0; realName:string=''; qualDesc:string=''; qualImg:string=''; status:number=0; }
export class AuditListResponse { answer:string=''; data:AuditTeacherInfo[]=[]; }
export class DashboardData { totalUsers:number=0; totalOrders:number=0; totalRevenue:number=0; hotSubjects:HotSubject[]=[]; }
export class HotSubject { name:string=''; count:number=0; }
export class DashboardResponse { answer:string=''; data:DashboardData = new DashboardData(); }