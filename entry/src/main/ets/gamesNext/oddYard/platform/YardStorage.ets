import { common } from '@kit.AbilityKit';
import { preferences } from '@kit.ArkData';

/** Versioned, isolated storage; writes are serialized to preserve the latest action. */
export class YardStorage {
  private queue: Promise<boolean> = Promise.resolve(true);

  async load(context: common.Context): Promise<string> {
    try {
      const store = await preferences.getPreferences(context, { name: 'odd_yard_v1' });
      const raw = await store.get('round', '');
      if (typeof raw === 'string') { return raw; }
    } catch (_) {
      throw new Error('Could not open Odd Yard storage.');
    }
    throw new Error('Odd Yard save has an unexpected type.');
  }

  save(context: common.Context, raw: string): Promise<boolean> {
    this.queue = this.queue.then(async (): Promise<boolean> => {
      try {
        const store = await preferences.getPreferences(context, { name: 'odd_yard_v1' });
        await store.put('round', raw);
        await store.flush();
        return true;
      } catch (error) {
        console.warn(`Odd Yard save: ${error}`);
        return false;
      }
    });
    return this.queue;
  }
}
