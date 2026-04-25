import { router } from '@kit.ArkUI';
import { common } from '@kit.AbilityKit';
import { Event, EventType } from '../model/Event';
import { Pet } from '../model/Pet';
import { StorageUtils } from '../utils/StorageUtils';
import { formatDate } from '../utils/DateUtils';
import { NavBar } from '../components/NavBar';

interface WeightDataPoint {
  date: string;
  weight: number;
  timestamp: number;
}

@Entry
@Component
struct WeightChartPage {
  @State petId: string = '';
  @State pet: Pet | null = null;
  @State weightEvents: Event[] = [];
  @State chartData: WeightDataPoint[] = [];
  @State minWeight: number = 0;
  @State maxWeight: number = 0;
  @State avgWeight: number = 0;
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

    const allEvents = await StorageUtils.getInstance().getEventsByPetId(this.petId);
    this.weightEvents = allEvents
      .filter(e => e.type === EventType.WEIGHT && e.weight !== undefined)
      .sort((a, b) => a.eventTime - b.eventTime);

    this.chartData = this.weightEvents.map(e => ({
      date: formatDate(e.eventTime),
      weight: e.weight || 0,
      timestamp: e.eventTime
    }));

    if (this.chartData.length > 0) {
      const weights = this.chartData.map(d => d.weight);
      this.minWeight = Math.min(...weights);
      this.maxWeight = Math.max(...weights);
      this.avgWeight = weights.reduce((a, b) => a + b, 0) / weights.length;
    }
  }

  goBack(): void {
    router.back();
  }

  goToAddWeight(): void {
    router.pushUrl({
      url: 'pages/EventFormPage',
      params: {
        petId: this.petId
      }
    });
  }

  build() {
    Column() {
      NavBar({
        title: '体重趋势',
        showBack: true,
        showRight: true,
        rightTitle: '记录',
        onBackClick: () => {
          this.goBack();
        },
        onRightClick: () => {
          this.goToAddWeight();
        }
      })

      Scroll() {
        Column() {
          if (this.chartData.length < 2) {
            Column() {
              Text('📊')
                .fontSize(48)
                .margin({ bottom: 16 })
              Text('暂无足够的体重数据')
                .fontSize(16)
                .fontColor('#666666')
                .margin({ bottom: 8 })
              Text('请至少记录两次体重')
                .fontSize(14)
                .fontColor('#999999')
            }
            .width('100%')
            .padding({ top: 80, bottom: 80 })
            .backgroundColor('#FFFFFF')
            .margin({ bottom: 12 })
          } else {
            Column() {
              Row() {
                Text('体重趋势图')
                  .fontSize(16)
                  .fontWeight(FontWeight.Bold)
                  .fontColor('#333333')
                Blank()
              }
              .width('100%')
              .margin({ bottom: 16 })

              this.WeightChart()

              Row() {
                Column() {
                  Text('当前体重')
                    .fontSize(12)
                    .fontColor('#999999')
                    .margin({ bottom: 4 })
                  Text(this.chartData.length > 0 ? `${this.chartData[this.chartData.length - 1].weight.toFixed(1)}kg` : '-')
                    .fontSize(20)
                    .fontWeight(FontWeight.Bold)
                    .fontColor('#007AFF')
                }
                .layoutWeight(1)

                Column() {
                  Text('最高体重')
                    .fontSize(12)
                    .fontColor('#999999')
                    .margin({ bottom: 4 })
                  Text(this.chartData.length > 0 ? `${this.maxWeight.toFixed(1)}kg` : '-')
                    .fontSize(20)
                    .fontWeight(FontWeight.Bold)
                    .fontColor('#FF3B30')
                }
                .layoutWeight(1)

                Column() {
                  Text('最低体重')
                    .fontSize(12)
                    .fontColor('#999999')
                    .margin({ bottom: 4 })
                  Text(this.chartData.length > 0 ? `${this.minWeight.toFixed(1)}kg` : '-')
                    .fontSize(20)
                    .fontWeight(FontWeight.Bold)
                    .fontColor('#FF9500')
                }
                .layoutWeight(1)

                Column() {
                  Text('平均体重')
                    .fontSize(12)
                    .fontColor('#999999')
                    .margin({ bottom: 4 })
                  Text(this.chartData.length > 0 ? `${this.avgWeight.toFixed(1)}kg` : '-')
                    .fontSize(20)
                    .fontWeight(FontWeight.Bold)
                    .fontColor('#34C759')
                }
                .layoutWeight(1)
              }
              .width('100%')
              .margin({ top: 16 })
            }
            .width('100%')
            .padding(16)
            .backgroundColor('#FFFFFF')
            .margin({ bottom: 12 })
          }

          if (this.weightEvents.length > 0) {
            Column() {
              Row() {
                Text('历史记录')
                  .fontSize(16)
                  .fontWeight(FontWeight.Bold)
                  .fontColor('#333333')
                Blank()
              }
              .width('100%')
              .margin({ bottom: 12 })

              Column({ space: 12 }) {
                ForEach(this.weightEvents.reverse(), (event: Event) => {
                  Row() {
                    Column() {
                      Text(formatDate(event.eventTime))
                        .fontSize(14)
                        .fontColor('#333333')
                        .margin({ bottom: 2 })
                      if (event.description) {
                        Text(event.description)
                          .fontSize(12)
                          .fontColor('#999999')
                      }
                    }
                    .alignItems(HorizontalAlign.Start)
                    .layoutWeight(1)

                    if (event.weight) {
                      Text(`${event.weight.toFixed(1)}kg`)
                        .fontSize(18)
                        .fontWeight(FontWeight.Bold)
                        .fontColor('#007AFF')
                    }
                  }
                  .width('100%')
                  .padding(16)
                  .backgroundColor('#F8F8F8')
                  .borderRadius(12)
                }, (event: Event) => event.id)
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

  @Builder
  WeightChart() {
    if (this.chartData.length < 2) {
      return;
    }

    const chartWidth = 300;
    const chartHeight = 200;
    const padding = 40;
    const pointRadius = 6;

    const weights = this.chartData.map(d => d.weight);
    const minW = Math.min(...weights);
    const maxW = Math.max(...weights);
    const range = maxW - minW > 0 ? maxW - minW : 1;

    Column() {
      Row() {
        Column({ space: 8 }) {
          Text(`${maxW.toFixed(1)}kg`)
            .fontSize(10)
            .fontColor('#999999')
            .height(chartHeight / 4)
            .textAlign(TextAlign.End)

          Text(`${((minW + maxW) / 2).toFixed(1)}kg`)
            .fontSize(10)
            .fontColor('#999999')
            .height(chartHeight / 2)
            .textAlign(TextAlign.End)

          Text(`${minW.toFixed(1)}kg`)
            .fontSize(10)
            .fontColor('#999999')
            .height(chartHeight / 4)
            .textAlign(TextAlign.End)
        }
        .width(50)
        .justifyContent(FlexAlign.SpaceBetween)

        Stack({ alignContent: Alignment.BottomStart }) {
          Column() {
            Row() {
              Divider()
                .color('#EEEEEE')
                .strokeWidth(1)
                .layoutWeight(1)
            }
            .layoutWeight(1)

            Row() {
              Divider()
                .color('#EEEEEE')
                .strokeWidth(1)
                .layoutWeight(1)
            }
            .layoutWeight(1)
          }
          .width('100%')
          .height('100%')

          Canvas(this.getPathBuilder())
            .width('100%')
            .height('100%')
            .onReady(() => {
            })
        }
        .layoutWeight(1)
        .height(chartHeight)
        .margin({ left: 8 })
      }
      .width('100%')

      Row() {
        Blank()
          .width(50)

        Row() {
          ForEach(this.chartData, (data: WeightDataPoint, index: number) => {
            Text(data.date.substring(5))
              .fontSize(10)
              .fontColor('#999999')
              .layoutWeight(1)
              .textAlign(TextAlign.Center)
          }, (data: WeightDataPoint) => data.timestamp.toString())
        }
        .layoutWeight(1)
        .margin({ left: 8 })
      }
      .width('100%')
      .margin({ top: 8 })
    }
    .width('100%')
  }

  getPathBuilder(): object {
    return {
      constructor: function () {
      }
    };
  }
}
