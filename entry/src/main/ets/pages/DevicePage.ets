import { AppState } from '../service/AppState';
import { NavBar } from '../common/NavBar';
import { Device } from '../model/Types';

@Entry
@Component
struct DevicePage {
  @State devices: Device[] = AppState.getInstance().devices.slice();
  private state: AppState = AppState.getInstance();

  private refresh = (): void => {
    this.devices = this.state.devices.slice();
  };

  aboutToAppear(): void {
    this.state.addListener(this.refresh);
    this.refresh();
  }

  aboutToDisappear(): void {
    this.state.removeListener(this.refresh);
  }

  @Builder
  deviceCard(device: Device) {
    Column() {
      Row() {
        Column() {
          Text(device.name).fontSize(16).fontWeight(600).fontColor('#1B4332')
          Text(device.description).fontSize(11).fontColor('#7A8B82').margin({ top: 4 })
        }
        .layoutWeight(1)
        .alignItems(HorizontalAlign.Start)

        Toggle({ type: ToggleType.Switch, isOn: device.isOn })
          .selectedColor('#2E7D5B')
          .onChange((isOn: boolean) => {
            if (isOn !== device.isOn) {
              this.state.toggleDevice(device.type);
            }
          })
      }
      .width('100%')

      Row() {
        Text(device.isOn ? '● 运行中' : '○ 已关闭')
          .fontSize(12)
          .fontColor(device.isOn ? '#2E7D5B' : '#9AA99F')
      }
      .width('100%')
      .margin({ top: 10 })
    }
    .width('100%')
    .padding(16)
    .backgroundColor('#FFFFFF')
    .borderRadius(14)
    .margin({ bottom: 12 })
    .alignItems(HorizontalAlign.Start)
  }

  build() {
    Column() {
      Column() {
        Text('设备控制').fontSize(22).fontWeight(700).fontColor('#1B4332')
        Text('手动切换设备；规则引擎也可自动下发控制指令')
          .fontSize(12).fontColor('#5C7565').margin({ top: 4 })
      }
      .width('100%')
      .padding({ left: 18, right: 18, top: 18, bottom: 14 })
      .backgroundColor('#E8F3EC')

      Scroll() {
        Column() {
          ForEach(this.devices, (device: Device) => {
            this.deviceCard(device)
          }, (device: Device) => device.type)
          Text('提示：设备状态会随规则执行自动更新，并持久化保存。')
            .fontSize(11).fontColor('#8FA398').margin({ top: 4, bottom: 20 })
            .alignSelf(ItemAlign.Start)
        }
        .width('100%')
        .padding({ left: 16, right: 16, top: 16 })
      }
      .layoutWeight(1)

      NavBar({ current: 'device' })
    }
    .width('100%')
    .height('100%')
    .backgroundColor('#F4F8F5')
  }
}
