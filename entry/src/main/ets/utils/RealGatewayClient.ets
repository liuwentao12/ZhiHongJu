
// 文件路径：entry/src/main/ets/utils/RealGatewayClient.ets
import { MqttAsync, MqttClient, MqttConnectOptions, MqttMessage, MqttResponse, MqttSubscribeOptions } from '@ohos/mqtt';
export class RealGatewayClient {
  private client: MqttClient | null = null;

  // 1. 把你用华为云工具算出来的三个字符串填到这里！！！
  private readonly CLIENT_ID = "替换为_生成的_ClientId";
  private readonly USERNAME = "替换为_你的_DeviceID";
  private readonly PASSWORD = "替换为_生成的_长密文Password";

  // 华为云 MQTT 接入地址 (注意协议是 mqtt://, 端口是 1883)
  private readonly MQTT_URL = "mqtt://b277d60c2e.iotda-device.cn-south-4.myhuaweicloud.com:1883";

  /**
   * 网关启动：连接华为云
   */
  public connectCloud() {
    console.info('[Gateway] 正在初始化真实的 MQTT 连接...');
    // 创建 MQTT 客户端
    this.client = MqttAsync.createMqtt({
      url: this.MQTT_URL,
      clientId: this.CLIENT_ID,
      persistenceType: 1,
      MQTTVersion: 5
    });

    // 配置连接参数
    const connectOptions: MqttConnectOptions = {
      userName: this.USERNAME,
      password: this.PASSWORD,
      connectTimeout: 30,
      MQTTVersion: 5
    };
    // 发起连接
    this.client.connect(connectOptions, (err: Error | null, data: MqttResponse) => {
      if (err) {
        console.error(`[Gateway] ❌ MQTT 连接失败: ${err.message}`);
        return;
      }
      
      console.info('====================================');
      console.info('[Gateway] 🚀 恭喜！Dayu200 网关已成功连接华为云！');
      console.info('====================================');

      // 成功后，立刻订阅华为云下发命令的 Topic (通道)
      this.subscribeCloudCommand();
    });
  }

  /**
   * 订阅云端指令：让网关拥有“听力”
   */
  private subscribeCloudCommand() {
    // 华为云标准的命令下发 Topic 格式 ($oc/devices/{device_id}/sys/commands/#)
    const topic = `$oc/devices/${this.USERNAME}/sys/commands/#`;
    if (this.client) {
      const subscribeOption: MqttSubscribeOptions = {
        topic: topic,
        qos: 0
      } as MqttSubscribeOptions;
      this.client.subscribe(subscribeOption, (err: Error | null, data: MqttResponse) => {
        if (err) {
          console.error(`[Gateway] ❌ 订阅失败: ${err.message}`);
          return;
        }
        console.info(`[Gateway] 🎧 成功订阅云端控制通道，等待下发指令...`);
        
        // 设置消息接收回调
        this.client!.messageArrived((err: Error | null, message: MqttMessage) => {
          if (err) {
            console.error(`[Gateway] ❌ 消息接收失败: ${err.message}`);
            return;
          }
          console.info(`[Gateway] ⚡️ 收到云端指令！`);

          // TODO: 未来在这里解析 JSON，然后去控制 Dayu200 的硬件引脚拉高拉低！
        });
      });
    }
  }
}