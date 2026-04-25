import { Event, getEventTypeName, getEventTypeIcon, EventType } from '../model/Event';
import { formatDateTime } from '../utils/DateUtils';

@Component
export struct EventCard {
  event: Event;
  onClick?: () => void;

  build() {
    Row() {
      Text(getEventTypeIcon(this.event.type))
        .fontSize(28)
        .width(48)
        .height(48)
        .borderRadius(8)
        .backgroundColor('#F5F5F5')
        .textAlign(TextAlign.Center)
        .margin({ right: 12 })

      Column() {
        Text(this.event.title)
          .fontSize(16)
          .fontWeight(FontWeight.Medium)
          .fontColor('#333333')
          .margin({ bottom: 4 })

        if (this.event.description) {
          Text(this.event.description)
            .fontSize(14)
            .fontColor('#666666')
            .maxLines(1)
            .textOverflow({ overflow: TextOverflow.Ellipsis })
            .margin({ bottom: 4 })
        }

        if (this.event.type === EventType.WEIGHT && this.event.weight) {
          Text(`体重: ${this.event.weight.toFixed(1)}kg`)
            .fontSize(14)
            .fontColor('#007AFF')
            .fontWeight(FontWeight.Medium)
            .margin({ bottom: 4 })
        }

        Text(formatDateTime(this.event.eventTime))
          .fontSize(12)
          .fontColor('#999999')
      }
      .alignItems(HorizontalAlign.Start)
      .layoutWeight(1)
    }
    .width('100%')
    .padding(16)
    .backgroundColor('#FFFFFF')
    .borderRadius(12)
    .onClick(() => {
      if (this.onClick) {
        this.onClick();
      }
    })
  }
}
