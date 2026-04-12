import router from '@ohos.router';
import promptAction from '@ohos.promptAction';
import { Prompt } from '@kit.ArkUI';
import { GlobalLogger } from '../utils/GlobalLogger';
import { RealGatewayClient } from '../utils/RealGatewayClient';
const gateway = new RealGatewayClient();
@Entry
@Component
struct Index {
  aboutToAppear(): void {
    // 应用一启动，网关底层服务开始连云！
    gateway.connectCloud();
    GlobalLogger.init(); // 激活全局监听
    GlobalLogger.info('System', 'OpenHarmony 网关主程序启动...');
  }
  @State username:string ="";
  @State password:string ="";

  build() {
    Column(){
      Blank().height(100)
      // 2. APP 的 Logo 或 标题
      Text('智鸿居')
        .fontSize(40)
        .fontWeight(FontWeight.Bold)
        .fontColor('#333333')
        .margin({ bottom: 10 })
      Text('全场景智能家居控制中心')
        .fontSize(16)
        .fontColor('#888888')
        .margin({ bottom: 60 })

      TextInput({placeholder:'请输入账号（默认：admin）'})
        .width('80%')
        .height(50)
        .margin({ bottom: 20 })
        .backgroundColor('#FFFFFF')
        .onChange((value: string) => {
          this.username = value; // 当用户输入时，实时保存到变量里
        })

      TextInput({ placeholder: '请输入密码 (默认: 123456)' })
        .type(InputType.Password) // 设置为密码模式（输入会变成小黑点）
        .width('80%')
        .height(50)
        .margin({ bottom: 40 })
        .backgroundColor('#FFFFFF')
        .onChange((value: string) => {
          this.password = value;
        })

      Button("立即登录")
        .width('80%')
        .height(50)
        .fontSize(18)
        .backgroundColor('#007DFF')
        .onClick(()=>{
          // if (this.username ==='admin' && this.password ==='123456') {
            promptAction.showToast({message:'登录成功'});
            router.pushUrl({ url: 'pages/Home' });
          // }else {
          //   promptAction.showToast({message:'账号或密码错误'});
          // }
        })
    }
  }
}