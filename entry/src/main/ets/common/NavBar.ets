/**
 * 自定义公共组件 —— 底部导航栏
 * 体现 ArkUI 自定义组件与 @Builder 复用能力
 */
import router from '@ohos.router';

@Component
export struct NavBar {
  @Prop current: string = 'index';

  @Builder
  navItem(label: string, url: string, active: boolean) {
    Column() {
      Text(label)
        .fontSize(13)
        .fontWeight(active ? 600 : 400)
        .fontColor(active ? '#2E7D5B' : '#84938A')
    }
    .width('19%')
    .height('100%')
    .justifyContent(FlexAlign.Center)
    .onClick(() => {
      if (!active) {
        router.pushUrl({ url: url });
      }
    })
  }

  build() {
    Row() {
      this.navItem('概览', 'pages/Index', this.current === 'index')
      this.navItem('设备', 'pages/DevicePage', this.current === 'device')
      this.navItem('规则', 'pages/RulePage', this.current === 'rule')
      this.navItem('日志', 'pages/LogPage', this.current === 'log')
      this.navItem('自检', 'pages/TestPage', this.current === 'test')
    }
    .width('100%')
    .height(56)
    .backgroundColor('#FFFFFF')
    .justifyContent(FlexAlign.SpaceEvenly)
    .border({ width: { top: 1 }, color: '#E2EBE5' })
  }
}
