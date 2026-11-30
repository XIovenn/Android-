import promptAction from '@ohos.promptAction';
import commonEventManager from '@ohos.commonEventManager';
import { pubReminder } from '../common/reminder';
@Entry
@Component
struct Index {
  @State result: string = 'nothing' //显示的数据
  @State isCheck: boolean = false //订阅或取消的状态
  private subscriber: commonEventManager.CommonEventSubscriber |
  null = null; //用于保存创建成功的订阅者对象，后续使用其完成订阅及退订的动作

  createSubscriber() {
    // 订阅信息，订阅信息和发布event对应才能接收
    let subscribeInfo: commonEventManager.CommonEventSubscribeInfo
      = {
      events: ["DGUT"]
    }
    //创建订阅者
    try {
      commonEventManager.createSubscriber(subscribeInfo, (err,
        commonEventSubscriber) => {
        if (!err) {
          console.info("createSubscriber");
          this.subscriber = commonEventSubscriber;
          this.result = "创建订阅者成功"
        } else {
          console.error("createSubscriber failed " + JSON.stringify(err));
        }
      });
    } catch (err) {
      console.error('createSubscriber failed, catch error' +
        JSON.stringify(err));
    }
  }

  subscribe() {
    // 订阅
    if (this.subscriber != null) {
      commonEventManager.subscribe(this.subscriber, (err, data) => {
        if (err) {
          console.log("提示：处理公共事件 err=" + JSON.stringify(err));
        } else {
          console.log("提示：处理公共事件 data=" + JSON.stringify(data));
          //接收到数据后可以处理，这里仅进行了显示
          this.result = `接收内容：event=${data.event},`
          this.result += `code=${data.code},data=${data.data}`
        }
      })
      this.result = "订阅成功"
    } else {
      promptAction.showToast({
        message: "提示: 请首先创建订阅者",
        duration: 3000
      })
    }
  }

  unsubscribe() {
    // 取消订阅
    if (this.subscriber != null) {
      try {
        commonEventManager.unsubscribe(this.subscriber, (err) => {
          if (err) {
            console.log("提示：取消订阅错误 err=" + JSON.stringify(err))
          } else {
            console.log("提示：已取消订阅")
            this.result = "取消订阅成功"
          }
        })
      } catch (err) {
        console.info("unsubscribe failed " + JSON.stringify(err));
      }
    }
  }

  build() {
    Row() {
      Column() {
        Button("创建订阅者")
          .fontSize(39).margin(20).width("75%")
          .onClick(() => {
            this.createSubscriber()
          })
        Row() {
          Checkbox({ name: 'checkbox', group: 'checkboxGroup' })
            .select(this.isCheck)
            .width(40).height(40)
            .onChange((value: boolean) => {
              console.log('提示：Checkbox value=' + value)
              this.isCheck = value
              if (value) {
                this.subscribe() //订阅
              } else {
                this.unsubscribe() //取消订阅
              }
            })
          Text("订阅/取消订阅")
            .fontSize(30)
        }

        Button("发布代理提醒")
          .fontSize(39).margin(20).width("75%")
          .onClick(() => {
            pubReminder("主界面发送过来的消息")
          })
        Text(this.result) //显示结果
          .fontSize(30).backgroundColor("#EEEEEE")
      }
      .width('100%')
    }
    .height('100%')
  }
}