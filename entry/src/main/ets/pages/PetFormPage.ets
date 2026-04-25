import { router } from '@kit.ArkUI';
import { common } from '@kit.AbilityKit';
import { picker } from '@kit.CoreFileKit';
import { Pet, PetType, Gender, getPetTypeName } from '../model/Pet';
import { StorageUtils, generateId } from '../utils/StorageUtils';
import { NavBar } from '../components/NavBar';
import { formatDate } from '../utils/DateUtils';

@Entry
@Component
struct PetFormPage {
  @State name: string = '';
  @State type: PetType = PetType.DOG;
  @State breed: string = '';
  @State gender: Gender = Gender.MALE;
  @State birthDate: number = Date.now() - 365 * 24 * 60 * 60 * 1000;
  @State weight: string = '';
  @State avatar: string = '';
  @State petId: string = '';
  @State isEdit: boolean = false;
  @State showTypePicker: boolean = false;
  @State showDatePicker: boolean = false;
  @State showGenderPicker: boolean = false;
  private context: common.UIAbilityContext | null = null;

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

  async loadParams(): Promise<void> {
    const params = router.getParams();
    if (params && params['petId']) {
      this.petId = params['petId'] as string;
      this.isEdit = true;
      const pets = await StorageUtils.getInstance().getPets();
      const pet = pets.find(p => p.id === this.petId);
      if (pet) {
        this.name = pet.name;
        this.type = pet.type;
        this.breed = pet.breed;
        this.gender = pet.gender;
        this.birthDate = pet.birthDate;
        this.weight = pet.weight > 0 ? pet.weight.toString() : '';
        this.avatar = pet.avatar;
      }
    }
  }

  goBack(): void {
    router.back();
  }

  async savePet(): Promise<void> {
    if (!this.name.trim()) {
      return;
    }

    const pet: Pet = {
      id: this.isEdit ? this.petId : generateId(),
      name: this.name.trim(),
      type: this.type,
      breed: this.breed.trim(),
      gender: this.gender,
      birthDate: this.birthDate,
      avatar: this.avatar,
      weight: this.weight ? parseFloat(this.weight) : 0,
      createTime: Date.now()
    };

    if (this.isEdit) {
      await StorageUtils.getInstance().updatePet(pet);
    } else {
      await StorageUtils.getInstance().addPet(pet);
    }

    this.goBack();
  }

  async pickImage(): Promise<void> {
    if (!this.context) {
      return;
    }

    try {
      const photoPicker = new picker.PhotoViewPicker(this.context);
      const result = await photoPicker.select({
        MIMEType: picker.PhotoViewMIMETypes.IMAGE_TYPE,
        maxSelectNumber: 1
      });

      if (result && result.photoUris && result.photoUris.length > 0) {
        this.avatar = result.photoUris[0];
      }
    } catch (err) {
      console.error('选择图片失败:', JSON.stringify(err));
    }
  }

  getTypeOptions(): { label: string, value: PetType }[] {
    return [
      { label: '狗', value: PetType.DOG },
      { label: '猫', value: PetType.CAT },
      { label: '鸟', value: PetType.BIRD },
      { label: '鱼', value: PetType.FISH },
      { label: '仓鼠', value: PetType.HAMSTER },
      { label: '兔子', value: PetType.RABBIT },
      { label: '其他', value: PetType.OTHER }
    ];
  }

  build() {
    Column() {
      NavBar({
        title: this.isEdit ? '编辑宠物' : '添加宠物',
        showBack: true,
        showRight: true,
        rightTitle: '保存',
        onBackClick: () => {
          this.goBack();
        },
        onRightClick: () => {
          this.savePet();
        }
      })

      Scroll() {
        Column() {
          Column() {
            Text('头像')
              .fontSize(14)
              .fontColor('#666666')
              .margin({ bottom: 12 })

            if (this.avatar) {
              Image(this.avatar)
                .width(100)
                .height(100)
                .borderRadius(50)
                .objectFit(ImageFit.Cover)
                .onClick(() => {
                  this.pickImage();
                })
            } else {
              Text('📷')
                .fontSize(40)
                .width(100)
                .height(100)
                .borderRadius(50)
                .backgroundColor('#F5F5F5')
                .textAlign(TextAlign.Center)
                .onClick(() => {
                  this.pickImage();
                })
            }

            Text('点击更换头像')
              .fontSize(12)
              .fontColor('#999999')
              .margin({ top: 8 })
          }
          .width('100%')
          .padding(20)
          .backgroundColor('#FFFFFF')
          .margin({ bottom: 12 })

          Column({ space: 16 }) {
            this.buildFormItem('名字 *', this.name, (value) => { this.name = value; }, '请输入宠物名字')
            this.buildTypePicker()
            this.buildFormItem('品种', this.breed, (value) => { this.breed = value; }, '请输入品种（如：金毛、布偶等）')
            this.buildGenderPicker()
            this.buildDatePicker()
            this.buildFormItem('体重 (kg)', this.weight, (value) => { this.weight = value; }, '请输入体重', true)
          }
          .width('100%')
          .padding(16)
          .backgroundColor('#FFFFFF')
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
  buildFormItem(label: string, value: string, onChange: (value: string) => void, placeholder: string, isNumber: boolean = false) {
    Column() {
      Text(label)
        .fontSize(14)
        .fontColor('#666666')
        .margin({ bottom: 8 })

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
    .width('100%')
  }

  @Builder
  buildTypePicker() {
    Column() {
      Text('类型')
        .fontSize(14)
        .fontColor('#666666')
        .margin({ bottom: 8 })

      Row() {
        Text(getPetTypeName(this.type))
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
  }

  @Builder
  buildGenderPicker() {
    Column() {
      Text('性别')
        .fontSize(14)
        .fontColor('#666666')
        .margin({ bottom: 8 })

      Row() {
        Text(this.gender === Gender.MALE ? '公' : '母')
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
        this.showGenderPicker = true;
      })
    }
    .width('100%')
  }

  @Builder
  buildDatePicker() {
    Column() {
      Text('生日')
        .fontSize(14)
        .fontColor('#666666')
        .margin({ bottom: 8 })

      Row() {
        Text(formatDate(this.birthDate))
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
  }
}
