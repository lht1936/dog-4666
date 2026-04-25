export interface Pet {
  id: string;
  name: string;
  type: PetType;
  breed: string;
  gender: Gender;
  birthDate: number;
  avatar: string;
  weight: number;
  createTime: number;
}

export enum PetType {
  DOG = 0,
  CAT = 1,
  BIRD = 2,
  FISH = 3,
  HAMSTER = 4,
  RABBIT = 5,
  OTHER = 6
}

export enum Gender {
  MALE = 0,
  FEMALE = 1
}

export function getPetTypeName(type: PetType): string {
  switch (type) {
    case PetType.DOG:
      return '狗';
    case PetType.CAT:
      return '猫';
    case PetType.BIRD:
      return '鸟';
    case PetType.FISH:
      return '鱼';
    case PetType.HAMSTER:
      return '仓鼠';
    case PetType.RABBIT:
      return '兔子';
    case PetType.OTHER:
      return '其他';
    default:
      return '其他';
  }
}

export function getGenderName(gender: Gender): string {
  return gender === Gender.MALE ? '公' : '母';
}
