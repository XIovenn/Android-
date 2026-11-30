//import reminderAgent from '@ohos.reminderAgent';
import reminderAgentManager from '@ohos.reminderAgentManager'
// 导出发布函数
export function pubReminder(msg:String){
  // 定义事件触发器
  let timer : reminderAgentManager.ReminderRequestTimer = {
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
    title: "通知测试",
    content: "通知测试消息:"+msg,
    expiredContent: "更多",
    notificationId: 100
  }
  // 发布代理提醒
  reminderAgentManager.publishReminder(timer, (err, reminderId) =>{
    console.info(JSON.stringify(err));
    console.info("reminderId:" + reminderId);
  })
}