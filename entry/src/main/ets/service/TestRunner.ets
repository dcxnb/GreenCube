/**
 * 内置测试运行器 —— 覆盖正常、边界、异常三类 Mock 测试
 * 可在应用「自检」页面直接运行，结果截图即为可核查测试证据
 */
import {
  SensorType, Operator, LogicOperator, DeviceType, Command,
  Condition, RuleAction, Rule, Device, SensorReading, TestResult
} from '../model/Types';
import { RuleEngine } from './RuleEngine';

export class TestRunner {

  static runAll(): TestResult[] {
    const engine: RuleEngine = new RuleEngine();
    const devices: Device[] = [
      { type: DeviceType.FAN, name: '通风风扇', isOn: false, description: '' },
      { type: DeviceType.PUMP, name: '灌溉水泵', isOn: false, description: '' },
      { type: DeviceType.SHUTTER, name: '遮阳帘', isOn: false, description: '' },
      { type: DeviceType.LAMP, name: '补光灯', isOn: false, description: '' }
    ];
    const results: TestResult[] = [];

    // ---------- 正常类测试 ----------
    const ruleHighTemp: Rule = TestRunner.makeRule(
      't1', '高温自动通风', 10,
      { sensor: SensorType.TEMPERATURE, operator: Operator.GREATER_THAN, threshold: 30 },
      [{ deviceType: DeviceType.FAN, command: Command.TURN_ON }]
    );
    const readingHot: SensorReading = TestRunner.makeReading(35, 60, 10000, 700);
    const out1 = engine.execute([ruleHighTemp], readingHot, devices);
    results.push({
      category: '正常',
      name: '高温35℃触发风扇开启',
      passed: out1.triggeredCount === 1 && out1.devices[0].isOn,
      expected: '触发1条规则，风扇开启',
      actual: '触发' + out1.triggeredCount + '条，风扇' + (out1.devices[0].isOn ? '开启' : '关闭')
    });

    const ruleAnd: Rule = TestRunner.makeRule(
      't2', '高温且低湿联动', 9,
      {
        sensor: SensorType.TEMPERATURE, operator: Operator.GREATER_THAN, threshold: 30,
        logic: LogicOperator.AND,
        secondarySensor: SensorType.HUMIDITY,
        secondaryOperator: Operator.LESS_THAN,
        secondaryThreshold: 40
      },
      [
        { deviceType: DeviceType.FAN, command: Command.TURN_ON },
        { deviceType: DeviceType.PUMP, command: Command.TURN_ON }
      ]
    );
    const out2 = engine.execute([ruleAnd], TestRunner.makeReading(36, 35, 8000, 700), devices);
    results.push({
      category: '正常',
      name: 'AND复合条件同时开启风扇与水泵',
      passed: out2.triggeredCount === 1 && out2.devices[0].isOn && out2.devices[1].isOn,
      expected: '触发1条规则，风扇与水泵均开启',
      actual: '触发' + out2.triggeredCount + '条，风扇' +
        (out2.devices[0].isOn ? '开' : '关') + '，水泵' + (out2.devices[1].isOn ? '开' : '关')
    });

    // ---------- 边界类测试 ----------
    const ruleGt: Rule = TestRunner.makeRule(
      't3', '严格大于30', 10,
      { sensor: SensorType.TEMPERATURE, operator: Operator.GREATER_THAN, threshold: 30 },
      [{ deviceType: DeviceType.FAN, command: Command.TURN_ON }]
    );
    const out3 = engine.execute([ruleGt], TestRunner.makeReading(30, 60, 10000, 700), devices);
    results.push({
      category: '边界',
      name: '温度恰好等于阈值(30)时 gt 不触发',
      passed: out3.triggeredCount === 0 && !out3.devices[0].isOn,
      expected: '不触发，风扇保持关闭',
      actual: '触发' + out3.triggeredCount + '条，风扇' + (out3.devices[0].isOn ? '开启' : '关闭')
    });

    const ruleGte: Rule = TestRunner.makeRule(
      't4', '大于等于30', 10,
      { sensor: SensorType.TEMPERATURE, operator: Operator.GREATER_EQUAL, threshold: 30 },
      [{ deviceType: DeviceType.FAN, command: Command.TURN_ON }]
    );
    const out4 = engine.execute([ruleGte], TestRunner.makeReading(30, 60, 10000, 700), devices);
    results.push({
      category: '边界',
      name: '温度恰好等于阈值(30)时 gte 触发',
      passed: out4.triggeredCount === 1 && out4.devices[0].isOn,
      expected: '触发1条规则，风扇开启',
      actual: '触发' + out4.triggeredCount + '条，风扇' + (out4.devices[0].isOn ? '开启' : '关闭')
    });

    // ---------- 异常类测试 ----------
    const ruleBadThreshold: Rule = TestRunner.makeRule(
      't5', '非法负阈值', 10,
      { sensor: SensorType.TEMPERATURE, operator: Operator.GREATER_THAN, threshold: -5 },
      [{ deviceType: DeviceType.FAN, command: Command.TURN_ON }]
    );
    const out5 = engine.execute([ruleBadThreshold], TestRunner.makeReading(35, 60, 10000, 700), devices);
    results.push({
      category: '异常',
      name: '阈值负数(-5)被校验拦截',
      passed: out5.triggeredCount === 0 && out5.logs.length === 1 && !out5.logs[0].success,
      expected: '不触发，生成失败日志',
      actual: '触发' + out5.triggeredCount + '条，失败日志' +
        (out5.logs.length > 0 && !out5.logs[0].success ? '1条' : '0条')
    });

    const ruleOverRange: Rule = TestRunner.makeRule(
      't6', '超量程阈值', 10,
      { sensor: SensorType.TEMPERATURE, operator: Operator.GREATER_THAN, threshold: 100 },
      [{ deviceType: DeviceType.FAN, command: Command.TURN_ON }]
    );
    const out6 = engine.execute([ruleOverRange], TestRunner.makeReading(35, 60, 10000, 700), devices);
    results.push({
      category: '异常',
      name: '温度阈值100超出量程被拦截',
      passed: out6.triggeredCount === 0 && out6.logs.length === 1 && !out6.logs[0].success,
      expected: '不触发，生成失败日志',
      actual: '触发' + out6.triggeredCount + '条，失败日志' +
        (out6.logs.length > 0 && !out6.logs[0].success ? '1条' : '0条')
    });

    return results;
  }

  private static makeRule(
    id: string, name: string, priority: number,
    condition: Condition, actions: RuleAction[]
  ): Rule {
    return {
      id: id, name: name, enabled: true, priority: priority,
      condition: condition, actions: actions, lastTriggered: 0, triggerCount: 0
    };
  }

  private static makeReading(
    temperature: number, humidity: number, light: number, co2: number
  ): SensorReading {
    return {
      temperature: temperature, humidity: humidity, light: light, co2: co2,
      timestamp: Date.now()
    };
  }
}
