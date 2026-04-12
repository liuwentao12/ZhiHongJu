
import router from '@ohos.router';
import promptAction from '@ohos.promptAction';
import { GatewayCloudService, DeviceData } from '../utils/GatewayCloudService'; // 引入刚才写的云端通信服务
import { GlobalLogger } from '../utils/GlobalLogger';
interface ToastOptions {
  message: string;
  duration: number;
}

interface RouterOptions {
  url: string;
}

@Entry
@Component


struct Home {
  // 设备状态
  @State isLightOn: boolean = false;
  @State isCurtainOpen: boolean = false;
  @State isAcOn: boolean = false;
  @State isRobotOn: boolean = false;
  @State isPurifierOn: boolean = true;
  @State pm25Value: number = 18; // PM2.5 传感器数值
  @State isDoorLocked: boolean = true;
  @State doorBattery: number = 82; // 门锁剩余电量
  // 新增：云端与网关状态变量
  @State isLoadingData: boolean = true;    // 是否正在从云端拉取数据
  @State gatewayStatus: string = '连接中...'; // 智能网关的在线状态

  // 生命周期函数：页面即将显示时触发
  aboutToAppear() {
    // 启动后台心跳！
    GatewayCloudService.startHeartbeat();
    // 1. 模拟请求云端，获取网关状态
    GatewayCloudService.checkGatewayStatus().then((status) => {
      this.gatewayStatus = status === 'ONLINE' ? '在线 (云端直连)' : '离线';
    });
    // 2. 模拟拉取网关上报到云端的设备最新数据
    GatewayCloudService.fetchDeviceDataFromCloud().then((data: DeviceData) => {
      // 数据拉取成功，更新 UI 状态
      this.isLightOn = data.light.state;
      this.isCurtainOpen = data.curtain.state;
      this.isAcOn = data.ac.state;
      this.isRobotOn = data.robot.state;

      // 关闭加载动画
      this.isLoadingData = false;
      GlobalLogger.info('UI', '用户进入主控台，开始拉取华为云设备影子...');
    });
  }

  // 封装一个下发指令的通用函数
  controlDeviceViaCloud(deviceId: string, value: boolean) {
    // 调用云端服务下发指令
    GatewayCloudService.sendCommandToGateway(deviceId, 'SWITCH', value)
      .then(() => {
        promptAction.showToast({ message: '指令已通过云端下发至网关', duration: 1500 } as ToastOptions);
      })
      .catch(() => {
        promptAction.showToast({ message: '网络异常，网关响应超时', duration: 2000 } as ToastOptions);
      });
  }

  build() {
    Column() {
      // --- 1. 顶部欢迎和网关状态栏 ---
      Row() {
        Column() {
          Text('欢迎回家，Admin')
            .fontSize(22).fontWeight(FontWeight.Bold).fontColor('#333333')

          Row() {
            // 绿点表示在线
            Circle({ width: 8, height: 8 }).fill(this.gatewayStatus.includes('在线') ? '#00B33C' : '#FF5252')
              .margin({ right: 5 })
            Text(`智能网关状态: ${this.gatewayStatus}`)
              .fontSize(14).fontColor('#888888')
          }.margin({ top: 8 })
        }
        .alignItems(HorizontalAlign.Start)
        Button('设置').fontSize(14).backgroundColor('#007DFF').width(60).height(30)
          .onClick(() => { router.pushUrl({ url: 'pages/Profile' } as RouterOptions); })
          .margin({ right: 10 })
        Button('调试').fontSize(14).backgroundColor('#FFA30EF3').width(60).height(30)
          .onClick(() => { router.pushUrl({ url: 'pages/Debug' } as RouterOptions); })
          .margin({ right: 10 })
        Button('退出').fontSize(14).backgroundColor('#FF5252').width(60).height(30)
          .onClick(() => { router.clear(); router.pushUrl({ url: 'pages/Index' } as RouterOptions); })
      }
      .width('100%').padding(20).backgroundColor('#FFFFFF')
      .shadow({ radius: 10, color: 'rgba(0,0,0,0.05)', offsetY: 5 })

      // --- 2. 核心区：判断是否在加载云端数据 ---
      if (this.isLoadingData) {
        // 如果正在加载，显示 Loading 动画
        Column() {
          LoadingProgress().width(60).height(60).color('#007DFF')
          Text('正在通过云端同步网关数据...')
            .fontSize(16).fontColor('#666666').margin({ top: 15 })
        }
        .width('100%').layoutWeight(1).justifyContent(FlexAlign.Center)
      } else {
        // 数据加载完毕，显示设备网格
        Grid() {
          // 【设备 1：智能台灯】(常规开关型)
          GridItem() {
            Column() {
              Row() {
                Text('智能台灯').fontSize(16).fontWeight(FontWeight.Bold)
                Blank()
                Toggle({ type: ToggleType.Switch, isOn: this.isLightOn })
                  .onChange((isOn: boolean) => {
                    this.isLightOn = isOn;
                    GlobalLogger.info('Device', `下发指令: 智能台灯 -> ${isOn ? 'ON' : 'OFF'}`);
                  })
              }.width('100%')
              Text(this.isLightOn ? '状态：已开启' : '状态：已关闭')
                .fontSize(13).fontColor(this.isLightOn ? '#007DFF' : '#888888').margin({ top: 15 }).alignSelf(ItemAlign.Start)
            }.width('100%').padding(15).backgroundColor('#FFFFFF').borderRadius(12)
          }

          // 【设备 2：智能窗帘】(常规开关型)
          GridItem() {
            Column() {
              Row() {
                Text('智能窗帘').fontSize(16).fontWeight(FontWeight.Bold)
                Blank()
                Toggle({ type: ToggleType.Switch, isOn: this.isCurtainOpen })
                  .onChange((isOn: boolean) => {
                    this.isCurtainOpen = isOn;
                    GlobalLogger.info('Device', `下发指令: 智能窗帘 -> ${isOn ? 'OPEN' : 'CLOSE'}`);
                  })
              }.width('100%')
              Text(this.isCurtainOpen ? '状态：已拉开' : '状态：已闭合')
                .fontSize(13).fontColor(this.isCurtainOpen ? '#007DFF' : '#888888').margin({ top: 15 }).alignSelf(ItemAlign.Start)
            }.width('100%').padding(15).backgroundColor('#FFFFFF').borderRadius(12)
          }

          // 【设备 3：智能空调】(极简入口型 - 引导去详情页)
          GridItem() {
            Column() {
              Row() {
                Text('智能空调').fontSize(16).fontWeight(FontWeight.Bold)
                Blank()
                Text('详情 >').fontSize(14).fontColor('#007DFF') // 换成文字引导，避免跟开关搞混
              }.width('100%')

              Text('运行中 · 制冷 24°C')
                .fontSize(13).fontColor('#007DFF').margin({ top: 15 }).alignSelf(ItemAlign.Start)
            }
            .width('100%').padding(15).backgroundColor('#FFFFFF').borderRadius(12)
            .onClick(() => {
              GlobalLogger.info('UI', '用户点击智能空调，路由跳转至高级控制面板');
              router.pushUrl({ url: 'pages/AcDetail' });
            })
          }

          // 【设备 4：空气净化器】(数据驱动型 - 实时展示 PM2.5 并改变颜色)
          GridItem() {
            Column() {
              Row() {
                Text('空气净化器').fontSize(16).fontWeight(FontWeight.Bold)
                Blank()
                Toggle({ type: ToggleType.Switch, isOn: this.isPurifierOn })
                  .onChange((isOn: boolean) => {
                    this.isPurifierOn = isOn;
                    GlobalLogger.info('Device', `空气净化器 -> ${isOn ? 'ON' : 'OFF'}`);
                  })
              }.width('100%')

              // 模拟动态数值展示
              Row() {
                Text('PM2.5: ').fontSize(12).fontColor('#888888')
                Text(this.isPurifierOn ? `${this.pm25Value}` : '--')
                  .fontSize(18).fontWeight(FontWeight.Bolder)
                  .fontColor(this.isPurifierOn ? '#00B33C' : '#CCCCCC') // 绿色代表空气好
                Text(' 优').fontSize(12).fontColor(this.isPurifierOn ? '#00B33C' : '#CCCCCC').margin({ left: 5 })
              }.margin({ top: 10 }).alignSelf(ItemAlign.Start)
            }.width('100%').padding(15).backgroundColor('#FFFFFF').borderRadius(12)
          }

          // 【设备 5：智能门锁】(动作安防型 - 无开关，只有电量和点按开锁按钮)
          GridItem() {
            Column() {
              Row() {
                Text('智能门锁').fontSize(16).fontWeight(FontWeight.Bold)
                Blank()
                // 独有的电池电量显示
                Text(`🔋 ${this.doorBattery}%`).fontSize(12).fontColor('#4CAF50')
              }.width('100%')

              // 独有的交互：不给 Toggle，给一个防误触的点按按钮
              Button(this.isDoorLocked ? '🔒 点击开锁' : '🔓 已解锁')
                .width('100%').height(30).margin({ top: 10 })
                .fontSize(13)
                .backgroundColor(this.isDoorLocked ? '#F5F5F5' : '#E6FFEA')
                .fontColor(this.isDoorLocked ? '#333333' : '#00B33C')
                .onClick(() => {
                  if (this.isDoorLocked) {
                    this.isDoorLocked = false;
                    GlobalLogger.warn('Security', '安全警报：智能门锁被远程下发解锁指令！');

                    // 模拟门锁开门后，5秒自动落锁的真实物理逻辑！
                    setTimeout(() => {
                      this.isDoorLocked = true;
                      GlobalLogger.info('Security', '智能门锁已自动执行超时物理落锁。');
                    }, 5000);
                  }
                })
            }.width('100%').padding(15).backgroundColor('#FFFFFF').borderRadius(12)
          }

          // 【设备 6：扫地机器人】(常规开关型)
          GridItem() {
            Column() {
              Row() {
                Text('扫地机器人').fontSize(16).fontWeight(FontWeight.Bold)
                Blank()
                Toggle({ type: ToggleType.Switch, isOn: this.isRobotOn })
                  .onChange((isOn: boolean) => {
                    this.isRobotOn = isOn;
                    GlobalLogger.info('Device', `扫地机器人 -> ${isOn ? '开始清扫' : '回充'}`);
                  })
              }.width('100%')
              Text(this.isRobotOn ? '状态：全屋清扫中...' : '状态：待机充电中')
                .fontSize(13).fontColor(this.isRobotOn ? '#007DFF' : '#888888').margin({ top: 15 }).alignSelf(ItemAlign.Start)
            }.width('100%').padding(15).backgroundColor('#FFFFFF').borderRadius(12)
          }

        }
        .columnsTemplate('1fr 1fr') // 保持两列网格
        .columnsGap(15)
        .rowsGap(15)
        .padding(20)
        .width('100%')
        .layoutWeight(1)
      }
    }
    .width('100%').height('100%').backgroundColor('#F5F7F9')
  }
}