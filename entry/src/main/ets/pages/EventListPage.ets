import { router } from '@kit.ArkUI';
import { common } from '@kit.AbilityKit';
import { Event, EventType, getEventTypeName, getEventTypeIcon } from '../model/Event';
import { Pet } from '../model/Pet';
import { StorageUtils } from '../utils/StorageUtils';
import { formatDateTime } from '../utils/DateUtils';
import { NavBar } from '../components/NavBar';

@Entry
@Component
struct EventListPage {
  @State events: Event[] = [];
  @State pet: Pet | null = null;
  @State petId: string = '';
  @State selectedType: EventType | null = null;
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

    let allEvents = await StorageUtils.getInstance().getEventsByPetId(this.petId);
    if (this.selectedType !== null) {
      allEvents = allEvents.filter(e => e.type === this.selectedType);
    }
    this.events = allEvents;
  }

  goBack(): void {
    router.back();
  }

  goToAddEvent(): void {
    router.pushUrl({
      url: 'pages/EventFormPage',
      params: {
        petId: this.petId
      }
    });
  }

  filterByType(type: EventType | null): void {
    this.selectedType = type;
    this.loadData();
  }

  getFilterTypes(): { label: string; value: EventType | null }[] {
    return [
      { label: '全部', value: null },
      { label: '喂食', value: EventType.FEED },
      { label: '清洁', value: EventType.CLEAN },
      { label: '体重', value: EventType.WEIGHT },
      { label: '疫苗', value: EventType.VACCINE },
      { label: '驱虫', value: EventType.DEWORM }
    ];
  }

  build() {
    Column() {
      NavBar({
        title: this.pet ? `${this.pet.name}的记录` : '记录列表',
        showBack: true,
        showRight: true,
        rightTitle: '添加',
        onBackClick: () => {
          this.goBack();
        },
        onRightClick: () => {
          this.goToAddEvent();
        }
      })

      Column() {
        List({ scroller: new Scroller(), space: 8 }) {
          ListItem() {
            Scroll() {
              Row({ space: 8 }) {
                ForEach(this.getFilterTypes(), (item: { label: string; value: EventType | null }) => {
                  Text(item.label)
                    .fontSize(14)
                    .fontColor(this.selectedType === item.value ? '#FFFFFF' : '#333333')
                    .padding({ left: 16, right: 16, top: 8, bottom: 8 })
                    .backgroundColor(this.selectedType === item.value ? '#007AFF' : '#F5F5F5')
                    .borderRadius(16)
                    .onClick(() => {
                      this.filterByType(item.value);
                    })
                })
              }
              .padding({ left: 16, right: 16 })
            }
            .scrollBar(BarState.Off)
            .width('100%')
          }

          if (this.events.length === 0) {
            ListItem() {
              Column() {
                Text('📝')
                  .fontSize(48)
                  .margin({ bottom: 16 })
                Text('暂无记录')
                  .fontSize(16)
                  .fontColor('#666666')
                  .margin({ bottom: 8 })
                Text('点击右上角添加按钮开始记录')
                  .fontSize(14)
                  .fontColor('#999999')
              }
              .width('100%')
              .padding({ top: 60, bottom: 60 })
            }
          } else {
            ForEach(this.events, (event: Event) => {
              ListItem() {
                Column() {
                  Row() {
                    Text(getEventTypeIcon(event.type))
                      .fontSize(28)
                      .width(48)
                      .height(48)
                      .borderRadius(8)
                      .backgroundColor('#F5F5F5')
                      .textAlign(TextAlign.Center)
                      .margin({ right: 12 })

                    Column() {
                      Text(event.title)
                        .fontSize(16)
                        .fontWeight(FontWeight.Medium)
                        .fontColor('#333333')
                        .margin({ bottom: 4 })

                      if (event.description) {
                        Text(event.description)
                          .fontSize(14)
                          .fontColor('#666666')
                          .maxLines(1)
                          .textOverflow({ overflow: TextOverflow.Ellipsis })
                          .margin({ bottom: 4 })
                      }

                      if (event.type === EventType.WEIGHT && event.weight) {
                        Text(`体重: ${event.weight.toFixed(1)}kg`)
                          .fontSize(14)
                          .fontColor('#007AFF')
                          .fontWeight(FontWeight.Medium)
                          .margin({ bottom: 4 })
                      }

                      Text(formatDateTime(event.eventTime))
                        .fontSize(12)
                        .fontColor('#999999')
                    }
                    .alignItems(HorizontalAlign.Start)
                    .layoutWeight(1)
                  }
                  .width('100%')
                  .padding(16)
                }
                .backgroundColor('#FFFFFF')
                .borderRadius(12)
              }
            }, (event: Event) => event.id)
          }
        }
        .layoutWeight(1)
        .width('100%')
        .padding(16)
      }
      .width('100%')
      .layoutWeight(1)
    }
    .width('100%')
    .height('100%')
    .backgroundColor('#F5F5F5')
  }
}
