import router from '@ohos.router';
import { AppState } from '../service/AppState';
import { NavBar } from '../common/NavBar';
import {
  Rule, SensorType, Operator, LogicOperator, DeviceType, Command
} from '../model/Types';

@Entry
@Component
struct RulePage {
  @State rules: Rule[] = AppState.getInstance().rules.slice();
  private state: AppState = AppState.getInstance();

  private refresh = (): void => {
    this.rules = this.state.rules.slice();
  };

  aboutToAppear(): void {
    this.state.addListener(this.refresh);
    this.refresh();
  }

  aboutToDisappear(): void {
    this.state.removeListener(this.refresh);
  }

  private sensorName(sensor: SensorType): string {
    switch (sensor) {
      case SensorType.TEMPERATURE: return '温度';
      case SensorType.HUMIDITY: return '湿度';
      case SensorType.LIGHT: return '光照';
      case SensorType.CO2: return 'CO₂';
      default: return '未知';
    }
  }

  private operatorName(op: Operator): string {
    switch (op) {
      case Operator.GREATER_THAN: return '>';
      case Operator.LESS_THAN: return '<';
      case Operator.GREATER_EQUAL: return '≥';
      case Operator.LESS_EQUAL: return '≤';
      case Operator.EQUAL: return '=';
      default: return '?';
    }
  }

  private deviceName(type: DeviceType): string {
    switch (type) {
      case DeviceType.FAN: return '通风风扇';
      case DeviceType.PUMP: return '灌溉水泵';
      case DeviceType.SHUTTER: return '遮阳帘';
      case DeviceType.LAMP: return '补光灯';
      default: return '未知设备';
    }
  }

  private describeCondition(rule: Rule): string {
    const condition = rule.condition;
    let text: string = this.sensorName(condition.sensor) + ' ' +
      this.operatorName(condition.operator) + ' ' + condition.threshold;
    if (condition.logic !== undefined && condition.secondarySensor !== undefined &&
        condition.secondaryOperator !== undefined && condition.secondaryThreshold !== undefined) {
      const logicText: string = condition.logic === LogicOperator.AND ? ' 且 ' : ' 或 ';
      text += logicText + this.sensorName(condition.secondarySensor) + ' ' +
        this.operatorName(condition.secondaryOperator) + ' ' + condition.secondaryThreshold;
    }
    return text;
  }

  private describeActions(rule: Rule): string {
    const parts: string[] = [];
    for (const action of rule.actions) {
      parts.push(this.deviceName(action.deviceType) +
        (action.command === Command.TURN_ON ? '开启' : '关闭'));
    }
    return parts.join('、');
  }

  build() {
    Column() {
      Column() {
        Row() {
          Column() {
            Text('规则编排').fontSize(22).fontWeight(700).fontColor('#1B4332')
            Text('条件满足时自动执行设备联动')
              .fontSize(12).fontColor('#5C7565').margin({ top: 4 })
          }
          .layoutWeight(1)
          .alignItems(HorizontalAlign.Start)

          Button('＋ 新建')
            .fontSize(13).backgroundColor('#2E7D5B').fontColor('#FFFFFF')
            .onClick(() => {
              AppStorage.setOrCreate('editingRuleId', '');
              router.pushUrl({ url: 'pages/RuleEditPage' });
            })
        }
        .width('100%')
      }
      .width('100%')
      .padding({ left: 18, right: 18, top: 18, bottom: 14 })
      .backgroundColor('#E8F3EC')

      Scroll() {
        Column() {
          ForEach(this.rules, (rule: Rule) => {
            Column() {
              Row() {
                Text(rule.name).fontSize(15).fontWeight(600).fontColor('#1B4332')
                Blank()
                Toggle({ type: ToggleType.Switch, isOn: rule.enabled })
                  .selectedColor('#2E7D5B')
                  .onChange((isOn: boolean) => {
                    if (isOn !== rule.enabled) {
                      this.state.toggleRule(rule.id);
                    }
                  })
              }
              .width('100%')

              Text('条件：' + this.describeCondition(rule))
                .fontSize(12).fontColor('#43594B').margin({ top: 8 })
                .alignSelf(ItemAlign.Start)
              Text('动作：' + this.describeActions(rule))
                .fontSize(12).fontColor('#43594B').margin({ top: 4 })
                .alignSelf(ItemAlign.Start)
              Text('优先级 ' + rule.priority + '　已触发 ' + rule.triggerCount + ' 次')
                .fontSize(11).fontColor('#9AA99F').margin({ top: 6 })
                .alignSelf(ItemAlign.Start)

              Row() {
                Button('编辑')
                  .fontSize(12).backgroundColor('#EDF3EF').fontColor('#2E7D5B')
                  .onClick(() => {
                    AppStorage.setOrCreate('editingRuleId', rule.id);
                    router.pushUrl({ url: 'pages/RuleEditPage' });
                  })
                Button('删除')
                  .fontSize(12).backgroundColor('#FDECEC').fontColor('#C53030')
                  .margin({ left: 10 })
                  .onClick(() => {
                    this.state.deleteRule(rule.id);
                  })
              }
              .width('100%')
              .margin({ top: 10 })
            }
            .width('100%')
            .padding(14)
            .backgroundColor('#FFFFFF')
            .borderRadius(14)
            .margin({ bottom: 12 })
            .alignItems(HorizontalAlign.Start)
          }, (rule: Rule) => rule.id)

          Blank().height(20)
        }
        .width('100%')
        .padding({ left: 16, right: 16, top: 16 })
      }
      .layoutWeight(1)

      NavBar({ current: 'rule' })
    }
    .width('100%')
    .height('100%')
    .backgroundColor('#F4F8F5')
  }
}
