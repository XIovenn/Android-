/*
* Copyright (c) 2023 Huawei Device Co., Ltd.
* Licensed under the Apache License,Version 2.0 (the "License");
* you may not use this file except in compliance with the License.
* You may obtain a copy of the License at
*
* http://www.apache.org/licenses/LICENSE-2.0
*
* Unless required by applicable law or agreed to in writing, software
* distributed under the License is distributed on an "AS IS" BASIS,
* WITHOUT WARRANTIES OR CONDITIONS OF ANY KIND, either express
or implied.
* See the License for the specific language governing permissions and
* limitations under the License.
*/
import router from '@ohos.router';
import { Logger, OrderType, StyleConstants, BreakpointConstants } from
  '@ohos/common';
import { orderButton, memberButton, activityButton, liveData } from
  '../viewmodel/PersonalData';
import { IconButton } from '../components/IconButton';
import { LiveList } from '../components/LiveList';
import { PersonalConstants } from '../constants/PersonalConstants';
import { IconButtonModel, OrderCount,UserInfo } from
  '../viewmodel/IconButtonModel';
import commonEventManager from '@ohos.commonEventManager';
import promptAction from '@ohos.promptAction';
@Component
export struct Personal {
  @StorageProp('currentBreakpoint') currentBreakpoint: string = 'md';
  @Link @Watch('onOrderCountChange') orderCount: OrderCount;
  @State orderIconButton: IconButtonModel[] = orderButton;
  @Consume userInfo: UserInfo;
  @State timerId: number = -1;
  @State result: string = 'nothing'
  @State isCheck: boolean = false
  private subscriber: commonEventManager.CommonEventSubscriber |
  null = null;

  createSubscriber() {
    let subscribeInfo: commonEventManager.CommonEventSubscribeInfo
      = {
      events: ["DGUT"]
    }
    try {

      commonEventManager.createSubscriber(subscribeInfo, (err, commonEventSubscriber) =>
      {
        if (!err) {
          console.info("createSubscriber")
          this.subscriber = commonEventSubscriber;
          this.result = "创建订阅者成功"
          this.subscribe()
        } else {
          console.error("createSubscriber failed: " + JSON.stringify(err))
        }
      }
      )
    } catch (err) {
      console.error('createSubscriber failed,catch error ' +
        JSON.stringify(err))
    }
  }

  subscribe() {
    if (this.subscriber != null) {
      commonEventManager.subscribe(this.subscriber, (err, data) => {
        if (err) {
          console.log("提示：处理公共事件 err=" + JSON.stringify(err))
          this.result = "订阅成功"
        } else {
          console.log("提示：处理公共事件 data=" + JSON.stringify(data))
          this.result = `接收内容：event=${data.event},`
          this.result += `code=${data.code},data=${data.data}`
          this.result += "订阅成功"
        }
      })
    } else {
      promptAction.showToast({
        message:"提示：请首先创建订阅者", duration: 3000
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

  publish_inter() {
    //指定的公共事件相关信息
    let options: commonEventManager.CommonEventPublishData = {
      code: 1, //公共事件的初始代码
      data: "进程内发送的公共事件数据", //公共事件的初始数据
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

  aboutToAppear() {
    this.createSubscriber()
    this.timerId = setTimeout(() => {
      this.publish_inter() // 发布公共事件
    }, 100);
    this.onOrderCountChange();
  }

  aboutToDisappear(): void {
    // 【重要】页面销毁时清除定时器，避免内存泄漏
    if (this.timerId !== -1) {
      clearTimeout(this.timerId);
      this.timerId = -1;
    }
  }

  onOrderCountChange() {
    this.orderIconButton.forEach((item: IconButtonModel) => {
      if (item.key !== undefined) {
        switch (item.key) {
          case OrderType.PAYMENT:
            item.count = this.orderCount.payment;
            break;
          case OrderType.SHIP:
            item.count = this.orderCount.ship;
            break;
          case OrderType.RECEIPT:
            item.count = this.orderCount.receipt;
            break;
          case OrderType.EVALUATION:
            item.count = this.orderCount.evaluation;
            break;
          case OrderType.SALE:
            item.count = this.orderCount.sale;
            break;
          default:
            break;
        }
      }
    })
  }

  onOrderButtonClick(key: OrderType) {
    let tabIndex: number = 0;
    switch (key) {
      case OrderType.PAYMENT:
        tabIndex = PersonalConstants.PENDING_PAYMENT_INDEX;
        break;
      case OrderType.SHIP:
        tabIndex = PersonalConstants.WAITING_SHIPMENT_INDEX;
        break;
      case OrderType.RECEIPT:
        tabIndex = PersonalConstants.WAITING_RECEIVED_INDEX;
        break;
      case OrderType.EVALUATION:
        tabIndex = PersonalConstants.WAITING_EVALUATE_INDEX;
        break;
      default:
        break;
    }
    router.pushUrl({
      url: PersonalConstants.ORDER_LIST_PAGE_URL,
      params: { tabIndex: tabIndex }
    }).catch((err: Error) => {
      Logger.error(JSON.stringify(err));
    });
  }

  @Styles
  cardStyle(){
    .width(StyleConstants.FULL_WIDTH)
    .backgroundColor(Color.White)
    .borderRadius($r('app.float.vp_sixteen'))
    .margin({ bottom: $r('app.float.vp_twelve') })
  }

  @Builder
  Avatar() {
    Column() {
      Row() {
        Image($r('app.media.ic_person'))
          .width($r('app.float.icon_person_size'))
          .height($r('app.float.icon_person_size'))
          .borderRadius($r('app.float.vp_twenty_four'))
        Column() {
          Row() {
            Text('' + this.userInfo.userName)
              .fontSize($r('app.float.micro_font_size'))
              .fontColor($r('app.color.eighty_alpha_white'))
              .backgroundColor($r("app.color.ten_alpha_black"))
              .margin({ right: $r('app.float.vp_four') })
              .borderRadius($r('app.float.vp_eight'))
            Text($r('app.string.member_type'))
              .fontSize($r('app.float.micro_font_size'))
              .fontColor($r('app.color.eighty_alpha_white'))
              .padding({
                left: $r('app.float.vp_four'),
                right: $r('app.float.vp_four'),
                top: $r('app.float.vp_one'),
                bottom: $r('app.float.vp_one')
              })
              .backgroundColor($r("app.color.ten_alpha_black"))
              .margin({ right: $r('app.float.vp_four') })
              .borderRadius($r('app.float.vp_eight'))
            Text($r('app.string.ship_address'))
              .fontSize($r('app.float.micro_font_size'))
              .fontColor($r("app.color.eighty_alpha_white"))
              .padding({
                left: $r('app.float.vp_four'),
                right: $r('app.float.vp_four'),
                top: $r('app.float.vp_one'),
                bottom: $r('app.float.vp_one')
              })
              .backgroundColor($r("app.color.ten_alpha_black"))
              .borderRadius($r('app.float.vp_eight'))
          }
        }
        .justifyContent(FlexAlign.Center)
        .margin({ left: $r('app.float.vp_twelve') })
      }
      .height($r('app.float.icon_person_size'))
      .width(StyleConstants.FULL_WIDTH)

      Row() {
        this.AccountPoints($r('app.string.account_point'),
          $r('app.string.account_bonus'))
        Divider()
          .vertical(true)
          .color($r("app.color.sixty_alpha_white"))
          .height($r('app.float.vp_sixteen'))
        this.AccountPoints($r('app.string.account_point'),
          $r('app.string.account_coupons'))
        Divider()
          .vertical(true)
          .color($r("app.color.sixty_alpha_white"))
          .height($r('app.float.vp_sixteen'))
        this.AccountPoints($r('app.string.account_point'),
          $r('app.string.account_vouchers'))
      }
      .justifyContent(FlexAlign.SpaceAround)
      .width(StyleConstants.FULL_WIDTH)
      .height($r('app.float.account_points_height'))
      .margin({
        top: $r('app.float.vp_eight'),
        bottom: $r('app.float.vp_eight')
      })
    }
    .height($r('app.float.avatar_height'))
    .width(StyleConstants.FULL_WIDTH)
  }

  @Builder
  AccountPoints(pointValue: Resource, pointName: Resource) {
    Column() {
      Text(pointValue)
        .fontSize($r('app.float.small_font_size'))
        .fontColor($r('app.color.eighty_alpha_white'))
      Row() {
        Text(pointName)
          .fontSize($r('app.float.smaller_font_size'))
          .fontColor($r('app.color.eighty_alpha_white'))
        Image($r('app.media.ic_white_arrow'))
          .objectFit(ImageFit.Contain)
          .height($r('app.float.vp_eight'))
          .width($r('app.float.vp_four'))
      }
      .justifyContent(FlexAlign.SpaceAround)
    }
  }

  @Builder
  Order() {
    Flex({ direction: FlexDirection.Column }) {
      Flex({
        justifyContent: FlexAlign.SpaceBetween,
        alignItems: ItemAlign.Center
      }) {
        Text($r('app.string.order_mine'))
          .fontSize($r('app.float.middle_font_size'))
        Row() {
          Text($r('app.string.order_total'))
            .fontSize($r('app.float.small_font_size'))
            .fontColor($r('app.color.sixty_alpha_black'))
          Image($r('app.media.ic_right_arrow'))
            .objectFit(ImageFit.Contain)
            .height($r('app.float.vp_twenty_four'))
            .width($r('app.float.vp_twelve'))
        }
        .onClick(() => {
          router.pushUrl({
            url: PersonalConstants.ORDER_LIST_PAGE_URL,
            params: { tabIndex: 0 }
          }).catch((err: Error) => {
            Logger.error(JSON.stringify(err));
          });
        })
      }
      .margin({ bottom: $r('app.float.vp_fourteen') })

      Flex({
        justifyContent: FlexAlign.SpaceAround,
        alignItems: ItemAlign.Center
      }) {
        ForEach(this.orderIconButton, (iconButton: IconButtonModel) => {
          IconButton({
            props: iconButton,
            click: this.onOrderButtonClick
          })
        }, (iconButton: IconButtonModel) => JSON.stringify(iconButton))
      }
      .width(StyleConstants.FULL_WIDTH)
    }
    .height($r('app.float.order_height'))
    .padding($r('app.float.vp_twelve'))
    .cardStyle()
  }

  @Builder
  IconDock(buttons: IconButtonModel[]) {
    Flex({
      justifyContent: FlexAlign.SpaceAround,
      alignItems: ItemAlign.Center
    }) {
      ForEach(buttons, (iconButton: IconButtonModel) => {
        IconButton({
          props: iconButton
        })
      }, (iconButton: IconButtonModel[]) => JSON.stringify(iconButton))
    }
    .height($r('app.float.icon_dock_height'))
    .padding($r('app.float.vp_twelve'))
    .cardStyle()
  }

  @Builder
  LiveTitle() {
    Row() {
      Text($r('app.string.live_watch'))
        .fontSize($r('app.float.middle_font_size'))
        .fontWeight(StyleConstants.FONT_WEIGHT_FIVE)
        .fontColor(Color.Black)
      Blank()
      Text($r('app.string.live_more'))
        .fontSize($r('app.float.small_font_size'))
        .fontColor($r("app.color.sixty_alpha_black"))
      Image($r('app.media.ic_right_arrow'))
        .objectFit(ImageFit.Contain)
        .height($r('app.float.vp_twenty_four'))
        .width($r('app.float.vp_twelve'))
    }
    .margin($r('app.float.vp_twelve'))
    .width(StyleConstants.FULL_WIDTH)
  }

  build() {
    Stack({ alignContent: Alignment.Top }) {
      Image($r('app.media.ic_app_background'))
        .width(StyleConstants.FULL_WIDTH)
        .height($r('app.float.personal_background_image_height'))
        .objectFit(ImageFit.Auto)
      Flex({ direction: FlexDirection.Column }) {
        Row() {
          Image($r('app.media.ic_setting'))
            .width($r('app.float.vp_twenty_four'))
            .height($r('app.float.vp_twenty_four'))
          Image($r('app.media.ic_scan'))
            .width($r('app.float.vp_twenty_four'))
            .height($r('app.float.vp_twenty_four'))
            .margin({ left: $r('app.float.vp_twenty_four') })
        }
        .justifyContent(FlexAlign.End)
        .width(StyleConstants.FULL_WIDTH)
        .height($r('app.float.icon_row_height'))

        Scroll() {
          Column() {
            Text(this.result)
              .fontSize(11).backgroundColor("#EEEEEE")

            Text(this.userInfo.userId + ':' + this.userInfo.userName + ':' + this.userInfo.userGender + ':' + this.userInfo.userEmail
            ).fontSize($r('app.float.vp_sixteen'))
              .fontColor(Color.White)
              .margin({ bottom: $r('app.float.vp_four') })
            this.Avatar()
            this.Order()
            this.IconDock(memberButton)
            this.IconDock(activityButton)
            this.LiveTitle()
            LiveList({
              count: this.currentBreakpoint ===
                BreakpointConstants.BREAKPOINT_LG ? StyleConstants.DISPLAY_FOUR :
                (this.currentBreakpoint ===
                  BreakpointConstants.BREAKPOINT_MD ?
                  StyleConstants.DISPLAY_THREE : StyleConstants.DISPLAY_TWO),
              liveList: liveData
            })
          }
        }
        .scrollBar(BarState.Off)
      }
      .padding({
        left: $r('app.float.vp_twelve'),
        right: $r('app.float.vp_twelve')
      })
    }
  }
}