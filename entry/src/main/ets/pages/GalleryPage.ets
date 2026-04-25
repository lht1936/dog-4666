import { router } from '@kit.ArkUI';
import { common } from '@kit.AbilityKit';
import { picker } from '@kit.CoreFileKit';
import { Photo } from '../model/Photo';
import { Pet } from '../model/Pet';
import { StorageUtils, generateId } from '../utils/StorageUtils';
import { formatDate } from '../utils/DateUtils';
import { NavBar } from '../components/NavBar';

@Entry
@Component
struct GalleryPage {
  @State petId: string = '';
  @State pet: Pet | null = null;
  @State photos: Photo[] = [];
  @State selectedPhoto: Photo | null = null;
  @State showPhotoViewer: boolean = false;
  private context: common.UIAbilityContext | null = null;
  private dialogController: CustomDialogController | null = null;

  aboutToAppear(): void {
    this.context = getContext(this) as common.UIAbilityContext;
    this.initStorage();
    this.loadParams();
  }

  onPageShow(): void {
    this.loadData();
  }

  async initStorage(): Promise<void> {
    if (this.context) {
      await StorageUtils.getInstance().init(this.context);
    }
  }

  loadParams(): void {
    const params = router.getParams();
    if (params && params['petId']) {
      this.petId = params['petId'] as string;
      this.loadData();
    }
  }

  async loadData(): Promise<void> {
    if (!this.petId) {
      return;
    }

    const pets = await StorageUtils.getInstance().getPets();
    this.pet = pets.find(p => p.id === this.petId) || null;

    this.photos = await StorageUtils.getInstance().getPhotosByPetId(this.petId);
  }

  goBack(): void {
    router.back();
  }

  async pickPhoto(): Promise<void> {
    if (!this.context) {
      return;
    }

    try {
      const photoPicker = new picker.PhotoViewPicker(this.context);
      const result = await photoPicker.select({
        MIMEType: picker.PhotoViewMIMETypes.IMAGE_TYPE,
        maxSelectNumber: 9
      });

      if (result && result.photoUris && result.photoUris.length > 0) {
        for (const uri of result.photoUris) {
          const photo: Photo = {
            id: generateId(),
            petId: this.petId,
            uri: uri,
            description: '',
            createTime: Date.now()
          };
          await StorageUtils.getInstance().addPhoto(photo);
        }
        this.photos = await StorageUtils.getInstance().getPhotosByPetId(this.petId);
      }
    } catch (err) {
      console.error('选择图片失败:', JSON.stringify(err));
    }
  }

  viewPhoto(photo: Photo): void {
    this.selectedPhoto = photo;
    this.showPhotoViewer = true;
    if (this.context) {
      this.dialogController = new CustomDialogController({
        builder: PhotoViewerDialog({
          photo: photo,
          onDelete: () => {
            this.deletePhoto(photo);
            this.dialogController?.close();
          },
          onClose: () => {
            this.showPhotoViewer = false;
            this.dialogController?.close();
          }
        }),
        isModal: true,
        autoCancel: true,
        alignment: DialogAlignment.Center
      });
      this.dialogController.open();
    }
  }

  async deletePhoto(photo: Photo): Promise<void> {
    await StorageUtils.getInstance().deletePhoto(photo.id);
    this.photos = await StorageUtils.getInstance().getPhotosByPetId(this.petId);
    this.showPhotoViewer = false;
  }

  build() {
    Column() {
      NavBar({
        title: '相册',
        showBack: true,
        showRight: true,
        rightTitle: '添加',
        onBackClick: () => {
          this.goBack();
        },
        onRightClick: () => {
          this.pickPhoto();
        }
      })

      Column() {
        if (this.photos.length === 0) {
          Column() {
            Text('📸')
              .fontSize(48)
              .margin({ bottom: 16 })
            Text('暂无照片')
              .fontSize(16)
              .fontColor('#666666')
              .margin({ bottom: 8 })
            Text('点击右上角添加照片')
              .fontSize(14)
              .fontColor('#999999')
          }
          .width('100%')
          .padding({ top: 80, bottom: 80 })
          .backgroundColor('#FFFFFF')
        } else {
          Grid({ scroller: new Scroller() }) {
            ForEach(this.photos, (photo: Photo) => {
              GridItem() {
                Column() {
                  if (photo.uri) {
                    Image(photo.uri)
                      .width('100%')
                      .height('100%')
                      .objectFit(ImageFit.Cover)
                      .borderRadius(8)
                  } else {
                    Text('📷')
                      .fontSize(28)
                      .width('100%')
                      .height('100%')
                      .backgroundColor('#F5F5F5')
                      .borderRadius(8)
                      .textAlign(TextAlign.Center)
                  }
                }
                .width('100%')
                .aspectRatio(1)
                .onClick(() => {
                  this.viewPhoto(photo);
                })
              }
            }, (photo: Photo) => photo.id)
          }
          .columnsTemplate('1fr 1fr 1fr')
          .columnsGap(8)
          .rowsGap(8)
          .layoutWeight(1)
          .width('100%')
          .padding(16)
        }
      }
      .width('100%')
      .layoutWeight(1)
    }
    .width('100%')
    .height('100%')
    .backgroundColor('#F5F5F5')
  }
}

@Component
struct PhotoViewerDialog {
  photo: Photo;
  onDelete?: () => void;
  onClose?: () => void;

  build() {
    Column() {
      Row() {
        Text('关闭')
          .fontSize(16)
          .fontColor('#FFFFFF')
          .padding(16)
          .onClick(() => {
            if (this.onClose) {
              this.onClose();
            }
          })

        Blank()

        Text('删除')
          .fontSize(16)
          .fontColor('#FF3B30')
          .padding(16)
          .onClick(() => {
            if (this.onDelete) {
              this.onDelete();
            }
          })
      }
      .width('100%')
      .height(56)
      .backgroundColor(Color.Black)

      Column() {
        if (this.photo.uri) {
          Image(this.photo.uri)
            .width('100%')
            .height('100%')
            .objectFit(ImageFit.Contain)
        } else {
          Text('📷')
            .fontSize(64)
        }
      }
      .layoutWeight(1)
      .width('100%')
      .backgroundColor(Color.Black)
      .justifyContent(FlexAlign.Center)

      Column() {
        Text(formatDate(this.photo.createTime))
          .fontSize(14)
          .fontColor('#FFFFFF')

        if (this.photo.description) {
          Text(this.photo.description)
            .fontSize(14)
            .fontColor('#CCCCCC')
            .margin({ top: 8 })
        }
      }
      .width('100%')
      .padding(16)
      .backgroundColor(Color.Black)
    }
    .width('100%')
    .height('100%')
    .backgroundColor(Color.Black)
  }
}
