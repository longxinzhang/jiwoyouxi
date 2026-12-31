import { Play, PlayState } from './Play';
import { AchievementEvent } from '../../shell/AchievementModule';

// Only completed wins can earn a challenge. Per-game counters come from the same
// rule state used for the result screen, not from reconstructed high scores.
export function earnedChallenge(id: string, s: PlayState): boolean {
  if (s.end !== 1) return false;
  const clean = s.undos === 0;
  switch (id) {
    case 'miniSudoku': return clean && s.steps === s.deck.filter((v: number) => !v).length;
    case 'threadArt': return clean && s.steps === s.cells.filter((v: number) => v === 1).length;
    case 'tentGrove': return clean && s.steps === s.deck.length;
    case 'floralCode': return s.steps <= 5;
    case 'canalSpin': return s.steps <= 45;
    case 'twentyFour': return s.path[1] !== s.path[5] || s.path[5] !== s.path[9];
    case 'inkTrail': return clean;
    case 'barnPush': return s.steps <= 30;
    case 'iceGlide': return s.steps <= 12;
    case 'juiceSort': return s.steps <= 20;
    case 'ringTower': return s.steps === Math.pow(2, s.cells.length)-1;
    case 'tileTrail': return s.steps <= 18;
    case 'fenceDuel': return s.deck.filter((v: number) => v === 1).length >= 6;
    case 'flipPond': return s.cells.filter((v: number) => v === 1).length >= 19;
    case 'pegHill': return s.steps >= 8;
    case 'twigTake': return s.steps <= 6;
    case 'seedSow': return s.cells[4] - s.cells[9] >= 4;
    case 'queenRoost': return clean && s.steps === 5;
    case 'bambooLift': return s.score >= 1260;
    case 'meadowRun':
    case 'sproutSnake': return s.level >= 2;
    case 'fruitRain':
    case 'echoBeat': return s.tool >= 2;
    case 'archeryBay': return s.tool <= 7;
    case 'paddlePals': return s.tool <= 3;
    case 'burrow': return s.tool <= 16;
    case 'quickCount': return s.tool <= 1 && s.elapsed <= 60;
    case 'inkMatch': return s.elapsed <= 25;
    case 'sonar': return s.steps <= 4;
    case 'paintFlood': return s.steps < s.tool;
    default: return false;
  }
}

export function resultEvent(game: Play): AchievementEvent {
  const id = game.id;
  const s = game.s;
  const sid = id + '-' + s.pendingAt + '-' + s.seed;
  return { gameId: id, type: 'sessionEnd', sessionId: sid, eventId: sid + ':finish', occurredAt: s.pendingAt,
    isOfficial: true, facts: [{ key: 'won', value: s.end === 1 ? 1 : 0 }, { key: 'score', value: s.score },
      { key: 'mastered', value: s.end === 1 && (game.mastered() || earnedChallenge(id,s)) ? 1 : 0 }] };
}
