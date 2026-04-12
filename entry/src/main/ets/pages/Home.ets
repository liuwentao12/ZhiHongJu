import router from '@ohos.router';
import { GlobalLogger } from '../utils/GlobalLogger';
import { GatewayCloudService } from '../utils/GatewayCloudService';

@Entry
@Component
struct Home {
  // --- 状态变量保留区 ---
  @State isLightOn: boolean = false;
  @State isCurtainOpen: boolean = false;
  @State isAcOn: boolean = false;
  @State isRobotOn: boolean = false;
  @State isPurifierOn: boolean = true;
  @State pm25Value: number = 18;
  @State isDoorLocked: boolean = true;
  @State doorBattery: number = 82;
  @State gatewayStatus: string = '在线 (云端直连)';

  aboutToAppear() {
    GatewayCloudService.startHeartbeat();
    GlobalLogger.info('UI', '用户进入主控台，渲染全场景智能面板...');
  }

  build() {
    // 💡 外层包一个 Scroll，防止在小屏幕上内容超出被截断
    Scroll() {
      Column() {

        // ==========================================
        // 1. 顶部极简导航栏
        // ==========================================
        Row() {
          Column() {
            Text('欢迎回家, Admin').fontSize(24).fontWeight(FontWeight.Bolder).fontColor('#222222')
            Row() {
              Circle({ width: 8, height: 8 }).fill('#00B33C').margin({ right: 6 })
              Text(`网关状态: ${this.gatewayStatus}`).fontSize(12).fontColor('#888888')
            }.margin({ top: 5 })
          }.alignItems(HorizontalAlign.Start)

          Blank()

          // 图标化操作区
          Row() {
            Text('➕').fontSize(22).margin({ right: 15 }).onClick(() => { router.pushUrl({ url: 'pages/AddDevice' }); })
            Text('⚙️').fontSize(22).margin({ right: 15 }).onClick(() => { router.pushUrl({ url: 'pages/Profile' }); })
            Text('🐛').fontSize(22).margin({ right: 15 }).onClick(() => { router.pushUrl({ url: 'pages/Debug' }); })
            Text('🚪').fontSize(22).onClick(() => { router.back(); })
          }
        }
        .width('100%').padding({ top: 20, left: 20, right: 20, bottom: 10 })

        // ==========================================
        // 2. 室内环境数字看板 (解决页面空洞的核心！)
        // ==========================================
        Row() {
          Column() {
            Text('24.5').fontSize(28).fontWeight(FontWeight.Bold).fontColor('#333333')
            Text('室内温度(℃)').fontSize(12).fontColor('#888888').margin({ top: 5 })
          }.layoutWeight(1)

          Divider().vertical(true).height(40).color('#E0E0E0')

          Column() {
            Text('45.0').fontSize(28).fontWeight(FontWeight.Bold).fontColor('#333333')
            Text('室内湿度(%)').fontSize(12).fontColor('#888888').margin({ top: 5 })
          }.layoutWeight(1)

          Divider().vertical(true).height(40).color('#E0E0E0')

          Column() {
            Text('18').fontSize(28).fontWeight(FontWeight.Bold).fontColor('#00B33C')
            Text('PM2.5 (优)').fontSize(12).fontColor('#888888').margin({ top: 5 })
          }.layoutWeight(1)
        }
        .width('90%').padding(20).margin({ top: 10 })
        .backgroundColor('#FFFFFF').borderRadius(16)
        .shadow({ radius: 20, color: 'rgba(0,0,0,0.03)', offsetY: 8 })

        // ==========================================
        // 3. 快捷情景模式
        // ==========================================
        Column() {
          Text('快捷场景').fontSize(16).fontWeight(FontWeight.Bold).width('100%').margin({ bottom: 15 })
          Row() {
            this.SceneButton('🏡', '回家', '#E6F2FF')
            this.SceneButton('🚶', '离家', '#FFF0E6')
            this.SceneButton('🌙', '睡眠', '#F3E5F5')
            this.SceneButton('🎬', '观影', '#E8F5E9')
          }.width('100%').justifyContent(FlexAlign.SpaceBetween)
        }.width('90%').margin({ top: 25 })

        // ==========================================
        // 4. 智能设备网格卡片
        // ==========================================
        Text('我的设备').fontSize(16).fontWeight(FontWeight.Bold).width('90%').margin({ top: 30, bottom: 10 })

        Grid() {
          // 【智能台灯】
          GridItem() {
            Column() {
              Row() {
                Text('💡').fontSize(24) // 加入视觉大图标
                Blank()
                Toggle({ type: ToggleType.Switch, isOn: this.isLightOn })
                  .onChange((isOn: boolean) => {
                    this.isLightOn = isOn;
                    GlobalLogger.info('Device', `下发指令: 智能台灯 -> ${isOn ? 'ON' : 'OFF'}`);
                  })
              }.width('100%').alignItems(VerticalAlign.Center)
              Text('智能台灯').fontSize(15).fontWeight(FontWeight.Bold).margin({ top: 15 }).alignSelf(ItemAlign.Start)
              Text(this.isLightOn ? '已开启' : '已关闭').fontSize(12).fontColor(this.isLightOn ? '#007DFF' : '#888888').margin({ top: 5 }).alignSelf(ItemAlign.Start)
            }
            .width('100%').padding(15).backgroundColor(this.isLightOn ? '#F0F8FF' : '#FFFFFF').borderRadius(16) // 开启时背景微亮
          }

          // 【智能窗帘】
          GridItem() {
            Column() {
              Row() {
                Text('🪟').fontSize(24)
                Blank()
                Toggle({ type: ToggleType.Switch, isOn: this.isCurtainOpen })
                  .onChange((isOn: boolean) => {
                    this.isCurtainOpen = isOn;
                    GlobalLogger.info('Device', `下发指令: 智能窗帘 -> ${isOn ? 'OPEN' : 'CLOSE'}`);
                  })
              }.width('100%')
              Text('智能窗帘').fontSize(15).fontWeight(FontWeight.Bold).margin({ top: 15 }).alignSelf(ItemAlign.Start)
              Text(this.isCurtainOpen ? '已拉开' : '已闭合').fontSize(12).fontColor(this.isCurtainOpen ? '#007DFF' : '#888888').margin({ top: 5 }).alignSelf(ItemAlign.Start)
            }.width('100%').padding(15).backgroundColor(this.isCurtainOpen ? '#F0F8FF' : '#FFFFFF').borderRadius(16)
          }

          // 【智能空调】
          GridItem() {
            Column() {
              Row() {
                Text('❄️').fontSize(24)
                Blank()
                Text('控制 >').fontSize(13).fontColor('#007DFF').padding({top:5, bottom:5, left:10, right:10}).backgroundColor('#E6F2FF').borderRadius(12)
              }.width('100%')
              Text('智能空调').fontSize(15).fontWeight(FontWeight.Bold).margin({ top: 15 }).alignSelf(ItemAlign.Start)
              Text('制冷 24°C').fontSize(12).fontColor('#007DFF').margin({ top: 5 }).alignSelf(ItemAlign.Start)
            }
            .width('100%').padding(15).backgroundColor('#FFFFFF').borderRadius(16)
            .onClick(() => { router.pushUrl({ url: 'pages/AcDetail' }); })
          }

          // 【空气净化器】
          GridItem() {
            Column() {
              Row() {
                Text('🍃').fontSize(24)
                Blank()
                Toggle({ type: ToggleType.Switch, isOn: this.isPurifierOn }).onChange((isOn: boolean) => { this.isPurifierOn = isOn; })
              }.width('100%')
              Text('空气净化器').fontSize(15).fontWeight(FontWeight.Bold).margin({ top: 15 }).alignSelf(ItemAlign.Start)
              Row() {
                Text(`PM2.5: ${this.isPurifierOn ? this.pm25Value : '--'}`).fontSize(12).fontColor(this.isPurifierOn ? '#00B33C' : '#888888')
              }.margin({ top: 5 }).alignSelf(ItemAlign.Start)
            }.width('100%').padding(15).backgroundColor(this.isPurifierOn ? '#F2FFF5' : '#FFFFFF').borderRadius(16)
          }

          // 【智能门锁】
          GridItem() {
            Column() {
              Row() {
                Text('🚪').fontSize(24)
                Blank()
                Text(`🔋 ${this.doorBattery}%`).fontSize(12).fontColor('#4CAF50')
              }.width('100%')
              Text('入户门锁').fontSize(15).fontWeight(FontWeight.Bold).margin({ top: 15 }).alignSelf(ItemAlign.Start)
              Button(this.isDoorLocked ? '🔒 闭锁' : '🔓 已解')
                .width('100%').height(28).margin({ top: 10 }).fontSize(12)
                .backgroundColor(this.isDoorLocked ? '#F5F5F5' : '#FFEBEE')
                .fontColor(this.isDoorLocked ? '#333333' : '#FF5252')
                .onClick(() => {
                  if (this.isDoorLocked) {
                    this.isDoorLocked = false;
                    setTimeout(() => { this.isDoorLocked = true; }, 5000);
                  }
                })
            }.width('100%').padding(15).backgroundColor('#FFFFFF').borderRadius(16)
          }

          // 【扫地机器人】
          GridItem() {
            Column() {
              Row() {
                Text('🤖').fontSize(24)
                Blank()
                Toggle({ type: ToggleType.Switch, isOn: this.isRobotOn }).onChange((isOn: boolean) => { this.isRobotOn = isOn; })
              }.width('100%')
              Text('扫地机器人').fontSize(15).fontWeight(FontWeight.Bold).margin({ top: 15 }).alignSelf(ItemAlign.Start)
              Text(this.isRobotOn ? '清扫中...' : '待机充电').fontSize(12).fontColor(this.isRobotOn ? '#007DFF' : '#888888').margin({ top: 5 }).alignSelf(ItemAlign.Start)
            }.width('100%').padding(15).backgroundColor(this.isRobotOn ? '#F0F8FF' : '#FFFFFF').borderRadius(16)
          }
        }
        .columnsTemplate('1fr 1fr')
        .columnsGap(15).rowsGap(15)
        .width('90%')

        Blank().height(40) // 底部留白，防止紧贴屏幕边缘
      }
      .width('100%')
    }
    .width('100%')
    .height('100%')
    .backgroundColor('#F5F7F9')
  }

  // 封装快捷场景的按钮组件
  @Builder SceneButton(icon: string, text: string, bgColor: string) {
    Column() {
      Row() { Text(icon).fontSize(20) }
      .width(50).height(50).borderRadius(25).backgroundColor(bgColor).justifyContent(FlexAlign.Center)
      Text(text).fontSize(12).fontColor('#333333').margin({ top: 8 })
    }.onClick(() => {
      GlobalLogger.info('Scene', `执行快捷场景: 一键【${text}】模式`);
    })
  }
}