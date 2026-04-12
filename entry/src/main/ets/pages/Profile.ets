// 文件路径：entry/src/main/ets/pages/Profile.ets
import router from '@ohos.router';
import promptAction from '@ohos.promptAction';

@Entry
@Component
struct Profile {
  @State gatewayMac: string = 'GW-MAC-88A9F2';
  @State isCloudSync: boolean = true;
  @State cacheSize: string = '12.4 MB';

  build() {
    Column() {
      // --- 顶部导航 ---
      Row() {
        Text('< 返回主控台')
          .fontSize(16).fontColor('#007DFF')
          .onClick(() => { router.back(); })
        Blank()
        Text('系统与网关设置').fontSize(20).fontWeight(FontWeight.Bold)
        Blank()
        Text('        ').fontSize(16) // 占位居中
      }.width('100%').padding(20).backgroundColor('#FFFFFF')

      // --- 用户信息区 ---
      Column() {
        Stack() {
          Circle({ width: 80, height: 80 }).fill('#E5E5E5')
          Text('A').fontSize(32).fontColor('#666666').fontWeight(FontWeight.Bold)
        }.width(80).height(80).margin({ top: 20 })
        Text('Admin (超级管理员)').fontSize(22).fontWeight(FontWeight.Bold).margin({ top: 15 })
        Text('已绑定设备：4 台 | 运行天数：32 天').fontSize(14).fontColor('#888888').margin({ top: 5 })
      }.width('100%').padding({ bottom: 20 }).backgroundColor('#FFFFFF')

      // --- 网关硬核设置区 (软著凑图神器) ---
      Column() {
        Text('网关硬件配置').fontSize(14).fontColor('#888888').width('100%').margin({ top: 20, bottom: 10, left: 20 })

        List() {
          ListItem() {
            Row() {
              Text('网关 MAC 地址').fontSize(16)
              Blank()
              Text(this.gatewayMac).fontSize(16).fontColor('#666666')
            }.width('100%').padding(15).backgroundColor('#FFFFFF')
          }
          ListItem() {
            Row() {
              Text('华为云物模型同步').fontSize(16)
              Blank()
              Toggle({ type: ToggleType.Switch, isOn: this.isCloudSync })
                .onChange((isOn: boolean) => {
                  this.isCloudSync = isOn;
                  promptAction.showToast({ message: isOn ? '云端同步已开启' : '已切换至纯本地局域网模式' });
                })
            }.width('100%').padding(15).backgroundColor('#FFFFFF')
          }
          ListItem() {
            Row() {
              Text('系统本地缓存').fontSize(16)
              Blank()
              Text(this.cacheSize).fontSize(16).fontColor('#666666')
            }.width('100%').padding(15).backgroundColor('#FFFFFF')
            .onClick(() => {
              promptAction.showToast({ message: '缓存已清理', duration: 1500 });
              this.cacheSize = '0.0 MB';
            })
          }
        }.divider({ strokeWidth: 1, color: '#F0F0F0' }) // 列表分割线
      }

      Blank() // 挤压到底部

      // --- 危险操作区 ---
      Button('恢复网关出厂设置')
        .width('90%').height(50).backgroundColor('#FF5252').fontSize(18).margin({ bottom: 30 })
        .onClick(() => {
          promptAction.showDialog({
            title: '高风险操作',
            message: '恢复出厂设置将清除所有已绑定的子设备拓扑关系，是否继续？',
            buttons:[ { text: '取消', color: '#007DFF' }, { text: '确认清除', color: '#FF5252' } ]
          });
        })
    }
    .width('100%').height('100%').backgroundColor('#F5F7F9')
  }
}