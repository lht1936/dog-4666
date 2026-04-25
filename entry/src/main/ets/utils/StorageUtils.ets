import { preferences } from '@kit.ArkData';
import { common } from '@kit.AbilityKit';
import { Pet } from '../model/Pet';
import { Event } from '../model/Event';
import { Photo } from '../model/Photo';
import { Reminder } from '../model/Reminder';

const PETS_KEY = 'pets';
const EVENTS_KEY = 'events';
const PHOTOS_KEY = 'photos';
const REMINDERS_KEY = 'reminders';
const STORE_NAME = 'petArchiveStore';

export class StorageUtils {
  private static instance: StorageUtils | null = null;
  private preferences: preferences.Preferences | null = null;
  private context: common.UIAbilityContext | null = null;

  static getInstance(): StorageUtils {
    if (!StorageUtils.instance) {
      StorageUtils.instance = new StorageUtils();
    }
    return StorageUtils.instance;
  }

  async init(context: common.UIAbilityContext): Promise<void> {
    if (this.preferences) {
      return;
    }
    this.context = context;
    this.preferences = await preferences.getPreferences(context, STORE_NAME);
  }

  private async getValue(key: string): Promise<string> {
    if (!this.preferences) {
      return '';
    }
    const value = await this.preferences.get(key, '');
    return value as string;
  }

  private async setValue(key: string, value: string): Promise<void> {
    if (!this.preferences) {
      return;
    }
    await this.preferences.put(key, value);
    await this.preferences.flush();
  }

  async getPets(): Promise<Pet[]> {
    const value = await this.getValue(PETS_KEY);
    if (!value) {
      return [];
    }
    return JSON.parse(value) as Pet[];
  }

  async savePets(pets: Pet[]): Promise<void> {
    await this.setValue(PETS_KEY, JSON.stringify(pets));
  }

  async addPet(pet: Pet): Promise<void> {
    const pets = await this.getPets();
    pets.push(pet);
    await this.savePets(pets);
  }

  async updatePet(pet: Pet): Promise<void> {
    const pets = await this.getPets();
    const index = pets.findIndex(p => p.id === pet.id);
    if (index !== -1) {
      pets[index] = pet;
      await this.savePets(pets);
    }
  }

  async deletePet(petId: string): Promise<void> {
    const pets = await this.getPets();
    const filteredPets = pets.filter(p => p.id !== petId);
    await this.savePets(filteredPets);
    await this.deleteEventsByPetId(petId);
    await this.deletePhotosByPetId(petId);
    await this.deleteRemindersByPetId(petId);
  }

  async getEvents(): Promise<Event[]> {
    const value = await this.getValue(EVENTS_KEY);
    if (!value) {
      return [];
    }
    return JSON.parse(value) as Event[];
  }

  async getEventsByPetId(petId: string): Promise<Event[]> {
    const events = await this.getEvents();
    return events.filter(e => e.petId === petId).sort((a, b) => b.eventTime - a.eventTime);
  }

  async saveEvents(events: Event[]): Promise<void> {
    await this.setValue(EVENTS_KEY, JSON.stringify(events));
  }

  async addEvent(event: Event): Promise<void> {
    const events = await this.getEvents();
    events.push(event);
    await this.saveEvents(events);
  }

  async updateEvent(event: Event): Promise<void> {
    const events = await this.getEvents();
    const index = events.findIndex(e => e.id === event.id);
    if (index !== -1) {
      events[index] = event;
      await this.saveEvents(events);
    }
  }

  async deleteEvent(eventId: string): Promise<void> {
    const events = await this.getEvents();
    const filteredEvents = events.filter(e => e.id !== eventId);
    await this.saveEvents(filteredEvents);
  }

  private async deleteEventsByPetId(petId: string): Promise<void> {
    const events = await this.getEvents();
    const filteredEvents = events.filter(e => e.petId !== petId);
    await this.saveEvents(filteredEvents);
  }

  async getPhotos(): Promise<Photo[]> {
    const value = await this.getValue(PHOTOS_KEY);
    if (!value) {
      return [];
    }
    return JSON.parse(value) as Photo[];
  }

  async getPhotosByPetId(petId: string): Promise<Photo[]> {
    const photos = await this.getPhotos();
    return photos.filter(p => p.petId === petId).sort((a, b) => b.createTime - a.createTime);
  }

  async savePhotos(photos: Photo[]): Promise<void> {
    await this.setValue(PHOTOS_KEY, JSON.stringify(photos));
  }

  async addPhoto(photo: Photo): Promise<void> {
    const photos = await this.getPhotos();
    photos.push(photo);
    await this.savePhotos(photos);
  }

  async deletePhoto(photoId: string): Promise<void> {
    const photos = await this.getPhotos();
    const filteredPhotos = photos.filter(p => p.id !== photoId);
    await this.savePhotos(filteredPhotos);
  }

  private async deletePhotosByPetId(petId: string): Promise<void> {
    const photos = await this.getPhotos();
    const filteredPhotos = photos.filter(p => p.petId !== petId);
    await this.savePhotos(filteredPhotos);
  }

  async getReminders(): Promise<Reminder[]> {
    const value = await this.getValue(REMINDERS_KEY);
    if (!value) {
      return [];
    }
    return JSON.parse(value) as Reminder[];
  }

  async getRemindersByPetId(petId: string): Promise<Reminder[]> {
    const reminders = await this.getReminders();
    return reminders.filter(r => r.petId === petId).sort((a, b) => a.reminderTime - b.reminderTime);
  }

  async getActiveReminders(): Promise<Reminder[]> {
    const reminders = await this.getReminders();
    const now = Date.now();
    return reminders.filter(r => r.isEnabled && r.reminderTime > now).sort((a, b) => a.reminderTime - b.reminderTime);
  }

  async saveReminders(reminders: Reminder[]): Promise<void> {
    await this.setValue(REMINDERS_KEY, JSON.stringify(reminders));
  }

  async addReminder(reminder: Reminder): Promise<void> {
    const reminders = await this.getReminders();
    reminders.push(reminder);
    await this.saveReminders(reminders);
  }

  async updateReminder(reminder: Reminder): Promise<void> {
    const reminders = await this.getReminders();
    const index = reminders.findIndex(r => r.id === reminder.id);
    if (index !== -1) {
      reminders[index] = reminder;
      await this.saveReminders(reminders);
    }
  }

  async deleteReminder(reminderId: string): Promise<void> {
    const reminders = await this.getReminders();
    const filteredReminders = reminders.filter(r => r.id !== reminderId);
    await this.saveReminders(filteredReminders);
  }

  private async deleteRemindersByPetId(petId: string): Promise<void> {
    const reminders = await this.getReminders();
    const filteredReminders = reminders.filter(r => r.petId !== petId);
    await this.saveReminders(filteredReminders);
  }
}

export function generateId(): string {
  return Date.now().toString() + Math.random().toString(36).substring(2, 10);
}
