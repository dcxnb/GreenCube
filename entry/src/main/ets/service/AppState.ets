/**
 * 全局应用状态 —— 单例，串联仿真器、规则引擎、持久化与 UI 刷新
 */
import common from '@ohos.app.ability.common';
import {
  SensorType, Operator, DeviceType, Command,
  Rule, Device, SensorReading, ActionLog
} from '../model/Types';
import { RuleEngine } from './RuleEngine';
import { DataStore } from './DataStore';
import { EnvironmentSimulator } from './EnvironmentSimulator';

export class AppState {
  private static instance: AppState = new AppState();

  rules: Rule[] = [];
  devices: Device[] = [];
  logs: ActionLog[] = [];
  reading: SensorReading = {
    temperature: 26, humidity: 58, light: 12000, co2: 620, timestamp: Date.now()
  };
  engine: RuleEngine = new RuleEngine();
  store: DataStore = new DataStore();
  simulator: EnvironmentSimulator = new EnvironmentSimulator();

  private listeners: (() => void)[] = [];

  static getInstance(): AppState {
    return AppState.instance;
  }

  addListener(listener: () => void): void {
    this.listeners.push(listener);
  }

  removeListener(listener: () => void): void {
    this.listeners = this.listeners.filter((fn: () => void) => fn !== listener);
  }

  private notify(): void {
    for (const listener of this.listeners) {
      listener();
    }
  }

  /** 应用启动：加载持久化数据，缺省时写入默认规则与设备，启动环境仿真 */
  async init(context: common.Context): Promise<void> {
    await this.store.init(context);

    this.rules = await this.store.loadRules();
    if (this.rules.length === 0) {
      this.rules = this.createDefaultRules();
      await this.store.saveRules(this.rules);
    }

    this.devices = await this.store.loadDevices();
    if (this.devices.length === 0) {
      this.devices = this.createDefaultDevices();
      await this.store.saveDevices(this.devices);
    }

    this.logs = await this.store.loadLogs();
    this.reading = this.simulator.getReading();

    this.simulator.start(3000, (reading: SensorReading) => {
      this.onReading(reading);
    });
    this.onReading(this.reading);
  }

  /** 新读数到达：执行规则 → 更新设备 → 记日志 → 持久化 → 通知 UI */
  private onReading(reading: SensorReading): void {
    this.reading = reading;
    const result = this.engine.execute(this.rules, reading, this.devices);
    this.devices = result.devices;
    if (result.logs.length > 0) {
      this.logs = result.logs.concat(this.logs).slice(0, 50);
    }
    this.notify();
    this.store.saveAll(this.rules, this.devices, this.logs).catch(() => {});
  }

  /** 手动注入读数，立即触发规则（测试与演示入口） */
  injectReading(reading: SensorReading): void {
    this.simulator.inject(reading);
    this.onReading(this.simulator.getReading());
  }

  /** 手动控制设备 */
  toggleDevice(type: DeviceType): void {
    const index: number = this.devices.findIndex((device: Device) => device.type === type);
    if (index >= 0) {
      this.devices[index].isOn = !this.devices[index].isOn;
      this.devices = this.devices.slice();
      this.notify();
      this.store.saveDevices(this.devices).catch(() => {});
    }
  }

  /** 新增或更新规则 */
  saveRule(rule: Rule): void {
    const index: number = this.rules.findIndex((item: Rule) => item.id === rule.id);
    if (index >= 0) {
      this.rules[index] = rule;
    } else {
      this.rules.push(rule);
    }
    this.rules = this.rules.slice();
    this.notify();
    this.store.saveRules(this.rules).catch(() => {});
  }

  /** 删除规则 */
  deleteRule(id: string): void {
    this.rules = this.rules.filter((rule: Rule) => rule.id !== id);
    this.notify();
    this.store.saveRules(this.rules).catch(() => {});
  }

  /** 切换规则启用状态 */
  toggleRule(id: string): void {
    const index: number = this.rules.findIndex((rule: Rule) => rule.id === id);
    if (index >= 0) {
      this.rules[index].enabled = !this.rules[index].enabled;
      this.rules = this.rules.slice();
      this.notify();
      this.store.saveRules(this.rules).catch(() => {});
    }
  }

  /** 清空日志 */
  clearLogs(): void {
    this.logs = [];
    this.notify();
    this.store.saveLogs(this.logs).catch(() => {});
  }

  /** 停止仿真 */
  shutdown(): void {
    this.simulator.stop();
  }

  /** 默认设备列表 */
  createDefaultDevices(): Device[] {
    return [
      { type: DeviceType.FAN, name: '通风风扇', isOn: false, description: '高温时自动排风降温' },
      { type: DeviceType.PUMP, name: '灌溉水泵', isOn: false, description: '低湿时自动补水灌溉' },
      { type: DeviceType.SHUTTER, name: '遮阳帘', isOn: false, description: '强光时自动遮挡' },
      { type: DeviceType.LAMP, name: '补光灯', isOn: false, description: '弱光时自动补光' }
    ];
  }

  /** 默认规则集：覆盖单条件、比较符与设备联动 */
  createDefaultRules(): Rule[] {
    return [
      {
        id: 'rule-temp-high', name: '高温自动通风', enabled: true, priority: 10,
        condition: { sensor: SensorType.TEMPERATURE, operator: Operator.GREATER_THAN, threshold: 30 },
        actions: [{ deviceType: DeviceType.FAN, command: Command.TURN_ON }],
        lastTriggered: 0, triggerCount: 0
      },
      {
        id: 'rule-humid-low', name: '低湿自动灌溉', enabled: true, priority: 8,
        condition: { sensor: SensorType.HUMIDITY, operator: Operator.LESS_THAN, threshold: 40 },
        actions: [{ deviceType: DeviceType.PUMP, command: Command.TURN_ON }],
        lastTriggered: 0, triggerCount: 0
      },
      {
        id: 'rule-light-high', name: '强光自动遮阳', enabled: true, priority: 7,
        condition: { sensor: SensorType.LIGHT, operator: Operator.GREATER_THAN, threshold: 30000 },
        actions: [{ deviceType: DeviceType.SHUTTER, command: Command.TURN_ON }],
        lastTriggered: 0, triggerCount: 0
      },
      {
        id: 'rule-dark-lamp', name: '弱光自动补光', enabled: true, priority: 5,
        condition: { sensor: SensorType.LIGHT, operator: Operator.LESS_THAN, threshold: 5000 },
        actions: [{ deviceType: DeviceType.LAMP, command: Command.TURN_ON }],
        lastTriggered: 0, triggerCount: 0
      },
      {
        id: 'rule-temp-normal', name: '温度回落关风扇', enabled: true, priority: 3,
        condition: { sensor: SensorType.TEMPERATURE, operator: Operator.LESS_EQUAL, threshold: 28 },
        actions: [{ deviceType: DeviceType.FAN, command: Command.TURN_OFF }],
        lastTriggered: 0, triggerCount: 0
      }
    ];
  }
}
