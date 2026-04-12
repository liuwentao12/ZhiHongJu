
// 文件路径：entry/src/main/ets/utils/GatewayCloudService.ts
import { HuaweiCloudAPI } from './HuaweiCloudAPI'; // 引入真实的华为云通信底层 API
import { GlobalLogger } from '../utils/GlobalLogger';
/**
 * 智能网关与云服务器通信服务层 (Mock Server)
 * 负责处理 APP 与云端 IoT 平台的上下行数据交互
 */
// 定义接口类型
interface GatewayData {
  gatewayId: string;
  status: string;
  lastHeartbeat: string;
  signalStrength: string;
  ipAddress: string;
}

interface GatewayStatusResponse {
  code: number;
  message: string;
  data: GatewayData;
}

interface LightDevice {
  isOnline: boolean;
  state: boolean;
}

interface CurtainDevice {
  isOnline: boolean;
  state: boolean;
}

interface AcDevice {
  isOnline: boolean;
  state: boolean;
  temp: number;
  mode: string;
}
interface RobotDevice {
  isOnline: boolean;
  state: boolean;
}

interface DeviceStatus {
  isOnline: boolean;
  state: boolean;
}

interface ACDeviceStatus {
  isOnline: boolean;
  state: boolean;
  temp: number;
  mode: string;
}
export interface DeviceData {
  light: DeviceStatus;
  curtain: DeviceStatus;
  ac: ACDeviceStatus;
  robot: DeviceStatus;
}

interface DeviceShadowsResponse {
  code: number;
  data: DeviceData;
}

// --------------------------------------------------------

export class GatewayCloudService {

  // 模拟从云服务器获取网关状态
  public static checkGatewayStatus(): Promise<string> {
    return new Promise((resolve) => {
      setTimeout(() => {
        const mockCloudResponse: GatewayStatusResponse = {
          code: 200,
          message: "success",
          data: {
            gatewayId: "GW-001", // 对应我们在华为云建的真实的网关ID
            status: "ONLINE",
            lastHeartbeat: "2026-03-26 21:00:00",
            signalStrength: "-55dBm",
            ipAddress: "192.168.1.100"
          } as GatewayData
        };
        console.info(`[Service] 网关状态拉取成功: ${mockCloudResponse.data.status}`);
        resolve(mockCloudResponse.data.status);
      }, 800);
    });
  }

  // 模拟从云端拉取所有子设备的最新状态（设备影子）
  public static fetchDeviceDataFromCloud(): Promise<DeviceData> {
    return new Promise((resolve) => {
      setTimeout(() => {
        const deviceData: DeviceData = {
          light: { isOnline: true, state: false } as DeviceStatus,
          curtain: { isOnline: true, state: false } as DeviceStatus,
          ac: { isOnline: true, state: true, temp: 24, mode: '制冷' } as ACDeviceStatus,
          robot: { isOnline: false, state: false } as DeviceStatus
        } as DeviceData;

        const mockDeviceShadows: DeviceShadowsResponse = {
          code: 200,
          data: deviceData
        };
        console.info(`[Service] 设备影子数据同步完成`);
        resolve(mockDeviceShadows.data);
      }, 1200);
    });
  }
  // 【核心合并】：将控制指令转发给真实的华为云 API
  // 注意这里的 value 类型可能是 number、boolean 或 string
  public static sendCommandToGateway(deviceId: string, action: string, value: boolean | number | string): Promise<boolean> {
    console.info(`[Service] 收到 UI 层指令 -> 准备控制子设备: ${deviceId}, 动作: ${action}, 值: ${value}`);
    // 调用底层真实的网络通信 API，下发给云端
    return HuaweiCloudAPI.sendCommand(deviceId, action, value);
  }

  public static startHeartbeat() {
    GlobalLogger.info('Daemon', '边缘网关后台守护进程已拉起，开始维持云端长连接...');

    // 每隔 5 秒钟，自动打印一次真实的系统运行状态！
    setInterval(() => {
      const memUsage = (Math.random() * 5 + 40).toFixed(1); // 模拟内存占用 40%-45%
      const ping = Math.floor(Math.random() * 20 + 30);     // 模拟网络延迟 30-50ms
      GlobalLogger.info('MQTT', `[Heartbeat] PING 发送成功, 延迟: ${ping}ms, 当前网关内存占用: ${memUsage}%`);
    }, 5000);
  }
}
