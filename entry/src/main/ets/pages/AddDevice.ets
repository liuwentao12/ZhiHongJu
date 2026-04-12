// 文件路径：entry/src/main/ets/pages/AddDevice.ets
import router from '@ohos.router';
import promptAction from '@ohos.promptAction';
import { GlobalLogger } from '../utils/GlobalLogger';
class DiscoveredDevice {
  id: string = '';
  name: string = '';
  mac: string = '';
  icon: string = '';
  protocol: string = '';
}

@Entry
@Component
struct AddDevice {
  @State isScanning: boolean = true;
  @State isBinding: boolean = false;
  @State bindingDeviceId: string = '';
  @State deviceList: DiscoveredDevice[] =[];

  aboutToAppear() {
    GlobalLogger.info('Gateway', '开启局域网 BLE/Zigbee 子设备广播扫描通道...');
    this.startMockScan();
  }

  // 模拟真实的硬件射频扫描延迟
  private startMockScan() {
    this.isScanning = true;
    this.deviceList = []; // 清空旧列表
    
    // 模拟真实的硬件射频扫描延迟
    setTimeout(() => {
      this.isScanning = false;
      this.deviceList =[
        { id: 'dev_01', name: '智能加湿器 Pro', mac: 'BLE-A1:B2:C3', icon: '💦', protocol: 'Bluetooth 5.0' },
        { id: 'dev_02', name: '门窗安防传感器', mac: 'ZIG-88:99:AA', icon: '🧲', protocol: 'Zigbee 3.0' }
      ];
      GlobalLogger.info('Gateway', `扫描完成，捕获到 ${this.deviceList.length} 个未配网子设备广播包。`);
    }, 2500);
  }

  // 模拟向云端发送挂载指令
  private bindDeviceToGateway(device: DiscoveredDevice) {
    this.isBinding = true;
    this.bindingDeviceId = device.id;
    GlobalLogger.info('Cloud', `正在将子设备 [${device.mac}] 挂载至当前主控网关拓扑树...`);

    setTimeout(() => {
      this.isBinding = false;
      this.bindingDeviceId = '';
      promptAction.showToast({ message: '设备绑定成功，已同步至云端', duration: 2000 });
      GlobalLogger.info('Cloud', `设备 [${device.name}] 物模型同步完成，绑定成功！`);

      // 绑定成功后，将该设备从列表中移除
      this.deviceList = this.deviceList.filter(item => item.id !== device.id);

      if (this.deviceList.length === 0) {
        setTimeout(() => { router.back(); }, 1000); // 如果全绑完了，自动退回主页
      }
    }, 1500);
  }

  build() {
    Column() {
      // 1. 顶部导航栏
      Row() {
        Text('< 返回')
          .fontSize(16).fontColor('#007DFF')
          .onClick(() => { router.back(); })
        Blank()
        Text('添加智能子设备').fontSize(18).fontWeight(FontWeight.Bold)
        Blank()
        Text('        ').fontSize(16) // 占位居中
      }.width('100%').padding(15).backgroundColor('#FFFFFF')

      // 2. 扫描动态展示区
      Column() {
        if (this.isScanning) {
          LoadingProgress().width(60).height(60).color('#007DFF')
          Text('网关正在扫描附近未配网的蓝牙/Zigbee设备...')
            .fontSize(14).fontColor('#888888').margin({ top: 20 })
        } else {
          Text('✅ 扫描完成').fontSize(40).margin({ bottom: 10 })
          Text(`已发现 ${this.deviceList.length} 个可接入设备`).fontSize(16).fontColor('#333333').fontWeight(FontWeight.Bold)
        }
      }.width('100%').height(200).justifyContent(FlexAlign.Center).backgroundColor('#FFFFFF').margin({ bottom: 15 })

      // 3. 发现的设备列表
      if (!this.isScanning && this.deviceList.length > 0) {
        Text('附近设备列表').fontSize(14).fontColor('#888888').width('90%').margin({ bottom: 10 })

        List({ space: 15 }) {
          ForEach(this.deviceList, (item: DiscoveredDevice) => {
            ListItem() {
              Row() {
                // 设备图标与信息
                Text(item.icon).fontSize(30).margin({ right: 15 })
                Column() {
                  Text(item.name).fontSize(16).fontWeight(FontWeight.Bold).fontColor('#333333')
                  Text(`协议: ${item.protocol} | MAC: ${item.mac}`).fontSize(12).fontColor('#888888').margin({ top: 5 })
                }.alignItems(HorizontalAlign.Start).layoutWeight(1)

                // 绑定按钮
                if (this.isBinding && this.bindingDeviceId === item.id) {
                  LoadingProgress().width(24).height(24).color('#007DFF')
                } else {
                  Button('连 接')
                    .height(32).fontSize(13).backgroundColor('#007DFF')
                    .onClick(() => { this.bindDeviceToGateway(item); })
                }
              }
              .width('100%').padding(15).backgroundColor('#FFFFFF').borderRadius(12)
              .shadow({ radius: 10, color: 'rgba(0,0,0,0.03)', offsetY: 5 })
            }
          }, (item: DiscoveredDevice) => item.id)
        }.width('90%').layoutWeight(1)
      } else if (!this.isScanning && this.deviceList.length === 0) {
        // 如果没有设备了
        Column() {
          Text('暂无更多可绑定的设备').fontSize(14).fontColor('#BBBBBB')
        }.width('100%').layoutWeight(1).justifyContent(FlexAlign.Center)
      }

    }
    .width('100%')
    .height('100%')
    .backgroundColor('#F5F7F9')
  }
}