import commonEventManager from '@ohos.commonEventManager';
@Entry
@Component
struct Index {
  publish() {
    //指定的公共事件相关信息
    let options: commonEventManager.CommonEventPublishData = {
      code: 1, //公共事件的初始代码
      data: "PublishEvents发送的公共事件数据", //公共事件的初始数据
      isOrdered: true     //有序公共事件
      //可以设置更多相关信息
    }
    //发布带options参数的公共事件，订阅了some事件的才能接收到
    try {
      commonEventManager.publish("DGUT", options, (err) => {
        if (err) {
          console.log("提示：公共事件发布错误 err=" + JSON.stringify(err))
        } else {
          console.log("提示：公共事件发布成功")
        }
      })
    } catch (err) {
      console.error('publish failed, catch error' + JSON.stringify(err));
    }
  }

  build() {
    Row() {
      Column() {
        Button("发布公共事件")
          .fontSize(39).margin(20).width("75%")
          .onClick(() => {
            this.publish() // 发布公共事件
          })
      }
      .width('100%')
    }
    .height('100%')
  }
}