import router from '@ohos.router';
import promptAction from '@ohos.promptAction';

@Entry
@Component
struct AcDetail {
  // 定义空调的各项状态变量
  @State currentTemp: number = 24;       // 当前温度
  @State currentMode: string = '制冷';   // 当前模式 (制冷/制热/送风)
  @State windSpeed: string = '中风';     // 风速
  @State isPowerOn: boolean = true;      // 是否开机

  build() {
    Column() {
      // --- 1. 顶部导航栏 ---
      Row() {
        // 返回按钮
        Text('< 返回')
          .fontSize(18)
          .fontColor('#007DFF')
          .onClick(() => {
            router.back(); // 点击返回上一页
          })

        Blank()

        Text('智能空调控制')
          .fontSize(20)
          .fontWeight(FontWeight.Bold)
          .fontColor('#333333')

        Blank()

        // 占位，保持标题居中
        Text('        ').fontSize(18)
      }
      .width('100%')
      .padding(20)
      .backgroundColor('#FFFFFF')

      // --- 2. 核心状态展示区（大表盘） ---
      Column() {
        Text(this.isPowerOn ? this.currentMode + '模式运行中' : '设备已关机')
          .fontSize(16)
          .fontColor(this.isPowerOn ? '#888888' : '#FF5252')
          .margin({ top: 30 })

        // 巨型温度数字
        Row() {
          Text(this.isPowerOn ? this.currentTemp.toString() : '--')
            .fontSize(80)
            .fontWeight(FontWeight.Bolder)
            .fontColor(this.isPowerOn ? (this.currentMode === '制热' ? '#FF6B6B' : '#007DFF') : '#CCCCCC')
          Text('°C')
            .fontSize(30)
            .fontColor(this.isPowerOn ? '#333333' : '#CCCCCC')
            .margin({ top: -30 }) // 让单位靠上一点
        }
        .margin({ top: 20, bottom: 20 })

        Text('当前风速: ' + (this.isPowerOn ? this.windSpeed : '--'))
          .fontSize(18)
          .fontColor('#666666')
      }
      .width('90%')
      .height(280)
      .margin({ top: 20 })
      .backgroundColor('#FFFFFF')
      .borderRadius(20)
      .shadow({ radius: 15, color: 'rgba(0,0,0,0.08)', offsetY: 5 })

      // --- 3. 温度滑动调节区 (Slider) ---
      Column() {
        Row() {
          Text('16°C').fontSize(14).fontColor('#888888')
          Blank()
          Text('30°C').fontSize(14).fontColor('#888888')
        }.width('85%').margin({ top: 30 })

        Slider({
          value: this.currentTemp,
          min: 16,
          max: 30,
          step: 1, // 每次滑动改变 1 度
          style: SliderStyle.OutSet
        })
          .width('90%')
          .blockColor('#007DFF')
          .trackColor('#E5E5E5')
          .selectedColor('#007DFF')
          .showSteps(true)
          .onChange((value: number, mode: SliderChangeMode) => {
            if (this.isPowerOn) {
              this.currentTemp = value; // 核心联动：滑动改变温度变量，上面大字会自动跟着变！
            } else {
              promptAction.showToast({ message: '请先开机', duration: 1500 });
            }
          })
      }

      // --- 4. 模式切换控制面板 (网格按钮) ---
      Row() {
        // 制冷按钮
        Button('❄️ 制冷')
          .width('28%')
          .backgroundColor(this.currentMode === '制冷' && this.isPowerOn ? '#E6F2FF' : '#F5F5F5')
          .fontColor(this.currentMode === '制冷' && this.isPowerOn ? '#007DFF' : '#666666')
          .onClick(() => {
            if (this.isPowerOn) this.currentMode = '制冷';
          })

        Blank()

        // 制热按钮
        Button('🔥 制热')
          .width('28%')
          .backgroundColor(this.currentMode === '制热' && this.isPowerOn ? '#FFF0E6' : '#F5F5F5')
          .fontColor(this.currentMode === '制热' && this.isPowerOn ? '#FF6B6B' : '#666666')
          .onClick(() => {
            if (this.isPowerOn) this.currentMode = '制热';
          })

        Blank()

        // 送风按钮
        Button('🍃 送风')
          .width('28%')
          .backgroundColor(this.currentMode === '送风' && this.isPowerOn ? '#E6FFEA' : '#F5F5F5')
          .fontColor(this.currentMode === '送风' && this.isPowerOn ? '#00B33C' : '#666666')
          .onClick(() => {
            if (this.isPowerOn) this.currentMode = '送风';
          })
      }
      .width('90%')
      .margin({ top: 40 })

      this.Spacer() // 占据剩余空间，把开关机按钮挤到底部

      // --- 5. 底部巨型开关机按钮 ---
      Button(this.isPowerOn ? '关 机' : '开 机')
        .width('90%')
        .height(60)
        .fontSize(22)
        .fontWeight(FontWeight.Bold)
        .backgroundColor(this.isPowerOn ? '#FF5252' : '#007DFF')
        .margin({ bottom: 40 })
        .onClick(() => {
          this.isPowerOn = !this.isPowerOn; // 反转开关机状态
        })

    }
    .width('100%')
    .height('100%')
    .backgroundColor('#F5F7F9')
  }

  // 自定义 Spacer 组件用来占位
  @Builder Spacer() {
    Blank().layoutWeight(1)
  }
}