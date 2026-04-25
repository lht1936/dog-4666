import { Pet, getPetTypeName, getGenderName } from '../model/Pet';
import { calculateAge } from '../utils/DateUtils';

@Component
export struct PetCard {
  pet: Pet;
  onClick?: () => void;

  build() {
    Row() {
      if (this.pet.avatar) {
        Image(this.pet.avatar)
          .width(80)
          .height(80)
          .borderRadius(8)
          .objectFit(ImageFit.Cover)
          .margin({ right: 12 })
      } else {
        Text('🐾')
          .fontSize(40)
          .width(80)
          .height(80)
          .borderRadius(8)
          .backgroundColor('#F5F5F5')
          .textAlign(TextAlign.Center)
          .margin({ right: 12 })
      }

      Column() {
        Text(this.pet.name)
          .fontSize(18)
          .fontWeight(FontWeight.Bold)
          .fontColor('#333333')
          .margin({ bottom: 4 })

        Row() {
          Text(`${getPetTypeName(this.pet.type)} · ${getGenderName(this.pet.gender)}`)
            .fontSize(14)
            .fontColor('#666666')
            .margin({ right: 12 })

          Text(this.pet.breed)
            .fontSize(14)
            .fontColor('#666666')
        }
        .margin({ bottom: 4 })

        Row() {
          Text(`${calculateAge(this.pet.birthDate)}`)
            .fontSize(14)
            .fontColor('#999999')
            .margin({ right: 12 })

          if (this.pet.weight > 0) {
            Text(`${this.pet.weight.toFixed(1)}kg`)
              .fontSize(14)
              .fontColor('#999999')
          }
        }
      }
      .alignItems(HorizontalAlign.Start)
      .layoutWeight(1)

      Text('→')
        .fontSize(20)
        .fontColor('#CCCCCC')
    }
    .width('100%')
    .padding(16)
    .backgroundColor('#FFFFFF')
    .borderRadius(12)
    .shadow({
      radius: 8,
      color: 'rgba(0, 0, 0, 0.05)',
      offsetX: 0,
      offsetY: 2
    })
    .onClick(() => {
      if (this.onClick) {
        this.onClick();
      }
    })
  }
}
