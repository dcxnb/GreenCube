/**
 * 规则引擎 —— 本项目的核心业务逻辑
 * 职责：校验规则合法性、求值条件、按优先级执行动作、生成执行日志
 */
import {
  SensorType, Operator, LogicOperator, DeviceType, Command,
  Condition, Rule, Device, SensorReading, ActionLog, ExecutionResult
} from '../model/Types';

export class RuleEngine {

  /** 数值比较：真实执行条件判断 */
  compare(actual: number, op: Operator, threshold: number): boolean {
    switch (op) {
      case Operator.GREATER_THAN:
        return actual > threshold;
      case Operator.LESS_THAN:
        return actual < threshold;
      case Operator.GREATER_EQUAL:
        return actual >= threshold;
      case Operator.LESS_EQUAL:
        return actual <= threshold;
      case Operator.EQUAL:
        return actual === threshold;
      default:
        return false;
    }
  }

  /** 从读数中按传感器类型取值，避免动态下标 */
  getSensorValue(reading: SensorReading, sensor: SensorType): number {
    switch (sensor) {
      case SensorType.TEMPERATURE:
        return reading.temperature;
      case SensorType.HUMIDITY:
        return reading.humidity;
      case SensorType.LIGHT:
        return reading.light;
      case SensorType.CO2:
        return reading.co2;
      default:
        return 0;
    }
  }

  /** 各传感器量程上限，用于异常阈值校验 */
  getSensorMax(sensor: SensorType): number {
    switch (sensor) {
      case SensorType.TEMPERATURE:
        return 80;
      case SensorType.HUMIDITY:
        return 100;
      case SensorType.LIGHT:
        return 100000;
      case SensorType.CO2:
        return 5000;
      default:
        return 100;
    }
  }

  /** 规则合法性校验，返回空字符串表示合法 */
  validateRule(rule: Rule): string {
    if (rule.id.length === 0) {
      return '规则ID为空';
    }
    if (rule.name.length === 0) {
      return '规则名称为空';
    }
    if (!Number.isFinite(rule.condition.threshold)) {
      return '阈值不是有效数字';
    }
    if (rule.condition.threshold < 0) {
      return '阈值不能为负数';
    }
    if (rule.condition.threshold > this.getSensorMax(rule.condition.sensor)) {
      return '阈值超出传感器量程';
    }
    if (rule.actions.length === 0) {
      return '规则未配置任何动作';
    }
    return '';
  }

  /** 条件求值：支持单条件与 AND/OR 双条件组合 */
  evaluateCondition(condition: Condition, reading: SensorReading): boolean {
    const primary: boolean = this.compare(
      this.getSensorValue(reading, condition.sensor),
      condition.operator,
      condition.threshold
    );
    if (condition.logic !== undefined &&
        condition.secondarySensor !== undefined &&
        condition.secondaryOperator !== undefined &&
        condition.secondaryThreshold !== undefined) {
      const secondary: boolean = this.compare(
        this.getSensorValue(reading, condition.secondarySensor),
        condition.secondaryOperator,
        condition.secondaryThreshold
      );
      return condition.logic === LogicOperator.AND ? (primary && secondary) : (primary || secondary);
    }
    return primary;
  }

  /**
   * 执行全部启用规则
   * 处理流程：筛选启用规则 → 按优先级降序 → 合法校验 → 条件求值 → 下发动作 → 记录日志
   */
  execute(rules: Rule[], reading: SensorReading, devices: Device[]): ExecutionResult {
    const logs: ActionLog[] = [];
    const resultDevices: Device[] = [];
    for (const device of devices) {
      resultDevices.push({
        type: device.type,
        name: device.name,
        isOn: device.isOn,
        description: device.description
      });
    }

    const activeRules: Rule[] = rules.filter((rule: Rule) => rule.enabled)
      .sort((a: Rule, b: Rule) => b.priority - a.priority);
    let triggeredCount: number = 0;

    for (const rule of activeRules) {
      const error: string = this.validateRule(rule);
      if (error.length > 0) {
        logs.push({
          id: this.newId(),
          timestamp: reading.timestamp,
          ruleId: rule.id,
          ruleName: rule.name,
          reading: reading,
          actionTexts: ['规则校验失败: ' + error],
          success: false
        });
        continue;
      }

      if (this.evaluateCondition(rule.condition, reading)) {
        triggeredCount++;
        const actionTexts: string[] = [];
        for (const action of rule.actions) {
          const index: number = resultDevices.findIndex(
            (device: Device) => device.type === action.deviceType
          );
          if (index >= 0) {
            const target: Device = resultDevices[index];
            target.isOn = (action.command === Command.TURN_ON);
            actionTexts.push(target.name + (target.isOn ? '开启' : '关闭'));
          } else {
            actionTexts.push('目标设备不存在: ' + action.deviceType);
          }
        }
        rule.lastTriggered = reading.timestamp;
        rule.triggerCount += 1;
        logs.push({
          id: this.newId(),
          timestamp: reading.timestamp,
          ruleId: rule.id,
          ruleName: rule.name,
          reading: reading,
          actionTexts: actionTexts,
          success: true
        });
      }
    }
    return { logs: logs, devices: resultDevices, triggeredCount: triggeredCount };
  }

  /** 生成唯一ID */
  newId(): string {
    return Date.now().toString() + Math.floor(Math.random() * 1000).toString();
  }
}
