import router from '@ohos.router';
import promptAction from '@ohos.promptAction';
import { GlobalLogger } from '../utils/GlobalLogger';

@Entry
@Component
struct Index {
  @State username: string = '';
  @State password: string = '';
  // 新增：登录时的加载状态
  @State isLoggingIn: boolean = false;

  aboutToAppear() {
    GlobalLogger.init();
    GlobalLogger.info('System', '网关鉴权终端已启动，等待管理员验证...');
  }

  build() {
    // 整体深空灰白背景，突出中间的白色卡片
    Column() {

      Blank().height(70)

      // ==========================================
      // 1. 顶部 Logo 与 标题区
      // ==========================================
      Column() {
        // 圆形 Logo
        Stack() {
          Circle({ width: 80, height: 80 }).fill('#E6F2FF')
          Text('🏠').fontSize(40)
        }.margin({ bottom: 20 })

        Text('智鸿居中控枢纽')
          .fontSize(28)
          .fontWeight(FontWeight.Bolder)
          .fontColor('#111111')
          .letterSpacing(2) // 增加字间距，显得大气

        Text('本地边缘网关安全认证')
          .fontSize(14)
          .fontColor('#888888')
          .margin({ top: 8, bottom: 40 })
      }

      // ==========================================
      // 2. 悬浮登录表单卡片
      // ==========================================
      Column() {

        // 账号输入框 (带图标和圆角灰底)
        Row() {
          Text('👤').fontSize(18).margin({ left: 15, right: 10 })
          TextInput({ placeholder: '请输入管理员账号 (默认: admin)' })
            .backgroundColor(Color.Transparent) // 透明背景，融入 Row
            .layoutWeight(1)
            .height(50)
            .onChange((value: string) => { this.username = value; })
        }
        .width('100%')
        .backgroundColor('#F4F6F9')
        .borderRadius(12)
        .margin({ bottom: 20 })

        // 密码输入框
        Row() {
          Text('🔒').fontSize(18).margin({ left: 15, right: 10 })
          TextInput({ placeholder: '请输入动态密钥 (默认: 123456)' })
            .type(InputType.Password)
            .backgroundColor(Color.Transparent)
            .layoutWeight(1)
            .height(50)
            .onChange((value: string) => { this.password = value; })
        }
        .width('100%')
        .backgroundColor('#F4F6F9')
        .borderRadius(12)
        .margin({ bottom: 35 })

        // 炫酷的渐变蓝阴影按钮
        Button(this.isLoggingIn ? '鉴 权 中 ...' : '安 全 登 录')
          .width('100%')
          .height(50)
          .fontSize(18)
          .fontWeight(FontWeight.Bold)
          .backgroundColor('#007DFF')
          .shadow({ radius: 15, color: 'rgba(0,125,255,0.3)', offsetY: 8 }) // 发光按钮效果
          .onClick(() => {
            if (this.username === 'admin' && this.password === '123456') {
              this.isLoggingIn = true; // 触发 UI 的加载状态
              GlobalLogger.info('Auth', '发起本地安全认证请求...');

              // 加载延迟
              setTimeout(() => {
                this.isLoggingIn = false;
                promptAction.showToast({ message: '鉴权成功，正在接入主控台', duration: 1500 });
                GlobalLogger.info('Auth', '认证通过！路由至控制台首页。');
                router.pushUrl({ url: 'pages/Home' });
              }, 800);
            } else {
              promptAction.showToast({ message: '安全阻断：账号或密钥错误', duration: 2000 });
              GlobalLogger.error('Auth', `非法登录尝试被系统拦截！账号: ${this.username}`);
            }
          })
      }
      .width('85%')
      .padding(30)
      .backgroundColor('#FFFFFF')
      .borderRadius(24) // 大圆角卡片
      .shadow({ radius: 30, color: 'rgba(0,0,0,0.06)', offsetY: 15 }) // 卡片高级弥散阴影

      Blank() // 占据剩余空间

      // ==========================================
      // 3. 底部极客信息
      // ==========================================
      Column() {
        Text('Powered by OpenHarmony 5.0')
          .fontSize(12)
          .fontColor('#BBBBBB')
          .fontFamily('monospace')
        Text('Secure Edge Gateway: GW-MAC-88A9F2')
          .fontSize(10)
          .fontColor('#CCCCCC')
          .fontFamily('monospace')
          .margin({ top: 4 })
      }.margin({ bottom: 30 })

    }
    .width('100%')
    .height('100%')
    .backgroundColor('#F4F6F9') // 淡淡的灰蓝色背景
  }
}