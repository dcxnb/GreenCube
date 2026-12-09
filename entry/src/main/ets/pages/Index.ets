/**
 * 概览页 —— 环境仪表盘、设备状态速览、快捷 Mock 场景注入
 */
import { AppState } from '../service/AppState';
import { NavBar } from '../common/NavBar';
import { SensorReading, Device, ActionLog } from '../model/Types';

@Entry
@Component
struct Index {
  @State reading: SensorReading = AppState.getInstance().reading;
  @State devices: Device[] = AppState.getInstance().devices.slice();
  @State logs: ActionLog[] = AppState.getInstance().logs.slice();
  @State timeText: string = '--:--:--';
  private state: AppState = AppState.getInstance();

  private refresh = (): void => {
    this.reading = this.state.reading;
    this.devices = this.state.devices.slice();
    this.logs = this.state.logs.slice();
    this.timeText = this.formatTime(this.reading.timestamp);
  };

  private formatTime(ts: number): string {
    const date = new Date(ts);
    return this.pad(date.getHours()) + ':' + this.pad(date.getMinutes()) + ':' + this.pad(date.getSeconds());
  }

  private pad(value: number): string {
    return value < 10 ? '0' + value.toString() : value.toString();
  }

  aboutToAppear(): void {
    this.state.addListener(this.refresh);
    this.refresh();
  }

  aboutToDisappear(): void {
    this.state.removeListener(this.refresh);
  }

  @Builder
  metricCard(title: string, value: string, unit: string, icon: string, color: string) {
    Column() {
      Row() {
        Text(icon).fontSize(18)
        Text(title).fontSize(13).fontColor('#65756B').margin({ left: 8 })
      }
      .width('100%')
      Text(value).fontSize(26).fontWeight(700).fontColor(color).margin({ top: 10 })
      Text(unit).fontSize(11).fontColor('#9AA99F').margin({ top: 2 })
    }
    .width('46%')
    .padding(14)
    .backgroundColor('#FFFFFF')
    .borderRadius(14)
    .shadow({ radius: 8, color: '#1A2E7D5B', offsetY: 2 })
    .margin({ bottom: 12 })
    .alignItems(HorizontalAlign.Start)
  }

  @Builder
  deviceChip(name: string, isOn: boolean) {
    Row() {
      Text(name).fontSize(12).fontColor('#334A3C')
      Blank()
      Circle().width(8).height(8).fill(isOn ? '#2E7D5B' : '#C7D2CB')
      Text(isOn ? '运行中' : '待机').fontSize(11)
        .fontColor(isOn ? '#2E7D5B' : '#9AA99F').margin({ left: 5 })
    }
    .width('100%')
    .padding(10)
    .backgroundColor('#FFFFFF')
    .borderRadius(10)
    .margin({ bottom: 6 })
  }

  build() {
    Column() {
      Column() {
        Text('绿立方 · 智能温室')
          .fontSize(22).fontWeight(700).fontColor('#1B4332')
        Text('环境监测与规则联动仿真系统')
          .fontSize(12).fontColor('#5C7565').margin({ top: 4 })
        Text('最近更新 ' + this.timeText)
          .fontSize(11).fontColor('#8FA398').margin({ top: 8 })
      }
      .width('100%')
      .padding({ left: 18, right: 18, top: 18, bottom: 14 })
      .backgroundColor('#E8F3EC')

      Scroll() {
        Column() {
          Text('实时环境数据')
            .fontSize(15).fontWeight(600).fontColor('#1B4332')
            .margin({ top: 16, bottom: 10 }).alignSelf(ItemAlign.Start)

          Flex({ wrap: FlexWrap.Wrap, justifyContent: FlexAlign.SpaceBetween }) {
            this.metricCard('空气温度', this.reading.temperature.toFixed(1), '℃', '温', '#D97706')
            this.metricCard('空气湿度', this.reading.humidity.toFixed(1), '%', '湿', '#0284C7')
            this.metricCard('光照强度', this.reading.light.toString(), 'lux', '光', '#CA8A04')
            this.metricCard('CO₂ 浓度', this.reading.co2.toString(), 'ppm', '碳', '#2E7D5B')
          }
          .width('100%')

          Text('快捷场景注入（Mock 数据）')
            .fontSize(15).fontWeight(600).fontColor('#1B4332')
            .margin({ top: 8, bottom: 10 }).alignSelf(ItemAlign.Start)

          Flex({ wrap: FlexWrap.Wrap, justifyContent: FlexAlign.SpaceBetween }) {
            Button('高温 35℃')
              .fontSize(12).width('47%').margin({ bottom: 8 })
              .backgroundColor('#DCF3E6').fontColor('#1B4332')
              .onClick(() => {
                this.state.injectReading({
                  temperature: 35, humidity: 60, light: 12000, co2: 700, timestamp: Date.now()
                });
              })
            Button('低湿 35%')
              .fontSize(12).width('47%').margin({ bottom: 8 })
              .backgroundColor('#DCF3E6').fontColor('#1B4332')
              .onClick(() => {
                this.state.injectReading({
                  temperature: 26, humidity: 35, light: 12000, co2: 700, timestamp: Date.now()
                });
              })
            Button('强光 40000lux')
              .fontSize(12).width('47%').margin({ bottom: 8 })
              .backgroundColor('#DCF3E6').fontColor('#1B4332')
              .onClick(() => {
                this.state.injectReading({
                  temperature: 26, humidity: 60, light: 40000, co2: 700, timestamp: Date.now()
                });
              })
            Button('恢复常态')
              .fontSize(12).width('47%').margin({ bottom: 8 })
              .backgroundColor('#DCF3E6').fontColor('#1B4332')
              .onClick(() => {
                this.state.injectReading({
                  temperature: 26, humidity: 60, light: 12000, co2: 620, timestamp: Date.now()
                });
              })
          }
          .width('100%')

          Text('设备状态速览')
            .fontSize(15).fontWeight(600).fontColor('#1B4332')
            .margin({ top: 8, bottom: 10 }).alignSelf(ItemAlign.Start)

          ForEach(this.devices, (device: Device) => {
            this.deviceChip(device.name, device.isOn)
          }, (device: Device) => device.type)

          Text('最近执行日志')
            .fontSize(15).fontWeight(600).fontColor('#1B4332')
            .margin({ top: 12, bottom: 10 }).alignSelf(ItemAlign.Start)

          ForEach(this.logs.slice(0, 3), (log: ActionLog) => {
            Row() {
              Column() {
                Text(log.ruleName).fontSize(12).fontWeight(500).fontColor('#1B4332')
                Text(log.actionTexts.join('、'))
                  .fontSize(11).fontColor('#6B7C72').margin({ top: 2 })
              }
              .layoutWeight(1)
              .alignItems(HorizontalAlign.Start)
              Text(log.success ? '成功' : '失败')
                .fontSize(11).fontColor(log.success ? '#2E7D5B' : '#C53030')
            }
            .width('100%').padding(10).backgroundColor('#FFFFFF')
            .borderRadius(10).margin({ bottom: 6 })
          }, (log: ActionLog) => log.id)

          Blank().height(20)
        }
        .width('100%')
        .padding({ left: 16, right: 16, bottom: 16 })
      }
      .layoutWeight(1)

      NavBar({ current: 'index' })
    }
    .width('100%')
    .height('100%')
    .backgroundColor('#F4F8F5')
  }
}
