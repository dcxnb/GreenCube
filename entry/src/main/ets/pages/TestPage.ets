import { NavBar } from '../common/NavBar';
import { TestRunner } from '../service/TestRunner';
import { TestResult } from '../model/Types';

@Entry
@Component
struct TestPage {
  @State results: TestResult[] = [];
  @State hasRun: boolean = false;
  @State passCount: number = 0;

  build() {
    Column() {
      Column() {
        Text('模块自检').fontSize(22).fontWeight(700).fontColor('#1B4332')
        Text('规则引擎 Mock 测试：正常 / 边界 / 异常')
          .fontSize(12).fontColor('#5C7565').margin({ top: 4 })
      }
      .width('100%')
      .padding({ left: 18, right: 18, top: 18, bottom: 14 })
      .backgroundColor('#E8F3EC')

      Column() {
        Button('运行自检测试')
          .width('100%').height(44)
          .backgroundColor('#2E7D5B').fontColor('#FFFFFF')
          .onClick(() => {
            this.results = TestRunner.runAll();
            this.passCount = this.results.filter((result: TestResult) => result.passed).length;
            this.hasRun = true;
          })
      }
      .width('100%')
      .padding({ left: 16, right: 16, top: 16 })

      if (this.hasRun) {
        Text('测试通过：' + this.passCount + ' / ' + this.results.length)
          .fontSize(15).fontWeight(600).fontColor('#1B4332')
          .margin({ top: 12, left: 16 })
      }

      Scroll() {
        Column() {
          ForEach(this.results, (result: TestResult) => {
            Column() {
              Row() {
                Text(result.category)
                  .fontSize(11).fontColor('#FFFFFF').backgroundColor('#2E7D5B')
                  .borderRadius(4).padding({ left: 6, right: 6, top: 2, bottom: 2 })
                Text(result.name)
                  .fontSize(13).fontWeight(600).fontColor('#1B4332')
                  .margin({ left: 8 }).layoutWeight(1)
                Text(result.passed ? '通过' : '失败')
                  .fontSize(12).fontWeight(600)
                  .fontColor(result.passed ? '#2E7D5B' : '#C53030')
              }
              .width('100%')

              Text('预期：' + result.expected)
                .fontSize(11).fontColor('#7A8B82').margin({ top: 6 })
                .alignSelf(ItemAlign.Start)
              Text('实际：' + result.actual)
                .fontSize(11).fontColor('#43594B').margin({ top: 2 })
                .alignSelf(ItemAlign.Start)
            }
            .width('100%')
            .padding(12)
            .backgroundColor('#FFFFFF')
            .borderRadius(12)
            .margin({ bottom: 10 })
            .alignItems(HorizontalAlign.Start)
          }, (result: TestResult) => result.name)
          Blank().height(20)
        }
        .width('100%')
        .padding({ left: 16, right: 16, top: 4 })
      }
      .layoutWeight(1)

      NavBar({ current: 'test' })
    }
    .width('100%')
    .height('100%')
    .backgroundColor('#F4F8F5')
  }
}
