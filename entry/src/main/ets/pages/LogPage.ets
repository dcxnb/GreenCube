import { AppState } from '../service/AppState';
import { NavBar } from '../common/NavBar';
import { ActionLog } from '../model/Types';

@Entry
@Component
struct LogPage {
  @State logs: ActionLog[] = AppState.getInstance().logs.slice();
  private state: AppState = AppState.getInstance();

  private refresh = (): void => {
    this.logs = this.state.logs.slice();
  };

  private pad(value: number): string {
    return value < 10 ? '0' + value.toString() : value.toString();
  }

  private formatTime(ts: number): string {
    const date = new Date(ts);
    return this.pad(date.getHours()) + ':' + this.pad(date.getMinutes()) + ':' +
      this.pad(date.getSeconds());
  }

  aboutToAppear(): void {
    this.state.addListener(this.refresh);
    this.refresh();
  }

  aboutToDisappear(): void {
    this.state.removeListener(this.refresh);
  }

  build() {
    Column() {
      Row() {
        Column() {
          Text('执行日志').fontSize(22).fontWeight(700).fontColor('#1B4332')
          Text('规则触发与设备动作记录（重启后可恢复）')
            .fontSize(12).fontColor('#5C7565').margin({ top: 4 })
        }
        .layoutWeight(1)
        .alignItems(HorizontalAlign.Start)

        Button('清空')
          .fontSize(12).backgroundColor('#FDECEC').fontColor('#C53030')
          .onClick(() => {
            this.state.clearLogs();
          })
      }
      .width('100%')
      .padding({ left: 18, right: 18, top: 18, bottom: 14 })
      .backgroundColor('#E8F3EC')

      Scroll() {
        Column() {
          if (this.logs.length === 0) {
            Text('暂无日志记录。可在概览页注入 Mock 场景触发规则。')
              .fontSize(12).fontColor('#9AA99F').margin({ top: 30 })
          }
          ForEach(this.logs, (log: ActionLog) => {
            Column() {
              Row() {
                Text(log.ruleName).fontSize(14).fontWeight(600).fontColor('#1B4332')
                Blank()
                Text(this.formatTime(log.timestamp))
                  .fontSize(11).fontColor('#9AA99F')
              }
              .width('100%')

              Text('读数：温度 ' + log.reading.temperature.toFixed(1) +
                '℃　湿度 ' + log.reading.humidity.toFixed(1) + '%　光照 ' +
                log.reading.light + 'lux')
                .fontSize(11).fontColor('#7A8B82').margin({ top: 6 })
                .alignSelf(ItemAlign.Start)
              Text('动作：' + log.actionTexts.join('、'))
                .fontSize(12).fontColor('#43594B').margin({ top: 4 })
                .alignSelf(ItemAlign.Start)
              Text(log.success ? '执行成功' : '执行失败')
                .fontSize(11).fontColor(log.success ? '#2E7D5B' : '#C53030')
                .margin({ top: 6 }).alignSelf(ItemAlign.Start)
            }
            .width('100%')
            .padding(14)
            .backgroundColor('#FFFFFF')
            .borderRadius(12)
            .margin({ bottom: 10 })
            .alignItems(HorizontalAlign.Start)
          }, (log: ActionLog) => log.id)

          Blank().height(20)
        }
        .width('100%')
        .padding({ left: 16, right: 16, top: 16 })
      }
      .layoutWeight(1)

      NavBar({ current: 'log' })
    }
    .width('100%')
    .height('100%')
    .backgroundColor('#F4F8F5')
  }
}
