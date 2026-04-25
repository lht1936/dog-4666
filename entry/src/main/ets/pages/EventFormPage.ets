import { router } from '@kit.ArkUI';
import { common } from '@kit.AbilityKit';
import { Event, EventType, getEventTypeName } from '../model/Event';
import { Pet } from '../model/Pet';
import { StorageUtils, generateId } from '../utils/StorageUtils';
import { formatDate, formatTime } from '../utils/DateUtils';
import { NavBar } from '../components/NavBar';

@Entry
@Component
struct EventFormPage {
  @State title: string = '';
  @State type: EventType = EventType.FEED;
  @State description: string = '';
  @State weightStr: string = '';
  @State eventDate: number = Date.now();
  @State eventTime: number = Date.now();
  @State petId: string = '';
  @State pet: Pet | null = null;
  private context: common.UIAbilityContext | null = null;
  private dialogController: CustomDialogController | null = null;
  @State showTypePicker: boolean = false;
  @State showDatePicker: boolean = false;
  @State showTimePicker: boolean = false;

  aboutToAppear(): void {
    this.context = getContext(this) as common.UIAbilityContext;
    this.initStorage();
    this.loadParams();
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
      this.loadPet();
    }
  }

  async loadPet(): Promise<void> {
    const pets = await StorageUtils.getInstance().getPets();
    this.pet = pets.find(p => p.id === this.petId) || null;
  }

  goBack(): void {
    router.back();
  }

  async saveEvent(): Promise<void> {
    if (!this.title.trim()) {
      return;
    }

    const date = new Date(this.eventDate);
    const time = new Date(this.eventTime);
    date.setHours(time.getHours(), time.getMinutes(), 0, 0);

    const event: Event = {
      id: generateId(),
      petId: this.petId,
      type: this.type,
      title: this.title.trim(),
      description: this.description.trim(),
      eventTime: date.getTime(),
      weight: this.type === EventType.WEIGHT && this.weightStr ? parseFloat(this.weightStr) : undefined,
      createTime: Date.now()
    };

    await StorageUtils.getInstance().addEvent(event);

    if (this.type === EventType.WEIGHT && event.weight && this.pet) {
      this.pet.weight = event.weight;
      await StorageUtils.getInstance().updatePet(this.pet);
    }

    this.goBack();
  }

  getTypeOptions(): { label: string; value: EventType }[] {
    return [
      { label: '喂食', value: EventType.FEED },
      { label: '清洁', value: EventType.CLEAN },
      { label: '体重', value: EventType.WEIGHT },
      { label: '疫苗', value: EventType.VACCINE },
      { label: '驱虫', value: EventType.DEWORM }
    ];
  }

  getDefaultTitle(type: EventType): string {
    switch (type) {
      case EventType.FEED:
        return '喂食记录';
      case EventType.CLEAN:
        return '清洁记录';
      case EventType.WEIGHT:
        return '体重记录';
      case EventType.VACCINE:
        return '疫苗接种';
      case EventType.DEWORM:
        return '驱虫记录';
      default:
        return '其他记录';
    }
  }

  showTypePickerDialog(): void {
    if (this.context) {
      this.dialogController = new CustomDialogController({
        builder: TypeListDialog({
          title: '选择类型',
          options: this.getTypeOptions(),
          selectedValue: this.type,
          onConfirm: (value: EventType) => {
            this.type = value;
            if (!this.title.trim()) {
              this.title = this.getDefaultTitle(value);
            }
            this.dialogController?.close();
          }
        }),
        isModal: true,
        autoCancel: true
      });
      this.dialogController.open();
    }
  }

  build() {
    Column() {
      NavBar({
        title: '添加记录',
        showBack: true,
        showRight: true,
        rightTitle: '保存',
        onBackClick: () => {
          this.goBack();
        },
        onRightClick: () => {
          this.saveEvent();
        }
      })

      Scroll() {
        Column({ space: 16 }) {
          this.buildTypeSelector()
          this.buildFormItem('标题', this.title, (value) => { this.title = value; }, '请输入标题')

          if (this.type === EventType.WEIGHT) {
            this.buildFormItem('体重 (kg) *', this.weightStr, (value) => { this.weightStr = value; }, '请输入体重', true)
          }

          this.buildDateSelector()
          this.buildTimeSelector()
          this.buildFormItem('备注', this.description, (value) => { this.description = value; }, '请输入备注信息', false, true)
        }
        .width('100%')
        .padding(16)
        .backgroundColor('#FFFFFF')
      }
      .layoutWeight(1)
      .width('100%')
    }
    .width('100%')
    .height('100%')
    .backgroundColor('#F5F5F5')
  }

  @Builder
  buildFormItem(label: string, value: string, onChange: (value: string) => void, placeholder: string, isNumber: boolean = false, isTextArea: boolean = false) {
    Column() {
      Text(label)
        .fontSize(14)
        .fontColor('#666666')
        .margin({ bottom: 8 })

      if (isTextArea) {
        TextArea({ text: value, placeholder: placeholder })
          .width('100%')
          .height(120)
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
          .type(isNumber ? InputType.Number : InputType.Normal)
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
        Text(getEventTypeName(this.type))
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
        this.showTypePickerDialog();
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
        Text(formatDate(this.eventDate))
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
        DatePickerDialog({
          start: new Date(1990, 0, 1),
          end: new Date(),
          selected: new Date(this.eventDate),
          lunar: false,
          onAccept: (value: DatePickerResult) => {
            const selectedDate = new Date(value.year, value.month, value.day);
            this.eventDate = selectedDate.getTime();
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
        Text(formatTime(this.eventTime))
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
        TimePickerDialog({
          selected: new Date(this.eventTime),
          onAccept: (value: TimePickerResult) => {
            const selectedTime = new Date();
            selectedTime.setHours(value.hour, value.minute, 0, 0);
            this.eventTime = selectedTime.getTime();
          }
        })
      })
    }
    .width('100%')
  }
}

@Component
struct TypeListDialog<T> {
  title: string = '';
  options: { label: string; value: T }[] = [];
  selectedValue: T;
  onConfirm?: (value: T) => void;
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
            const dialog = this.getDialogController();
            if (dialog) {
              dialog.close();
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

      List() {
        ForEach(this.options, (option: { label: string; value: T }, index: number) => {
          ListItem() {
            Text(option.label)
              .fontSize(18)
              .fontColor(this.selectedIndex === index ? '#007AFF' : '#333333')
              .fontWeight(this.selectedIndex === index ? FontWeight.Bold : FontWeight.Normal)
              .padding(16)
              .width('100%')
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

  getDialogController(): CustomDialogController | null {
    return null;
  }
}
