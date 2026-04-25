import { Reminder, getReminderTypeName, getReminderTypeIcon } from '../model/Reminder';
import { formatDateTime, getDaysUntil } from '../utils/DateUtils';

@Component
export struct ReminderCard {
  reminder: Reminder;
  onToggle?: (isEnabled: boolean) => void;
  onClick?: () => void;

  build() {
    Row() {
      Text(getReminderTypeIcon(this.reminder.type))
        .fontSize(28)
        .width(48)
        .height(48)
        .borderRadius(8)
        .backgroundColor('#F5F5F5')
        .textAlign(TextAlign.Center)
        .margin({ right: 12 })

      Column() {
        Text(this.reminder.title)
          .fontSize(16)
          .fontWeight(FontWeight.Medium)
          .fontColor(this.reminder.isEnabled ? '#333333' : '#999999')
          .margin({ bottom: 4 })

        if (this.reminder.description) {
          Text(this.reminder.description)
            .fontSize(14)
            .fontColor(this.reminder.isEnabled ? '#666666' : '#CCCCCC')
            .maxLines(1)
            .textOverflow({ overflow: TextOverflow.Ellipsis })
            .margin({ bottom: 4 })
        }

        Row() {
          Text(formatDateTime(this.reminder.reminderTime))
            .fontSize(12)
            .fontColor(this.reminder.isEnabled ? '#999999' : '#CCCCCC')

          Blank()

          if (this.reminder.isEnabled && getDaysUntil(this.reminder.reminderTime) <= 0) {
            Text('今天')
              .fontSize(12)
              .fontColor('#FF3B30')
              .fontWeight(FontWeight.Medium)
          } else if (this.reminder.isEnabled && getDaysUntil(this.reminder.reminderTime) <= 3) {
            Text(`${getDaysUntil(this.reminder.reminderTime)}天后`)
              .fontSize(12)
              .fontColor('#FF9500')
              .fontWeight(FontWeight.Medium)
          } else if (this.reminder.isEnabled) {
            Text(`${getDaysUntil(this.reminder.reminderTime)}天后`)
              .fontSize(12)
              .fontColor('#999999')
          }
        }
        .width('100%')
      }
      .alignItems(HorizontalAlign.Start)
      .layoutWeight(1)

      Toggle({ type: ToggleType.Switch, isOn: this.reminder.isEnabled })
        .onChange((isOn: boolean) => {
          if (this.onToggle) {
            this.onToggle(isOn);
          }
        })
        .margin({ left: 8 })
    }
    .width('100%')
    .padding(16)
    .backgroundColor('#FFFFFF')
    .borderRadius(12)
    .opacity(this.reminder.isEnabled ? 1 : 0.6)
    .onClick(() => {
      if (this.onClick) {
        this.onClick();
      }
    })
  }
}
