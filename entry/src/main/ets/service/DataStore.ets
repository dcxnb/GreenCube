/**
 * 数据持久化服务 —— 基于 Preferences 保存规则、设备状态与执行日志
 * 应用关闭后重启可恢复核心业务数据
 */
import dataPreferences from '@ohos.data.preferences';
import common from '@ohos.app.ability.common';
import { Rule, Device, ActionLog } from '../model/Types';

const PREF_NAME: string = 'greencube_prefs';
const KEY_RULES: string = 'rules';
const KEY_DEVICES: string = 'devices';
const KEY_LOGS: string = 'logs';

export class DataStore {
  private prefs: dataPreferences.Preferences | null = null;

  /** 初始化 Preferences 实例，需传入 Ability 上下文 */
  async init(context: common.Context): Promise<void> {
    this.prefs = await dataPreferences.getPreferences(context, PREF_NAME);
  }

  /** 保存规则列表 */
  async saveRules(rules: Rule[]): Promise<void> {
    if (this.prefs === null) {
      return;
    }
    await this.prefs.put(KEY_RULES, JSON.stringify(rules));
    await this.prefs.flush();
  }

  /** 读取规则列表，解析失败时返回空数组 */
  async loadRules(): Promise<Rule[]> {
    if (this.prefs === null) {
      return [];
    }
    const raw: string = await this.prefs.get(KEY_RULES, '[]') as string;
    try {
      const parsed = JSON.parse(raw) as Rule[];
      return Array.isArray(parsed) ? parsed : [];
    } catch (error) {
      return [];
    }
  }

  /** 保存设备状态 */
  async saveDevices(devices: Device[]): Promise<void> {
    if (this.prefs === null) {
      return;
    }
    await this.prefs.put(KEY_DEVICES, JSON.stringify(devices));
    await this.prefs.flush();
  }

  /** 读取设备状态 */
  async loadDevices(): Promise<Device[]> {
    if (this.prefs === null) {
      return [];
    }
    const raw: string = await this.prefs.get(KEY_DEVICES, '[]') as string;
    try {
      const parsed = JSON.parse(raw) as Device[];
      return Array.isArray(parsed) ? parsed : [];
    } catch (error) {
      return [];
    }
  }

  /** 保存执行日志（最多保留最近50条） */
  async saveLogs(logs: ActionLog[]): Promise<void> {
    if (this.prefs === null) {
      return;
    }
    await this.prefs.put(KEY_LOGS, JSON.stringify(logs.slice(0, 50)));
    await this.prefs.flush();
  }

  /** 读取执行日志，解析失败时返回空数组 */
  async loadLogs(): Promise<ActionLog[]> {
    if (this.prefs === null) {
      return [];
    }
    const raw: string = await this.prefs.get(KEY_LOGS, '[]') as string;
    try {
      const parsed = JSON.parse(raw) as ActionLog[];
      return Array.isArray(parsed) ? parsed : [];
    } catch (error) {
      return [];
    }
  }

  /** 一键保存全部业务数据 */
  async saveAll(rules: Rule[], devices: Device[], logs: ActionLog[]): Promise<void> {
    await this.saveRules(rules);
    await this.saveDevices(devices);
    await this.saveLogs(logs);
  }
}
