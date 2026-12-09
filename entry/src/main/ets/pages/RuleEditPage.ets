import router from '@ohos.router';
import { AppState } from '../service/AppState';
import { Rule, SensorType, Operator, DeviceType, Command } from '../model/Types';

@Entry
@Component
struct RuleEditPage {
  @State name: string = '';
  @State sensorIndex: number = 0;
  @State opIndex: number = 0;
  @State threshold: string = '30';
  @State deviceIndex: number = 0;
  @State commandIndex: number = 0;
  @State priority: string = '5';
  @State ruleEnabled: boolean = true;
  @State errorMsg: string = '';
  @State formKey: number = 0;

  private editingId: string = '';
  private lastTriggered: number = 0;
  private triggerCount: number = 0;
  private state: AppState = AppState.getInstance();

  private sensorLabels: string[] = ['温度', '湿度', '光照', 'CO₂'];
  private sensorValues: SensorType[] = [
    SensorType.TEMPERATURE, SensorType.HUMIDITY, SensorType.LIGHT, SensorType.CO2
  ];
  private opLabels: string[] = ['>', '<', '≥', '≤', '='];
  private opValues: Operator[] = [
    Operator.GREATER_THAN, Operator.LESS_THAN, Operator.GREATER_EQUAL,
    Operator.LESS_EQUAL, Operator.EQUAL
  ];
  private deviceLabels: string[] = ['通风风扇', '灌溉水泵', '遮阳帘', '补光灯'];
  private deviceValues: DeviceType[] = [
    DeviceType.FAN, DeviceType.PUMP, DeviceType.SHUTTER, DeviceType.LAMP
  ];
  private commandLabels: string[] = ['开启', '关闭'];
  private commandValues: Command[] = [Command.TURN_ON, Command.TURN_OFF];

  aboutToAppear(): void {
    const stored: string | undefined = AppStorage.get<string>('editingRuleId');
    if (stored !== undefined) {
      const id: string = stored as string;
      if (id.length > 0) {
        this.editingId = id;
        const matched: Rule[] = this.state.rules.filter((rule: Rule) => rule.id === id);
        if (matched.length > 0) {
          const rule: Rule = matched[0];
          this.name = rule.name;
          this.threshold = rule.condition.threshold.toString();
          this.priority = rule.priority.toString();
          this.ruleEnabled = rule.enabled;
          this.lastTriggered = rule.lastTriggered;
          this.triggerCount = rule.triggerCount;
          this.sensorIndex = this.sensorValues.indexOf(rule.condition.sensor);
          this.opIndex = this.opValues.indexOf(rule.condition.operator);
          if (rule.actions.length > 0) {
            this.deviceIndex = this.deviceValues.indexOf(rule.actions[0].deviceType);
            this.commandIndex = this.commandValues.indexOf(rule.actions[0].command);
          }
        }
      }
    }
    this.formKey += 1;
  }

  private save(): void {
    if (this.name.length === 0) {
      this.errorMsg = '请输入规则名称';
      return;
    }
    const thresholdValue: number = Number(this.threshold);
    if (!Number.isFinite(thresholdValue) || thresholdValue < 0) {
      this.errorMsg = '阈值必须是非负数字';
      return;
    }
    let priorityValue: number = Number(this.priority);
    if (!Number.isFinite(priorityValue)) {
      priorityValue = 5;
    }
    const id: string = this.editingId.length > 0
      ? this.editingId : ('rule-' + Date.now().toString());
    const rule: Rule = {
      id: id,
      name: this.name,
      enabled: this.ruleEnabled,
      priority: priorityValue,
      condition: {
        sensor: this.sensorValues[this.sensorIndex],
        operator: this.opValues[this.opIndex],
        threshold: thresholdValue
      },
      actions: [{
        deviceType: this.deviceValues[this.deviceIndex],
        command: this.commandValues[this.commandIndex]
      }],
      lastTriggered: this.lastTriggered,
      triggerCount: this.triggerCount
    };
    this.state.saveRule(rule);
    AppStorage.setOrCreate('editingRuleId', '');
    router.back();
  }

  build() {
    Column() {
      Row() {
        Text(this.editingId.length > 0 ? '编辑规则' : '新建规则')
          .fontSize(20).fontWeight(700).fontColor('#1B4332')
        Blank()
        Button('返回')
          .fontSize(12).backgroundColor('#EDF3EF').fontColor('#43594B')
          .onClick(() => {
            AppStorage.setOrCreate('editingRuleId', '');
            router.back();
          })
      }
      .width('100%')
      .padding({ left: 18, right: 18, top: 18, bottom: 12 })
      .backgroundColor('#E8F3EC')

      Scroll() {
        Column() {
          if (this.formKey > 0) {
            Text('规则名称').fontSize(13).fontColor('#65756B').alignSelf(ItemAlign.Start)
            TextInput({ text: this.name, placeholder: '例如：高温自动通风' })
              .width('100%').height(42).margin({ top: 8, bottom: 16 })
              .onChange((value: string) => { this.name = value; })

            Text('监测传感器').fontSize(13).fontColor('#65756B').alignSelf(ItemAlign.Start)
            Flex({ wrap: FlexWrap.Wrap }) {
              ForEach(this.sensorLabels, (label: string, index: number) => {
                Text(label)
                  .fontSize(13).padding({ left: 12, right: 12, top: 8, bottom: 8 })
                  .backgroundColor(index === this.sensorIndex ? '#2E7D5B' : '#EDF3EF')
                  .fontColor(index === this.sensorIndex ? '#FFFFFF' : '#43594B')
                  .borderRadius(8).margin({ right: 8, bottom: 8 })
                  .onClick(() => { this.sensorIndex = index; })
              })
            }
            .width('100%').margin({ top: 8, bottom: 16 })

            Text('比较操作符').fontSize(13).fontColor('#65756B').alignSelf(ItemAlign.Start)
            Flex({ wrap: FlexWrap.Wrap }) {
              ForEach(this.opLabels, (label: string, index: number) => {
                Text(label)
                  .fontSize(13).padding({ left: 16, right: 16, top: 8, bottom: 8 })
                  .backgroundColor(index === this.opIndex ? '#2E7D5B' : '#EDF3EF')
                  .fontColor(index === this.opIndex ? '#FFFFFF' : '#43594B')
                  .borderRadius(8).margin({ right: 8, bottom: 8 })
                  .onClick(() => { this.opIndex = index; })
              })
            }
            .width('100%').margin({ top: 8, bottom: 16 })

            Text('阈值').fontSize(13).fontColor('#65756B').alignSelf(ItemAlign.Start)
            TextInput({ text: this.threshold, placeholder: '输入数字，如 30' })
              .width('100%').height(42).margin({ top: 8, bottom: 16 })
              .onChange((value: string) => { this.threshold = value; })

            Text('控制设备').fontSize(13).fontColor('#65756B').alignSelf(ItemAlign.Start)
            Flex({ wrap: FlexWrap.Wrap }) {
              ForEach(this.deviceLabels, (label: string, index: number) => {
                Text(label)
                  .fontSize(13).padding({ left: 12, right: 12, top: 8, bottom: 8 })
                  .backgroundColor(index === this.deviceIndex ? '#2E7D5B' : '#EDF3EF')
                  .fontColor(index === this.deviceIndex ? '#FFFFFF' : '#43594B')
                  .borderRadius(8).margin({ right: 8, bottom: 8 })
                  .onClick(() => { this.deviceIndex = index; })
              })
            }
            .width('100%').margin({ top: 8, bottom: 16 })

            Text('执行动作').fontSize(13).fontColor('#65756B').alignSelf(ItemAlign.Start)
            Flex({ wrap: FlexWrap.Wrap }) {
              ForEach(this.commandLabels, (label: string, index: number) => {
                Text(label)
                  .fontSize(13).padding({ left: 16, right: 16, top: 8, bottom: 8 })
                  .backgroundColor(index === this.commandIndex ? '#2E7D5B' : '#EDF3EF')
                  .fontColor(index === this.commandIndex ? '#FFFFFF' : '#43594B')
                  .borderRadius(8).margin({ right: 8, bottom: 8 })
                  .onClick(() => { this.commandIndex = index; })
              })
            }
            .width('100%').margin({ top: 8, bottom: 16 })

            Text('优先级（数字越大越先执行）')
              .fontSize(13).fontColor('#65756B').alignSelf(ItemAlign.Start)
            TextInput({ text: this.priority, placeholder: '例如 10' })
              .width('100%').height(42).margin({ top: 8, bottom: 16 })
              .onChange((value: string) => { this.priority = value; })

            Row() {
              Text('启用该规则').fontSize(13).fontColor('#43594B')
              Blank()
              Toggle({ type: ToggleType.Switch, isOn: this.ruleEnabled })
                .selectedColor('#2E7D5B')
                .onChange((value: boolean) => { this.ruleEnabled = value; })
            }
            .width('100%').margin({ bottom: 16 })

            if (this.errorMsg.length > 0) {
              Text(this.errorMsg)
                .fontSize(12).fontColor('#C53030')
                .alignSelf(ItemAlign.Start).margin({ bottom: 12 })
            }

            Button('保存规则')
              .width('100%').height(44)
              .backgroundColor('#2E7D5B').fontColor('#FFFFFF')
              .onClick(() => { this.save(); })
          }

          Blank().height(30)
        }
        .width('100%')
        .padding({ left: 18, right: 18, top: 18 })
      }
      .layoutWeight(1)
    }
    .width('100%')
    .height('100%')
    .backgroundColor('#F4F8F5')
  }
}
