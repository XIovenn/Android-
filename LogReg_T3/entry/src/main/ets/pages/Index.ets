import router from '@ohos.router';
import { UserInfo} from '../model/UserModel';
import CommonEventManager from '@ohos.commonEventManager';
import { promptAction } from '@kit.ArkUI';
class ButtonInfoModel {
  index: number = 0;
  img: Resource = $r('app.media.ic_home_normal');
  selectImg: Resource = $r('app.media.ic_home_focus');
  title: string = '';
}
@Entry
@Component
struct Index {
  @State message: string = 'Hello '
  @State currentIndex: number = 0
  @State params: UserInfo = {} as UserInfo;
  @State userInfo: UserInfo = {
    userId: -1,
    userName: 'Mtest',
    userGender: '男',
    userEmail: 'Mtest@Mtest.com'
  };
  @State timerId: number = -1;
  @State result: string = 'nothing' //显示的数据
  //@State isCheck: boolean = false //订阅或取消的状态
  private subscriber: CommonEventManager.CommonEventSubscriber | null = null; //用于保存创建成功的订阅者对象，后续使用其完成订阅及退订的动作

  createSubscriber() {
    //订阅信息，订阅信息和发布event对应才能接收
    let subscribeInfo: CommonEventManager.CommonEventSubscribeInfo = {
      events: ["DGUT"]
    }
    //创建订阅者
    try {
      CommonEventManager.createSubscriber(subscribeInfo, (err,
        commonEventSubscriber) => {
        if (!err) {
          console.info("createSubscriber");
          this.subscriber = commonEventSubscriber;
          this.result = "创建订阅者成功"
          this.subscribe()
        } else {
          console.error("createSubscriber failed " + JSON.stringify(err));
        }
      });
    } catch (err) {
      console.error('createSubscriber failed, catch error' + JSON.stringify(err));
    }
  }

  subscribe() {
    //订阅
    if (this.subscriber != null) {
      CommonEventManager.subscribe(this.subscriber, (err, data) => {
        if (err) {
          console.log("提示：处理公共事件 err=" + JSON.stringify(err));
          this.result = "提示：处理公共事件 err=" + JSON.stringify(err)
        } else {
          console.log("提示：处理公共事件 data=" + JSON.stringify(data));
          //接收到数据后可以处理，这里仅进行了显示
          this.result = `接收内容：event=${data.event},`
          this.result += `code=${data.code},data=${data.data}`
        }
      })
      this.result = "订阅成功"
    } else {
      promptAction.showToast({ message: "提示: 请首先创建订阅者", duration: 3000 })
    }
  }

  unsubscribe() {
    //取消订阅
    if (this.subscriber != null) {
      try {
        CommonEventManager.unsubscribe(this.subscriber, (err) => {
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

  publish_inter() {
    //指定的公共事件相关信息
    let options: CommonEventManager.CommonEventPublishData = {
      code: 1, //公共事件的初始代码
      data: "进程内发送的公共事件数据", //公共事件的初始数据
      //可以设置更多相关信息
    }
    //发布带options参数的公共事件，订阅了some事件的才能接收到
    try {
      CommonEventManager.publish("DGUT", options, (err) => {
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

  aboutToAppear() {
    this.createSubscriber()
    this.timerId = setTimeout(() => {
      this.publish_inter() // 发布公共事件
    }, 100);
    //this.publish_inter() // 发布公共事件
  }

  aboutToDisappear(): void {
    //【重要】页面销毁时清除定时器，避免内存泄漏
    if (this.timerId !== -1) {
      clearTimeout(this.timerId);
      this.timerId = -1;
    }
  }

  buttonInfo: ButtonInfoModel[] = [
    {
      index: 0,
      img: $r('app.media.ic_home_normal'),
      selectImg: $r('app.media.ic_home_focus'),
      title: '首页'
    },
    {
      index: 1,
      img: $r('app.media.ic_product_normal'),
      selectImg: $r('app.media.ic_product_focus'),
      title: '新品'
    },
    {
      index: 2,
      img: $r('app.media.ic_cart_normal'),
      selectImg: $r('app.media.ic_cart_focus'),
      title: '购物车'
    },
    {
      index: 3,
      img: $r('app.media.ic_personal_normal'),
      selectImg: $r('app.media.ic_personal_focus'),
      title: '我的'
    }
  ]

  @Builder
  BottomNavigation(button: ButtonInfoModel) {
    Column({ space: 10 }) {
      Image(this.currentIndex === button.index ? button.selectImg : button.img)
        .objectFit(ImageFit.Contain)
        .width(24)
        .height(24)
      Text(button.title)
        .fontColor(this.currentIndex === button.index ? '#007DFF' : '#000')
    }
  }

  onPageShow() {
    //this.createSubscriber()
    this.params = router.getParams() as UserInfo;
    if (this.params != undefined) {
      this.userInfo = {
        userId: this.params.userId,
        userName: this.params.userName,
        userGender: this.params.userGender,
        userEmail: this.params.userEmail
      };
    } else {
      this.userInfo = {
        userId: -1,
        userName: 'Mtest',
        userGender: '男',
        userEmail: 'Mtest@Mtest.com'
      };
    }
  }

  build() {
    //列容器
    Column({
      //主轴方向的间隔
      // space: 30
    }) {
      //导航
      Tabs() {
        TabContent() {
          Row() {
            Image($r('app.media.ic_home_normal'))
              .width(24)
              .height(24)
            Text('首页内容')
          }
        }

        //页签
          .tabBar(this.BottomNavigation(this.buttonInfo[0]))
        TabContent() {
          Row() {
            Image($r('app.media.ic_product_normal'))
              .width(24)
              .height(24)
            Text('新品内容')
          }
        }

        //页签
          .tabBar(this.BottomNavigation(this.buttonInfo[1]))
        TabContent() {
          Row() {
            Image($r('app.media.ic_cart_normal'))
              .width(24)
              .height(24)
            Text('购物车内容')
          }
        }

        //页签
          .tabBar(this.BottomNavigation(this.buttonInfo[2]))
        TabContent() {
          Column({ space: 10 }) {
            Row({ space: 5 }) {
              Image($r('app.media.ic_personal_normal'))
                .width(24)
                .height(24)
              Text('姓名: ' + this.userInfo.userName)
            }

            Row({ space: 5 }) {
              Image($r('app.media.gender'))
                .width(24)
                .height(24)
              Text('性别: ' + this.userInfo.userGender)
            }

            Row({ space: 5 }) {
              Image($r('app.media.Email'))
                .width(24)
                .height(24)
              Text('邮箱: ' + this.userInfo.userEmail)
            }
          }
          //.justifyContent(FlexAlign.Start)
          .alignItems(HorizontalAlign.Start)
        }

        //页签
          .tabBar(this.BottomNavigation(this.buttonInfo[3]))
      }

      //导航栏位置
        .vertical(false)  // 是否垂直排列（默认值）
        // .barPosition(BarPosition.Start)  // 起始端（默认值）
        .barPosition(BarPosition.End)  // 末端
        .onChange((index: number) => {
          this.currentIndex = index;
        })
    }
    .width('100%')
    .height('100%')

    //.backgroundColor('#999')
  }
}