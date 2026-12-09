/**
 * 环境仿真器 —— 使用 Mock 数据模拟温室环境变化
 * 支持自动定时波动、手动注入极端读数（用于测试与演示）
 */
import { SensorReading } from '../model/Types';

export class EnvironmentSimulator {
  private reading: SensorReading = {
    temperature: 26,
    humidity: 58,
    light: 12000,
    co2: 620,
    timestamp: Date.now()
  };
  private timerId: number = -1;
  private tickCount: number = 0;
  private running: boolean = false;

  /** 获取当前读数快照 */
  getReading(): SensorReading {
    return this.reading;
  }

  /** 是否正在运行 */
  isRunning(): boolean {
    return this.running;
  }

  /** 启动定时仿真，intervalMs 为刷新间隔 */
  start(intervalMs: number, onUpdate: (reading: SensorReading) => void): void {
    if (this.running) {
      return;
    }
    this.running = true;
    this.timerId = setInterval(() => {
      this.tick();
      onUpdate(this.reading);
    }, intervalMs);
  }

  /** 停止仿真 */
  stop(): void {
    if (this.timerId >= 0) {
      clearInterval(this.timerId);
    }
    this.timerId = -1;
    this.running = false;
  }

  /** 推进一个时间步：用正弦趋势加随机扰动模拟真实环境 */
  tick(): void {
    this.tickCount++;
    const step: number = this.tickCount;
    const nextTemperature: number = this.clamp(
      this.reading.temperature + Math.sin(step / 6) * 1.6 + (Math.random() - 0.5) * 1.2,
      12, 45
    );
    const nextHumidity: number = this.clamp(
      this.reading.humidity + Math.cos(step / 8) * 1.8 + (Math.random() - 0.5) * 1.0,
      20, 95
    );
    const nextLight: number = this.clamp(
      this.reading.light + Math.sin(step / 10) * 1800 + (Math.random() - 0.5) * 900,
      0, 60000
    );
    const nextCo2: number = this.clamp(
      this.reading.co2 + Math.cos(step / 12) * 45 + (Math.random() - 0.5) * 30,
      350, 1800
    );
    this.reading = {
      temperature: Math.round(nextTemperature * 10) / 10,
      humidity: Math.round(nextHumidity * 10) / 10,
      light: Math.round(nextLight),
      co2: Math.round(nextCo2),
      timestamp: Date.now()
    };
  }

  /** 手动注入一组读数，用于构造边界与异常测试场景 */
  inject(reading: SensorReading): void {
    this.reading = {
      temperature: reading.temperature,
      humidity: reading.humidity,
      light: reading.light,
      co2: reading.co2,
      timestamp: Date.now()
    };
  }

  private clamp(value: number, min: number, max: number): number {
    return Math.max(min, Math.min(max, value));
  }
}
