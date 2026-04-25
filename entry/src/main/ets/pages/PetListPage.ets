import { router } from '@kit.ArkUI';
import { common } from '@kit.AbilityKit';
import { Pet } from '../model/Pet';
import { Reminder } from '../model/Reminder';
import { StorageUtils } from '../utils/StorageUtils';
import { NavBar } from '../components/NavBar';
import { PetCard } from '../components/PetCard';
import { ReminderCard } from '../components/ReminderCard';

@Entry
@Component
struct PetListPage {
  @State pets: Pet[] = [];
  @State reminders: Reminder[] = [];
  private context: common.UIAbilityContext | null = null;

  aboutToAppear(): void {
    this.context = getContext(this) as common.UIAbilityContext;
    this.initStorage();
  }

  onPageShow(): void {
    this.loadData();
  }

  async initStorage(): Promise<void> {
    if (this.context) {
      await StorageUtils.getInstance().init(this.context);
      this.loadData();
    }
  }

  async loadData(): Promise<void> {
    this.pets = await StorageUtils.getInstance().getPets();
    this.reminders = await StorageUtils.getInstance().getActiveReminders();
  }

  goToAddPet(): void {
    router.pushUrl({
      url: 'pages/PetFormPage'
    });
  }

  goToPetDetail(pet: Pet): void {
    router.pushUrl({
      url: 'pages/PetDetailPage',
      params: {
        petId: pet.id
      }
    });
  }

  async toggleReminder(reminder: Reminder, isEnabled: boolean): Promise<void> {
    reminder.isEnabled = isEnabled;
    await StorageUtils.getInstance().updateReminder(reminder);
    this.reminders = await StorageUtils.getInstance().getActiveReminders();
  }

  build() {
    Column() {
      NavBar({
        title: '我的宠物',
        showRight: true,
        rightTitle: '添加',
        onRightClick: () => {
          this.goToAddPet();
        }
      })

      Scroll() {
        Column() {
          if (this.reminders.length > 0) {
            Column() {
              Row() {
                Text('今日提醒')
                  .fontSize(16)
                  .fontWeight(FontWeight.Bold)
                  .fontColor('#333333')
                Blank()
              }
              .width('100%')
              .margin({ bottom: 12 })

              Column({ space: 12 }) {
                ForEach(this.reminders, (reminder: Reminder) => {
                  ReminderCard({
                    reminder: reminder,
                    onToggle: (isEnabled: boolean) => {
                      this.toggleReminder(reminder, isEnabled);
                    }
                  })
                }, (reminder: Reminder) => reminder.id)
              }
            }
            .width('100%')
            .padding(16)
          }

          Column() {
            Row() {
              Text('宠物列表')
                .fontSize(16)
                .fontWeight(FontWeight.Bold)
                .fontColor('#333333')
              Blank()
            }
            .width('100%')
            .margin({ bottom: 12 })

            if (this.pets.length === 0) {
              Column() {
                Text('🐾')
                  .fontSize(48)
                  .margin({ bottom: 16 })

                Text('还没有宠物')
                  .fontSize(16)
                  .fontColor('#666666')
                  .margin({ bottom: 8 })

                Text('点击右上角添加按钮开始记录')
                  .fontSize(14)
                  .fontColor('#999999')
              }
              .width('100%')
              .padding({ top: 60, bottom: 60 })
            } else {
              Column({ space: 12 }) {
                ForEach(this.pets, (pet: Pet) => {
                  PetCard({
                    pet: pet,
                    onClick: () => {
                      this.goToPetDetail(pet);
                    }
                  })
                }, (pet: Pet) => pet.id)
              }
            }
          }
          .width('100%')
          .padding(16)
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
