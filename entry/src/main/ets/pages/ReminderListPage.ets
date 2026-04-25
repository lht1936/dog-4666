import { router } from '@kit.ArkUI';
import { common } from '@kit.AbilityKit';
import { Reminder, ReminderType, getReminderTypeName, getReminderTypeIcon } from '../model/Reminder';
import { Pet } from '../model/Pet';
import { StorageUtils, generateId } from '../utils/StorageUtils';
import { formatDateTime, getDaysUntil } from '../utils/DateUtils';
import { NavBar } from '../components/NavBar';

@Entry
@Component
struct ReminderListPage {
  @State petId: string = '';
  @State pet: Pet | null = null;
  @State reminders: Reminder[] = [];
  @State showAddDialog: boolean = false;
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

    this.reminders = await StorageUtils.getInstance().getRemindersByPetId(this.petId);
  }

  goBack(): void {
    router.back();
  }

  async toggleReminder(reminder: Reminder, isEnabled: boolean): Promise<void> {
    reminder.isEnabled = isEnabled;
    await StorageUtils.getInstance().updateReminder(reminder);
    this.reminders = await StorageUtils.getInstance().getRemindersByPetId(this.petId);
  }

  async deleteReminder(reminder: Reminder): Promise<void> {
    await StorageUtils.getInstance().deleteReminder(reminder.id);
    this.reminders = await StorageUtils.getInstance().getRemindersByPetId(this.petId);
  }

  build() {
    Column() {
      NavBar({
        title: '健康提醒',
        showBack: true,
        showRight: true,
        rightTitle: '添加',
        onBackClick: () => {
          this.goBack();
        },
        onRightClick: () => {
          this.showAddDialog = true;
        }
      })

      Column() {
        if (this.reminders.length === 0) {
          Column() {
            Text('⏰')
              .fontSize(48)
              .margin({ bottom: 16 })
            Text('暂无提醒')
              .fontSize(16)
              .fontColor('#666666')
              .margin({ bottom: 8 })
            Text('点击右上角添加提醒')
              .fontSize(14)
              .fontColor('#999999')
          }
          .width('100%')
          .padding({ top: 80, bottom: 80 })
          .backgroundColor('#FFFFFF')
        } else {
          List({ scroller: new Scroller(), space: 12 }) {
            ForEach(this.reminders, (reminder: Reminder) => {
              ListItem() {
                Row() {
                  Text(getReminderTypeIcon(reminder.type))
                    .fontSize(28)
                    .width(48)
                    .height(48)
                    .borderRadius(8)
                    .backgroundColor('#F5F5F5')
                    .textAlign(TextAlign.Center)
                    .margin({ right: 12 })

                  Column() {
                    Text(reminder.title)
                      .fontSize(16)
                      .fontWeight(FontWeight.Medium)
                      .fontColor(reminder.isEnabled ? '#333333' : '#999999')
                      .margin({ bottom: 4 })

                    if (reminder.description) {
                      Text(reminder.description)
                        .fontSize(14)
                        .fontColor(reminder.isEnabled ? '#666666' : '#CCCCCC')
                        .maxLines(1)
                        .textOverflow({ overflow: TextOverflow.Ellipsis })
                        .margin({ bottom: 4 })
                    }

                    Row() {
                      Text(formatDateTime(reminder.reminderTime))
                        .fontSize(12)
                        .fontColor(reminder.isEnabled ? '#999999' : '#CCCCCC')

                      Blank()

                      if (reminder.isEnabled) {
                        const daysUntil = getDaysUntil(reminder.reminderTime);
                        if (daysUntil <= 0) {
                          Text('今天')
                            .fontSize(12)
                            .fontColor('#FF3B30')
                            .fontWeight(FontWeight.Medium)
                        } else if (daysUntil <= 3) {
                          Text(`${daysUntil}天后`)
                            .fontSize(12)
                            .fontColor('#FF9500')
                            .fontWeight(FontWeight.Medium)
                        } else {
                          Text(`${daysUntil}天后`)
                            .fontSize(12)
                            .fontColor('#999999')
                        }
                      }
                    }
                    .width('100%')
                  }
                  .alignItems(HorizontalAlign.Start)
                  .layoutWeight(1)

                  Toggle({ type: ToggleType.Switch, isOn: reminder.isEnabled })
                    .onChange((isOn: boolean) => {
                      this.toggleReminder(reminder, isOn);
                    })
                    .margin({ left: 8 })
                }
                .width('100%')
                .padding(16)
                .backgroundColor('#FFFFFF')
                .borderRadius(12)
                .opacity(reminder.isEnabled ? 1 : 0.6)
              }
              .swipeAction({ end: this.buildDeleteAction(reminder) })
            }, (reminder: Reminder) => reminder.id)
          }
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

    if (this.showAddDialog) {
      CustomDialogController({
        builder: () => {
          AddReminderDialog({
            petId: this.petId,
            onConfirm: () => {
              this.showAddDialog = false;
              this.loadData();
            },
            onCancel: () => {
              this.showAddDialog = false;
            }
          })
        },
        isModal: true,
        autoCancel: true,
        alignment: DialogAlignment.Bottom
      }).open();
    }
  }

  @Builder
  buildDeleteAction(reminder: Reminder) {
    Button() {
      Text('删除')
        .fontSize(14)
        .fontColor('#FFFFFF')
    }
    .width(80)
    .height('100%')
    .backgroundColor('#FF3B30')
    .onClick(() => {
      this.deleteReminder(reminder);
    })
  }
}

@Component
struct AddReminderDialog {
  petId: string = '';
  onConfirm?: () => void;
  onCancel?: () => void;
  @State title: string = '';
  @State type: ReminderType = ReminderType.FEED;
  @State description: string = '';
  @State reminderDate: number = Date.now();
  @State reminderTime: number = Date.now();
  @State showTypePicker: boolean = false;
  @State showDatePicker: boolean = false;
  @State showTimePicker: boolean = false;

  getTypeOptions(): { label: string; value: ReminderType }[] {
    return [
      { label: '喂食提醒', value: ReminderType.FEED },
      { label: '清洁提醒', value: ReminderType.CLEAN },
      { label: '疫苗提醒', value: ReminderType.VACCINE },
      { label: '驱虫提醒', value: ReminderType.DEWORM },
      { label: '自定义提醒', value: ReminderType.CUSTOM }
    ];
  }

  getDefaultTitle(type: ReminderType): string {
    switch (type) {
      case ReminderType.FEED:
        return '喂食提醒';
      case ReminderType.CLEAN:
        return '清洁提醒';
      case ReminderType.VACCINE:
        return '疫苗接种提醒';
      case ReminderType.DEWORM:
        return '驱虫提醒';
      case ReminderType.CUSTOM:
        return '自定义提醒';
      default:
        return '提醒';
    }
  }

  async saveReminder(): Promise<void> {
    if (!this.title.trim()) {
      return;
    }

    const date = new Date(this.reminderDate);
    const time = new Date(this.reminderTime);
    date.setHours(time.getHours(), time.getMinutes(), 0, 0);

    const reminder: Reminder = {
      id: generateId(),
      petId: this.petId,
      type: this.type,
      title: this.title.trim(),
      description: this.description.trim(),
      reminderTime: date.getTime(),
      repeatInterval: 0,
      isEnabled: true,
      createTime: Date.now()
    };

    await StorageUtils.getInstance().addReminder(reminder);

    if (this.onConfirm) {
      this.onConfirm();
    }
  }

  build() {
    Column() {
      Row() {
        Text('取消')
          .fontSize(16)
          .fontColor('#666666')
          .padding(16)
          .onClick(() => {
            if (this.onCancel) {
              this.onCancel();
            }
          })

        Text('添加提醒')
          .fontSize(16)
          .fontWeight(FontWeight.Bold)
          .fontColor('#333333')
          .layoutWeight(1)
          .textAlign(TextAlign.Center)

        Text('保存')
          .fontSize(16)
          .fontColor('#007AFF')
          .padding(16)
          .onClick(() => {
            this.saveReminder();
          })
      }
      .width('100%')
      .height(56)
      .backgroundColor('#FFFFFF')

      Scroll() {
        Column({ space: 16 }) {
          Column() {
            Text('类型')
              .fontSize(14)
              .fontColor('#666666')
              .margin({ bottom: 8 })

            Row() {
              Text(getReminderTypeName(this.type))
                .fontSize(16)
                .fontColor('#333333')
              Blank()
              Text('▼')
                .fontSize(12)
                .fontColor('#999999')
            }
            .width('100%')
            .height(48)
            .backgroundColor('#F5F5F5')
            .borderRadius(8)
            .padding({ left: 12, right: 12 })
            .onClick(() => {
              this.showTypePicker = true;
            })
          }
          .width('100%')

          Column() {
            Text('标题')
              .fontSize(14)
              .fontColor('#666666')
              .margin({ bottom: 8 })

            TextInput({ text: this.title, placeholder: '请输入提醒标题' })
              .width('100%')
              .height(48)
              .backgroundColor('#F5F5F5')
              .borderRadius(8)
              .padding({ left: 12, right: 12 })
              .onChange((value: string) => {
                this.title = value;
              })
          }
          .width('100%')

          Column() {
            Text('日期')
              .fontSize(14)
              .fontColor('#666666')
              .margin({ bottom: 8 })

            Row() {
              Text(formatDate(this.reminderDate))
                .fontSize(16)
                .fontColor('#333333')
              Blank()
              Text('▼')
                .fontSize(12)
                .fontColor('#999999')
            }
            .width('100%')
            .height(48)
            .backgroundColor('#F5F5F5')
            .borderRadius(8)
            .padding({ left: 12, right: 12 })
            .onClick(() => {
              this.showDatePicker = true;
            })
          }
          .width('100%')

          Column() {
            Text('时间')
              .fontSize(14)
              .fontColor('#666666')
              .margin({ bottom: 8 })

            Row() {
              Text(formatTime(this.reminderTime))
                .fontSize(16)
                .fontColor('#333333')
              Blank()
              Text('▼')
                .fontSize(12)
                .fontColor('#999999')
            }
            .width('100%')
            .height(48)
            .backgroundColor('#F5F5F5')
            .borderRadius(8)
            .padding({ left: 12, right: 12 })
            .onClick(() => {
              this.showTimePicker = true;
            })
          }
          .width('100%')

          Column() {
            Text('备注')
              .fontSize(14)
              .fontColor('#666666')
              .margin({ bottom: 8 })

            TextArea({ text: this.description, placeholder: '请输入备注信息' })
              .width('100%')
              .height(100)
              .backgroundColor('#F5F5F5')
              .borderRadius(8)
              .padding({ left: 12, right: 12, top: 12, bottom: 12 })
              .onChange((value: string) => {
                this.description = value;
              })
          }
          .width('100%')
        }
        .width('100%')
        .padding(16)
      }
      .layoutWeight(1)
      .width('100%')
      .backgroundColor('#FFFFFF')
    }
    .width('100%')
    .height('70%')
    .backgroundColor('#FFFFFF')
    .borderRadius({ topLeft: 16, topRight: 16 })

    if (this.showTypePicker) {
      CustomDialogController({
        builder: () => {
          ListPickerDialog<ReminderType>({
            title: '选择类型',
            options: this.getTypeOptions(),
            selectedValue: this.type,
            onConfirm: (value: ReminderType) => {
              this.type = value;
              if (!this.title.trim()) {
                this.title = this.getDefaultTitle(value);
              }
              this.showTypePicker = false;
            },
            onCancel: () => {
              this.showTypePicker = false;
            }
          })
        },
        isModal: true,
        autoCancel: true
      }).open();
    }

    if (this.showDatePicker) {
      DatePickerDialog({
        start: new Date(),
        end: new Date(Date.now() + 365 * 24 * 60 * 60 * 1000 * 5),
        selected: new Date(this.reminderDate),
        lunar: false,
        onAccept: (value: DatePickerResult) => {
          const selectedDate = new Date(value.year, value.month, value.day);
          this.reminderDate = selectedDate.getTime();
        }
      })
    }

    if (this.showTimePicker) {
      TimePickerDialog({
        selected: new Date(this.reminderTime),
        onAccept: (value: TimePickerResult) => {
          const selectedTime = new Date();
          selectedTime.setHours(value.hour, value.minute, 0, 0);
          this.reminderTime = selectedTime.getTime();
        }
      })
    }
  }
}

@Component
struct ListPickerDialog<T> {
  title: string = '';
  options: { label: string; value: T }[] = [];
  selectedValue: T;
  onConfirm?: (value: T) => void;
  onCancel?: () => void;
  @State selectedIndex: number = 0;

  aboutToAppear(): void {
    const index = this.options.findIndex(opt => opt.value === this.selectedValue);
    if (index !== -1) {
      this.selectedIndex = index;
    }
  }

  build() {
    Column() {
      Row() {
        Text('取消')
          .fontSize(16)
          .fontColor('#666666')
          .padding(16)
          .onClick(() => {
            if (this.onCancel) {
              this.onCancel();
            }
          })

        Text(this.title)
          .fontSize(16)
          .fontWeight(FontWeight.Bold)
          .fontColor('#333333')
          .layoutWeight(1)
          .textAlign(TextAlign.Center)

        Text('确定')
          .fontSize(16)
          .fontColor('#007AFF')
          .padding(16)
          .onClick(() => {
            if (this.onConfirm && this.options[this.selectedIndex]) {
              this.onConfirm(this.options[this.selectedIndex].value);
            }
          })
      }
      .width('100%')
      .height(56)
      .backgroundColor('#FFFFFF')

      List({ scroller: new Scroller() }) {
        ForEach(this.options, (option: { label: string; value: T }, index: number) => {
          ListItem() {
            Text(option.label)
              .fontSize(18)
              .fontColor(this.selectedIndex === index ? '#007AFF' : '#333333')
              .fontWeight(this.selectedIndex === index ? FontWeight.Bold : FontWeight.Normal)
              .padding(16)
          }
          .onClick(() => {
            this.selectedIndex = index;
          })
        })
      }
      .backgroundColor('#FFFFFF')
      .height(220)
    }
    .width('100%')
    .backgroundColor('#FFFFFF')
    .borderRadius({ topLeft: 16, topRight: 16 })
  }
}
