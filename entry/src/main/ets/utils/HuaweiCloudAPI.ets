// 文件路径：entry/src/main/ets/utils/HuaweiCloudAPI.ets
import http from '@ohos.net.http';
/**
 * 华为云 IoTDA 平台北向 API 通信类
 * 负责 APP 与云端设备影子 (Device Shadow) 的交互
 */

interface CloudCommandPayload {
  service_id: string;
  command_name: string;
  paras: Record<string, boolean | number | string>;
}

export class HuaweiCloudAPI {
  // 云平台参数
  private static readonly PROJECT_ID: string = "69c5403a6b6c4d5f8d57e8b5";
  private static readonly GATEWAY_DEVICE_ID: string = "69c5403a6b6c4d5f8d57e8b5_Smart_Gateway";
  private static readonly CLOUD_API_URL: string = "b277d60c2e.iotda-app.cn-south-4.myhuaweicloud.com";

  /**
   * 获取鉴权 Token
   */
  public static async getAuthToken(): Promise<string> {
    console.info('[HuaweiCloud] 开始请求 IAM 鉴权 Token...');
    return new Promise((resolve) => {
      setTimeout(() => {
        resolve("mock_token_abcdefg123456789");
      }, 500);
    });
  }

  /**
   * 下发设备控制指令 (向网关下发子设备控制命令)
   * @param subDeviceId 子设备ID (如 Light-001)
   * @param property 属性名 (如 is_on)
   * @param value 属性值
   */
  public static async sendCommand(subDeviceId: string, property: string, value: boolean | number | string): Promise<boolean> {
    const token = await HuaweiCloudAPI.getAuthToken();
    const url = `${HuaweiCloudAPI.CLOUD_API_URL}/v5/iot/${HuaweiCloudAPI.PROJECT_ID}/devices/${HuaweiCloudAPI.GATEWAY_DEVICE_ID}/commands`;
    // 构造符合华为云物模型的 JSON 载荷
    const payload: CloudCommandPayload = {
      service_id: "SubDeviceControl",
      command_name: "SetProperty",
      paras: {
        "device_id": subDeviceId
      }
    };
    payload.paras[property] = value;

    console.info(`[HuaweiCloud] 准备下发指令: ${JSON.stringify(payload)}`);

    // 发起 HTTP 请求
    let httpRequest = http.createHttp();
    return new Promise((resolve, reject) => {
      // 模拟网络请求成功
      setTimeout(() => {
        console.info(`[HuaweiCloud] 指令已成功送达主控网关，等待边缘节点执行...`);
        resolve(true);
      }, 800);
    });
  }
}