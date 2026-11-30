//import reminderAgent from '@ohos.reminderAgent';
import reminderAgentManager from '@ohos.reminderAgentManager'
//let username:String =''
export function pubReminder(name:String) {
  // 发布代理提醒
  // 定义事件触发器
  let timer: reminderAgentManager.ReminderRequestTimer = {
    reminderType:
    reminderAgentManager.ReminderType.REMINDER_TYPE_TIMER,
    triggerTimeInSeconds: 5,
    actionButton: [
      {
        title: "关闭",
        type:
        reminderAgentManager.ActionButtonType.ACTION_BUTTON_TYPE_CLOSE
      }
    ],
    title: "商城通知",
    content: "用户" + name + "已登录",
    expiredContent: "更多",
    notificationId: 100
  }
  reminderAgentManager.publishReminder(timer, (err, reminderId) => {
    console.info(JSON.stringify(err));
    console.info("reminderId:" + reminderId);
  })
}