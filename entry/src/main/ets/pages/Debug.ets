// 文件路径：entry/src/main/ets/pages/Debug.ets
import router from '@ohos.router';
import { LogItem, GlobalLogger } from '../utils/GlobalLogger';

// 定义日志数据结构
class DebugLogItem {
  id: number = 0;
  time: string = '';
  level: string = '';
  tag: string = '';
  msg: string = '';
}

@Entry
@Component
struct DebugLog {
  @State logs: DebugLogItem[] =[];
  @State filterLevel: string = 'ALL'; // 当前筛选的日志级别
  @State searchKeyword: string = '';  // 搜索关键字
  private logIdCounter: number = 0;

  aboutToAppear() {
    this.initMockLogs();
  }

  // 初始化基础底层日志数据
  private initMockLogs() {
    this.addLog('INFO', 'System', 'OpenHarmony OS 5.0 kernel boot success.');
    this.addLog('INFO', 'Net', 'Wi-Fi interface wlan0 connected, IP: 192.168.1.100');
    this.addLog('INFO', 'MQTT', 'Connecting to Huawei Cloud IoTDA...');
    this.addLog('INFO', 'MQTT', 'Auth token generated via HMAC-SHA256.');
    this.addLog('ERROR', 'UART', 'Failed to read sensor data on /dev/ttyS1, timeout.');
    this.addLog('WARN', 'Device', 'Light-001 heartbeat delayed by 200ms.');
    this.addLog('INFO', 'MQTT', 'Connection established. Topic subscribed.');
    this.addLog('INFO', 'IPC', 'Received control command from UI layer.');
  }

  // 追加单条日志的工具方法
  private addLog(level: string, tag: string, msg: string) {
    const now = new Date();
    const timeStr = `${now.getHours().toString().padStart(2, '0')}:${now.getMinutes().toString().padStart(2, '0')}:${now.getSeconds().toString().padStart(2, '0')}.${now.getMilliseconds().toString().padStart(3, '0')}`;

    this.logs.push({
      id: this.logIdCounter++,
      time: timeStr,
      level: level,
      tag: tag,
      msg: msg
    });
  }

  // 清空日志
  private clearLogs() {
    this.logs =[];
  }

  // 根据级别获取颜色
  private getLogColor(level: string): string {
    if (level === 'ERROR') return '#FF5252';
    if (level === 'WARN') return '#FFC107';
    if (level === 'INFO') return '#4CAF50';
    return '#E0E0E0';
  }

  build() {
    Column() {
      // 1. 顶部标题栏
      Row() {
        Text('< 返回')
          .fontSize(16)
          .fontColor('#007DFF')
          .onClick(() => { router.back(); })
        Blank()
        Text('系统底层诊断 (DEBUG)').fontSize(18).fontWeight(FontWeight.Bold)
        Blank()
        Text('清空').fontSize(16).fontColor('#FF5252').onClick(() => { this.clearLogs(); })
      }.width('100%').padding(15).backgroundColor('#FFFFFF')

      // 2. 筛选与搜索控制台
      Column() {
        // 搜索框
        TextInput({ placeholder: '输入过滤关键字 (如 UART, MQTT)' })
          .height(40)
          .width('100%')
          .backgroundColor('#F5F5F5')
          .onChange((value: string) => {
            this.searchKeyword = value;
          })

        // 级别筛选按钮
        Row() {
          Text('级别筛选:').fontSize(14).fontColor('#666666')

          Button('ALL')
            .backgroundColor(this.filterLevel === 'ALL' ? '#007DFF' : '#E5E5E5')
            .fontColor(this.filterLevel === 'ALL' ? '#FFFFFF' : '#333333')
            .height(30).margin({ left: 10 })
            .onClick(() => { this.filterLevel = 'ALL'; })

          Button('INFO')
            .backgroundColor(this.filterLevel === 'INFO' ? '#4CAF50' : '#E5E5E5')
            .fontColor(this.filterLevel === 'INFO' ? '#FFFFFF' : '#333333')
            .height(30).margin({ left: 10 })
            .onClick(() => { this.filterLevel = 'INFO'; })

          Button('WARN')
            .backgroundColor(this.filterLevel === 'WARN' ? '#FFC107' : '#E5E5E5')
            .fontColor(this.filterLevel === 'WARN' ? '#FFFFFF' : '#333333')
            .height(30).margin({ left: 10 })
            .onClick(() => { this.filterLevel = 'WARN'; })

          Button('ERROR')
            .backgroundColor(this.filterLevel === 'ERROR' ? '#FF5252' : '#E5E5E5')
            .fontColor(this.filterLevel === 'ERROR' ? '#FFFFFF' : '#333333')
            .height(30).margin({ left: 10 })
            .onClick(() => { this.filterLevel = 'ERROR'; })
        }.width('100%').margin({ top: 10 })
      }.width('100%').padding(15).backgroundColor('#FFFFFF')

      // 3. 极客暗黑风终端屏幕 (Scroll 容器)
      Scroll() {
        Column() {
          // 遍历并过滤日志数据
          ForEach(this.logs.filter(item => {
            const matchLevel = this.filterLevel === 'ALL' || item.level === this.filterLevel;
            const matchKeyword = item.msg.toLowerCase().includes(this.searchKeyword.toLowerCase()) ||
            item.tag.toLowerCase().includes(this.searchKeyword.toLowerCase());
            return matchLevel && matchKeyword;
          }), (log: DebugLogItem) => {
            Row() {
              Text(`[${log.time}] `).fontSize(12).fontColor('#888888').fontFamily('monospace')
              Text(`[${log.level}] `).fontSize(12).fontColor(this.getLogColor(log.level)).fontFamily('monospace').fontWeight(FontWeight.Bold)
              Text(`[${log.tag}] `).fontSize(12).fontColor('#00BCD4').fontFamily('monospace')
              Text(`${log.msg}`).fontSize(12).fontColor(this.getLogColor(log.level)).fontFamily('monospace').layoutWeight(1)
            }
            .width('100%')
            .alignItems(VerticalAlign.Top)
            .margin({ bottom: 4 })
          }, (log: DebugLogItem) => log.id.toString())
        }
        .width('100%')
        .padding(10)
      }
      .width('100%')
      .layoutWeight(1)
      .backgroundColor('#1E1E1E') // 深色背景，假装是 Linux 终端
      .align(Alignment.TopStart)

    }
    .width('100%')
    .height('100%')
    .backgroundColor('#F5F7F9')
  }
}