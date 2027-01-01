import { preferences } from '@kit.ArkData';
import { common } from '@kit.AbilityKit';

// A queue shared across route changes prevents an outgoing write overwriting a newer round.
export class PlayStore {
  private static queue: Promise<boolean> = Promise.resolve(true);

  static async read(ctx: common.Context, id: string): Promise<string> {
    await PlayStore.queue;
    try {
      const db = await preferences.getPreferences(ctx, { name: 'coop_pocket_v1' });
      const raw = await db.get(id, '');
      if (typeof raw === 'string') return raw;
    } catch (_) {
      throw new Error('Could not load game');
    }
    throw new Error('Unexpected save');
  }

  static put(ctx: common.Context, id: string, raw: string): Promise<boolean> {
    PlayStore.queue = PlayStore.queue.then(async (): Promise<boolean> => {
      try {
        const db = await preferences.getPreferences(ctx, { name: 'coop_pocket_v1' });
        await db.put(id, raw);
        await db.flush();
        return true;
      } catch (_) {
        return false;
      }
    });
    return PlayStore.queue;
  }
}
