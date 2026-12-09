/**
 * 绿立方智能温室 —— 核心数据模型
 * 定义传感器、操作符、设备、规则、执行日志等数据结构
 */

/** 传感器类型 */
export enum SensorType {
  TEMPERATURE = 'temperature',
  HUMIDITY = 'humidity',
  LIGHT = 'light',
  CO2 = 'co2'
}

/** 比较操作符 */
export enum Operator {
  GREATER_THAN = 'gt',
  LESS_THAN = 'lt',
  GREATER_EQUAL = 'gte',
  LESS_EQUAL = 'lte',
  EQUAL = 'eq'
}

/** 复合条件逻辑运算符 */
export enum LogicOperator {
  AND = 'and',
  OR = 'or'
}

/** 设备类型 */
export enum DeviceType {
  FAN = 'fan',
  PUMP = 'pump',
  SHUTTER = 'shutter',
  LAMP = 'lamp'
}

/** 设备控制指令 */
export enum Command {
  TURN_ON = 'on',
  TURN_OFF = 'off'
}

/** 规则触发条件（支持单条件与双条件组合） */
export interface Condition {
  sensor: SensorType;
  operator: Operator;
  threshold: number;
  logic?: LogicOperator;
  secondarySensor?: SensorType;
  secondaryOperator?: Operator;
  secondaryThreshold?: number;
}

/** 规则动作：对指定设备下发指令 */
export interface RuleAction {
  deviceType: DeviceType;
  command: Command;
}

/** 自动化规则 */
export interface Rule {
  id: string;
  name: string;
  enabled: boolean;
  priority: number;
  condition: Condition;
  actions: RuleAction[];
  lastTriggered: number;
  triggerCount: number;
}

/** 设备状态 */
export interface Device {
  type: DeviceType;
  name: string;
  isOn: boolean;
  description: string;
}

/** 传感器读数 */
export interface SensorReading {
  temperature: number;
  humidity: number;
  light: number;
  co2: number;
  timestamp: number;
}

/** 规则执行日志 */
export interface ActionLog {
  id: string;
  timestamp: number;
  ruleId: string;
  ruleName: string;
  reading: SensorReading;
  actionTexts: string[];
  success: boolean;
}

/** 一次规则执行的整体结果 */
export interface ExecutionResult {
  logs: ActionLog[];
  devices: Device[];
  triggeredCount: number;
}

/** 自检测试用例结果 */
export interface TestResult {
  category: string;
  name: string;
  passed: boolean;
  expected: string;
  actual: string;
}
