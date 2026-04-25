import { router } from '@kit.ArkUI';
import { common } from '@kit.AbilityKit';
import { Reminder, ReminderType, getReminderTypeName, getReminderTypeIcon } from '../model/Reminder';
import { Pet } from '../model/Pet';
import { StorageUtils, generateId } from '../utils/StorageUtils';
import { formatDateTime, getDaysUntil, formatDate, formatTime } from '../utils/DateUtils';
import { NavBar } from '../components/NavBar';

@Entry
@Component
struct ReminderListPage {
  @State petId: string = '';
  @State pet: Pet | null = null;
  @State reminders: Reminder[] = [];
  @State showAddDialog: boolean = false;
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

  showAddReminderDialog(): void {
    if (this.context) {
      this.dialogController = new CustomDialogController({
        builder: AddReminderDialog({
          petId: this.petId,
          onConfirm: () => {
            this.showAddDialog = false;
            this.loadData();
            this.dialogController?.close();
          },
          onCancel: () => {
            this.showAddDialog = false;
            this.dialogController?.close();
          }
        }),
        isModal: true,
        autoCancel: true,
        alignment: DialogAlignment.Bottom
      });
      this.dialogController.open();
    }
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
          this.showAddReminderDialog();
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
                ReminderItem({
                  reminder: reminder,
                  onToggle: (isEnabled: boolean) => {
                    this.toggleReminder(reminder, isEnabled);
                  },
                  onDelete: () => {
                    this.deleteReminder(reminder);
                  }
                })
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
struct ReminderItem {
  reminder: Reminder;
  onToggle?: (isEnabled: boolean) => void;
  onDelete?: () => void;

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
          this.buildTypeSelector()
          this.buildFormItem('标题', this.title, (value) => { this.title = value; }, '请输入提醒标题')
          this.buildDateSelector()
          this.buildTimeSelector()
          this.buildFormItem('备注', this.description, (value) => { this.description = value; }, '请输入备注信息', true)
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
  }

  @Builder
  buildFormItem(label: string, value: string, onChange: (value: string) => void, placeholder: string, isTextArea: boolean = false) {
    Column() {
      Text(label)
        .fontSize(14)
        .fontColor('#666666')
        .margin({ bottom: 8 })

      if (isTextArea) {
        TextArea({ text: value, placeholder: placeholder })
          .width('100%')
          .height(100)
          .backgroundColor('#F5F5F5')
          .borderRadius(8)
          .padding({ left: 12, right: 12, top: 12, bottom: 12 })
          .onChange((newValue: string) => {
            onChange(newValue);
          })
      } else {
        TextInput({ text: value, placeholder: placeholder })
          .width('100%')
          .height(48)
          .backgroundColor('#F5F5F5')
          .borderRadius(8)
          .padding({ left: 12, right: 12 })
          .onChange((newValue: string) => {
            onChange(newValue);
          })
      }
    }
    .width('100%')
  }

  @Builder
  buildTypeSelector() {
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
      })
    }
    .width('100%')
  }

  @Builder
  buildDateSelector() {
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
      })
    }
    .width('100%')
  }

  @Builder
  buildTimeSelector() {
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
        TimePickerDialog({
          selected: new Date(this.reminderTime),
          onAccept: (value: TimePickerResult) => {
            const selectedTime = new Date();
            selectedTime.setHours(value.hour, value.minute, 0, 0);
            this.reminderTime = selectedTime.getTime();
          }
        })
      })
    }
    .width('100%')
  }
}
