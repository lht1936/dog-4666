export interface Reminder {
  id: string;
  petId: string;
  type: ReminderType;
  title: string;
  description: string;
  reminderTime: number;
  repeatInterval: number;
  isEnabled: boolean;
  createTime: number;
}

export enum ReminderType {
  FEED = 0,
  CLEAN = 1,
  VACCINE = 2,
  DEWORM = 3,
  CUSTOM = 4
}

export function getReminderTypeName(type: ReminderType): string {
  switch (type) {
    case ReminderType.FEED:
      return '喂食提醒';
    case ReminderType.CLEAN:
      return '清洁提醒';
    case ReminderType.VACCINE:
      return '疫苗提醒';
    case ReminderType.DEWORM:
      return '驱虫提醒';
    case ReminderType.CUSTOM:
      return '自定义提醒';
    default:
      return '其他提醒';
  }
}

export function getReminderTypeIcon(type: ReminderType): string {
  switch (type) {
    case ReminderType.FEED:
      return '🍖';
    case ReminderType.CLEAN:
      return '🧼';
    case ReminderType.VACCINE:
      return '💉';
    case ReminderType.DEWORM:
      return '💊';
    case ReminderType.CUSTOM:
      return '⏰';
    default:
      return '🔔';
  }
}
