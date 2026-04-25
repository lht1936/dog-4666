export interface Event {
  id: string;
  petId: string;
  type: EventType;
  title: string;
  description: string;
  eventTime: number;
  weight?: number;
  createTime: number;
}

export enum EventType {
  FEED = 0,
  CLEAN = 1,
  WEIGHT = 2,
  VACCINE = 3,
  DEWORM = 4
}

export function getEventTypeName(type: EventType): string {
  switch (type) {
    case EventType.FEED:
      return '喂食';
    case EventType.CLEAN:
      return '清洁';
    case EventType.WEIGHT:
      return '体重';
    case EventType.VACCINE:
      return '疫苗';
    case EventType.DEWORM:
      return '驱虫';
    default:
      return '其他';
  }
}

export function getEventTypeIcon(type: EventType): string {
  switch (type) {
    case EventType.FEED:
      return '🍖';
    case EventType.CLEAN:
      return '🧼';
    case EventType.WEIGHT:
      return '⚖️';
    case EventType.VACCINE:
      return '💉';
    case EventType.DEWORM:
      return '💊';
    default:
      return '📝';
  }
}
