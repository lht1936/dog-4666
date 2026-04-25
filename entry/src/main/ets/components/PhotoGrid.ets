import { Photo } from '../model/Photo';

@Component
export struct PhotoGrid {
  photos: Photo[] = [];
  columns: number = 3;
  onPhotoClick?: (photo: Photo) => void;
  onAddClick?: () => void;

  build() {
    Grid() {
      ForEach(this.photos, (photo: Photo) => {
        GridItem() {
          Column() {
            if (photo.uri) {
              Image(photo.uri)
                .width('100%')
                .height('100%')
                .objectFit(ImageFit.Cover)
            } else {
              Text('📷')
                .fontSize(32)
            }
          }
          .width('100%')
          .height('100%')
          .borderRadius(8)
          .backgroundColor('#F5F5F5')
          .onClick(() => {
            if (this.onPhotoClick) {
              this.onPhotoClick(photo);
            }
          })
        }
      }, (photo: Photo) => photo.id)

      if (this.onAddClick) {
        GridItem() {
          Column() {
            Text('+')
              .fontSize(32)
              .fontColor('#CCCCCC')
          }
          .width('100%')
          .height('100%')
          .borderRadius(8)
          .backgroundColor('#F5F5F5')
          .justifyContent(FlexAlign.Center)
          .onClick(() => {
            if (this.onAddClick) {
              this.onAddClick();
            }
          })
        }
      }
    }
    .columnsTemplate(`1fr `.repeat(this.columns).trim())
    .columnsGap(8)
    .rowsGap(8)
    .width('100%')
  }
}
