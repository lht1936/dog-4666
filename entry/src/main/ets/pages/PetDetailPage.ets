import { router } from '@kit.ArkUI';
import { common } from '@kit.AbilityKit';
import { Pet, getPetTypeName, getGenderName } from '../model/Pet';
import { Event, EventType, getEventTypeName, getEventTypeIcon } from '../model/Event';
import { Photo } from '../model/Photo';
import { StorageUtils } from '../utils/StorageUtils';
import { calculateAge, formatDate } from '../utils/DateUtils';
import { NavBar } from '../components/NavBar';

@Entry
@Component
struct PetDetailPage {
  @State pet: Pet | null = null;
  @State recentEvents: Event[] = [];
  @State recentPhotos: Photo[] = [];
  @State petId: string = '';
  private context: common.UIAbilityContext | null = null;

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

    const events = await StorageUtils.getInstance().getEventsByPetId(this.petId);
    this.recentEvents = events.slice(0, 5);

    const photos = await StorageUtils.getInstance().getPhotosByPetId(this.petId);
    this.recentPhotos = photos.slice(0, 6);
  }

  goBack(): void {
    router.back();
  }

  goToEditPet(): void {
    router.pushUrl({
      url: 'pages/PetFormPage',
      params: {
        petId: this.petId
      }
    });
  }

  goToEventList(): void {
    router.pushUrl({
      url: 'pages/EventListPage',
      params: {
        petId: this.petId
      }
    });
  }

  goToAddEvent(): void {
    router.pushUrl({
      url: 'pages/EventFormPage',
      params: {
        petId: this.petId
      }
    });
  }

  goToWeightChart(): void {
    router.pushUrl({
      url: 'pages/WeightChartPage',
      params: {
        petId: this.petId
      }
    });
  }

  goToReminders(): void {
    router.pushUrl({
      url: 'pages/ReminderListPage',
      params: {
        petId: this.petId
      }
    });
  }

  goToGallery(): void {
    router.pushUrl({
      url: 'pages/GalleryPage',
      params: {
        petId: this.petId
      }
    });
  }

  build() {
    Column() {
      NavBar({
        title: '宠物详情',
        showBack: true,
        showRight: true,
        rightTitle: '编辑',
        onBackClick: () => {
          this.goBack();
        },
        onRightClick: () => {
          this.goToEditPet();
        }
      })

      Scroll() {
        Column() {
          if (this.pet) {
            Column() {
              if (this.pet.avatar) {
                Image(this.pet.avatar)
                  .width(120)
                  .height(120)
                  .borderRadius(60)
                  .objectFit(ImageFit.Cover)
                  .margin({ bottom: 16 })
              } else {
                Text('🐾')
                  .fontSize(60)
                  .width(120)
                  .height(120)
                  .borderRadius(60)
                  .backgroundColor('#F5F5F5')
                  .textAlign(TextAlign.Center)
                  .margin({ bottom: 16 })
              }

              Text(this.pet.name)
                .fontSize(24)
                .fontWeight(FontWeight.Bold)
                .fontColor('#333333')
                .margin({ bottom: 8 })

              Row() {
                Text(getPetTypeName(this.pet.type))
                  .fontSize(14)
                  .fontColor('#FFFFFF')
                  .padding({ left: 12, right: 12, top: 4, bottom: 4 })
                  .backgroundColor('#007AFF')
                  .borderRadius(12)
                  .margin({ right: 8 })

                Text(getGenderName(this.pet.gender))
                  .fontSize(14)
                  .fontColor(this.pet.gender === 0 ? '#007AFF' : '#FF2D55')
                  .padding({ left: 12, right: 12, top: 4, bottom: 4 })
                  .backgroundColor(this.pet.gender === 0 ? 'rgba(0, 122, 255, 0.1)' : 'rgba(255, 45, 85, 0.1)')
                  .borderRadius(12)
              }
              .margin({ bottom: 16 })

              Row() {
                Column() {
                  Text('年龄')
                    .fontSize(12)
                    .fontColor('#999999')
                    .margin({ bottom: 4 })
                  Text(calculateAge(this.pet.birthDate))
                    .fontSize(16)
                    .fontWeight(FontWeight.Medium)
                    .fontColor('#333333')
                }
                .layoutWeight(1)

                Column() {
                  Text('体重')
                    .fontSize(12)
                    .fontColor('#999999')
                    .margin({ bottom: 4 })
                  Text(this.pet.weight > 0 ? `${this.pet.weight.toFixed(1)}kg` : '-')
                    .fontSize(16)
                    .fontWeight(FontWeight.Medium)
                    .fontColor('#333333')
                }
                .layoutWeight(1)

                Column() {
                  Text('生日')
                    .fontSize(12)
                    .fontColor('#999999')
                    .margin({ bottom: 4 })
                  Text(formatDate(this.pet.birthDate))
                    .fontSize(14)
                    .fontWeight(FontWeight.Medium)
                    .fontColor('#333333')
                }
                .layoutWeight(1)
              }
              .width('100%')
            }
            .width('100%')
            .padding(20)
            .backgroundColor('#FFFFFF')
            .margin({ bottom: 12 })

            Column() {
              Row() {
                Text('快捷功能')
                  .fontSize(16)
                  .fontWeight(FontWeight.Bold)
                  .fontColor('#333333')
                Blank()
              }
              .width('100%')
              .margin({ bottom: 16 })

              Grid() {
                GridItem() {
                  Column() {
                    Text('📝')
                      .fontSize(32)
                      .margin({ bottom: 8 })
                    Text('记录事件')
                      .fontSize(14)
                      .fontColor('#333333')
                  }
                  .width('100%')
                  .padding({ top: 20, bottom: 20 })
                  .backgroundColor('#F8F8F8')
                  .borderRadius(12)
                  .onClick(() => {
                    this.goToAddEvent();
                  })
                }

                GridItem() {
                  Column() {
                    Text('📊')
                      .fontSize(32)
                      .margin({ bottom: 8 })
                    Text('体重趋势')
                      .fontSize(14)
                      .fontColor('#333333')
                  }
                  .width('100%')
                  .padding({ top: 20, bottom: 20 })
                  .backgroundColor('#F8F8F8')
                  .borderRadius(12)
                  .onClick(() => {
                    this.goToWeightChart();
                  })
                }

                GridItem() {
                  Column() {
                    Text('⏰')
                      .fontSize(32)
                      .margin({ bottom: 8 })
                    Text('健康提醒')
                      .fontSize(14)
                      .fontColor('#333333')
                  }
                  .width('100%')
                  .padding({ top: 20, bottom: 20 })
                  .backgroundColor('#F8F8F8')
                  .borderRadius(12)
                  .onClick(() => {
                    this.goToReminders();
                  })
                }

                GridItem() {
                  Column() {
                    Text('📸')
                      .fontSize(32)
                      .margin({ bottom: 8 })
                    Text('相册')
                      .fontSize(14)
                      .fontColor('#333333')
                  }
                  .width('100%')
                  .padding({ top: 20, bottom: 20 })
                  .backgroundColor('#F8F8F8')
                  .borderRadius(12)
                  .onClick(() => {
                    this.goToGallery();
                  })
                }
              }
              .columnsTemplate('1fr 1fr')
              .columnsGap(12)
              .rowsGap(12)
              .width('100%')
            }
            .width('100%')
            .padding(16)
            .backgroundColor('#FFFFFF')
            .margin({ bottom: 12 })

            Column() {
              Row() {
                Text('最近记录')
                  .fontSize(16)
                  .fontWeight(FontWeight.Bold)
                  .fontColor('#333333')
                Blank()
                Text('查看全部')
                  .fontSize(14)
                  .fontColor('#007AFF')
                  .onClick(() => {
                    this.goToEventList();
                  })
              }
              .width('100%')
              .margin({ bottom: 12 })

              if (this.recentEvents.length === 0) {
                Column() {
                  Text('📝')
                    .fontSize(36)
                    .margin({ bottom: 12 })
                  Text('暂无记录')
                    .fontSize(14)
                    .fontColor('#999999')
                }
                .width('100%')
                .padding({ top: 40, bottom: 40 })
              } else {
                Column({ space: 12 }) {
                  ForEach(this.recentEvents, (event: Event) => {
                    EventListItem({ event: event })
                  }, (event: Event) => event.id)
                }
              }
            }
            .width('100%')
            .padding(16)
            .backgroundColor('#FFFFFF')
            .margin({ bottom: 12 })

            Column() {
              Row() {
                Text('照片')
                  .fontSize(16)
                  .fontWeight(FontWeight.Bold)
                  .fontColor('#333333')
                Blank()
                Text('查看全部')
                  .fontSize(14)
                  .fontColor('#007AFF')
                  .onClick(() => {
                    this.goToGallery();
                  })
              }
              .width('100%')
              .margin({ bottom: 12 })

              if (this.recentPhotos.length === 0) {
                Column() {
                  Text('📸')
                    .fontSize(36)
                    .margin({ bottom: 12 })
                  Text('暂无照片')
                    .fontSize(14)
                    .fontColor('#999999')
                }
                .width('100%')
                .padding({ top: 40, bottom: 40 })
              } else {
                Grid() {
                  ForEach(this.recentPhotos, (photo: Photo) => {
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
                    }
                  }, (photo: Photo) => photo.id)
                }
                .columnsTemplate('1fr 1fr 1fr')
                .columnsGap(8)
                .rowsGap(8)
                .width('100%')
              }
            }
            .width('100%')
            .padding(16)
            .backgroundColor('#FFFFFF')
          }
        }
        .width('100%')
      }
      .layoutWeight(1)
      .width('100%')
    }
    .width('100%')
    .height('100%')
    .backgroundColor('#F5F5F5')
  }
}

@Component
struct EventListItem {
  event: Event;

  build() {
    Row() {
      Text(getEventTypeIcon(this.event.type))
        .fontSize(24)
        .width(40)
        .height(40)
        .borderRadius(8)
        .backgroundColor('#F5F5F5')
        .textAlign(TextAlign.Center)
        .margin({ right: 12 })

      Column() {
        Text(this.event.title)
          .fontSize(15)
          .fontColor('#333333')
          .margin({ bottom: 2 })

        if (this.event.type === EventType.WEIGHT && this.event.weight) {
          Text(`${this.event.weight.toFixed(1)}kg`)
            .fontSize(13)
            .fontColor('#007AFF')
        }
      }
      .alignItems(HorizontalAlign.Start)
      .layoutWeight(1)

      Text(formatDate(this.event.eventTime))
        .fontSize(12)
        .fontColor('#999999')
    }
    .width('100%')
  }
}
