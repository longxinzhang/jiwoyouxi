import { AchievementFilter } from '../shell/AchievementModule';

/** UI-only session, owned above the hub/game switch. Never written to game storage. */
@Observed
export class HubSession {
  gameFilter: string = '全部';
  query: string = '';
  searching: boolean = false;
  activeTab: number = 0;
  achievementFilter: AchievementFilter = 'all';
  selectedAchievementId: string = '';
  detailOpen: boolean = false;
  scrollOffsets: number[] = [0, 0, 0, 0];
}
