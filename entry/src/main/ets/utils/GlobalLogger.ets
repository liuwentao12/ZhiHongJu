export interface LogItem {
  id: number;
  time: string;
  level: string;
  tag: string;
  msg: string;
}

export class GlobalLogger {
  private static logIdCounter = 0;
  private static readonly MAX_LOGS = 100; // 最多保留100条，防止内存溢出

  // 初始化全局日志库 (必须在应用最开始调用)
  public static init() {
    AppStorage.setOrCreate('systemLogs',[]);
  }

  // 核心打印方法
  public static log(level: string, tag: string, msg: string) {
    const now = new Date();
    const timeStr = `${now.getHours().toString().padStart(2, '0')}:${now.getMinutes().toString().padStart(2, '0')}:${now.getSeconds().toString().padStart(2, '0')}.${now.getMilliseconds().toString().padStart(3, '0')}`;
    const newItem: LogItem = {
      id: GlobalLogger.logIdCounter++,
      time: timeStr,
      level: level,
      tag: tag,
      msg: msg
    };

    // 获取当前全局日志
    let currentLogs: LogItem[] = AppStorage.get('systemLogs') ||[];
    currentLogs.push(newItem);
    // 超过上限则剔除最老的日志
    if (currentLogs.length > GlobalLogger.MAX_LOGS) {
      currentLogs.shift();
    }

    // 🚨 核心：重新赋值，触发 ArkTS 的 UI 自动刷新！
    AppStorage.set('systemLogs', [...currentLogs]);

    // 同时在 DevEco Studio 的真实控制台里打印
    if (level === 'ERROR') {
      console.error(`[${tag}] ${msg}`);
    } else {
      console.info(`[${tag}] ${msg}`);
    }
  }
  // 快捷方法
  public static info(tag: string, msg: string) { GlobalLogger.log('INFO', tag, msg); }
  public static warn(tag: string, msg: string) { GlobalLogger.log('WARN', tag, msg); }
  public static error(tag: string, msg: string) { GlobalLogger.log('ERROR', tag, msg); }

  // 清空日志
  public static clear() { AppStorage.set('systemLogs',[]); }
}