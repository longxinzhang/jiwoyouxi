import { AchievementState, AchievementViewItem } from '../../../shell/AchievementModule';
import { achievementViewItemForState } from '../../../shell/AchievementEngine';
import { AchievementBadge } from '../../../components/AchievementBadge';
import { P } from '../../oddYard/ui/Palette';

@Component
export struct PocketMedals {
  @Prop collection: AchievementState;
  @Prop dark: boolean;
  @Prop gameId: string;

  private badges(): AchievementViewItem[] {
    const cards: AchievementViewItem[] = [];
    for (const suffix of ['first', 'trio', 'master']) {
      const card = achievementViewItemForState(this.collection, this.gameId + '.' + suffix);
      if (card) cards.push(card);
    }
    return cards;
  }

  build() {
    Column({ space: 9 }) {
      Text('本游戏成就').fontColor(P.pine(this.dark)).fontSize(17).fontWeight(FontWeight.Bold)
      ForEach(this.badges(), (card: AchievementViewItem) => {
        Row({ space: 10 }) {
          AchievementBadge({ item: card, isDarkMode: this.dark, badgeSize: 42, accentColor: P.amber(this.dark) })
          Column({ space: 5 }) {
            Row() {
              Text(card.definition.title).fontColor(P.ink(this.dark)).fontWeight(FontWeight.Bold)
                .fontSize(14).minFontSize(11).maxFontSize(14).maxLines(2).layoutWeight(1)
              Text(card.status === 'unlocked' ? '已获得' : card.target > 1 ? card.current + ' / ' + card.target : '待完成')
                .fontColor(card.status === 'unlocked' ? P.pine(this.dark) : P.soft(this.dark)).fontSize(12)
            }.width('100%')
            Text(card.definition.summary).fontSize(13).lineHeight(19).fontColor(P.soft(this.dark)).width('100%')
            if (card.target > 1) {
              Progress({ value: card.current, total: card.target, type: ProgressType.Linear })
                .height(5).width('100%').color(P.pine(this.dark)).backgroundColor(P.line(this.dark))
            }
          }.layoutWeight(1)
        }.width('100%').padding(10).backgroundColor(P.tile(this.dark)).borderRadius(16)
      }, (item: AchievementViewItem) => item.definition.id + '-' + item.status + '-' + item.current)
    }.width('100%')
  }
}
