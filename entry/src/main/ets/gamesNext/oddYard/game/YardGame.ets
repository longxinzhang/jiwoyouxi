import { CASES, isMemory, isMulti, isProbe } from './Cases';
import { makePuzzle, litAt, Puzzle } from './Puzzles';

interface Journal {
  version: number;
  stage: number;
  seed: number;
  stamps: number[];
  phase: number;
  observed: number;
  seen: number[];
  selected: number[];
  hints: number;
  mistakes: number;
  won: boolean;
}

export interface YardView {
  stage: number;
  phase: number;
  images: string[];
  picked: number[];
  badges: number[];
  status: string;
  note: string;
  tool: string;
  focus: number;
  mistake: number;
  hints: number;
  stamps: number[];
  won: boolean;
  preview: boolean;
  progress: number;
  misses: number;
}

function nextSeed(): number {
  return 1 + Math.floor(Math.random() * 2147483646);
}

function fresh(): Journal {
  return {
    version: 1, stage: 0, seed: nextSeed(), stamps: CASES.map((): number => 0),
    phase: 0, observed: 0, seen: [], selected: [], hints: 0, mistakes: 0, won: false
  };
}

function integer(v: number, max: number): boolean {
  return Number.isInteger(v) && v >= 0 && v <= max;
}

function distinct(list: number[], max: number): boolean {
  return Array.isArray(list) && list.length <= max &&
    list.every((n: number, k: number) => integer(n, max-1) && list.indexOf(n) === k);
}

function valid(s: Journal): boolean {
  if (!s || s.version !== 1 || !integer(s.stage, CASES.length - 1) || !integer(s.seed, 2147483647) || s.seed === 0 ||
    typeof s.won !== 'boolean' || !integer(s.hints, 2) || !integer(s.mistakes, 9999) ||
    !Array.isArray(s.stamps) || s.stamps.length !== CASES.length || !s.stamps.every((v: number) => integer(v, 2))) {
    return false;
  }
  const first = s.stamps.indexOf(0);
  if ((first >= 0 && (s.stage > first || s.stamps.slice(first).some((v: number) => v !== 0))) ||
    (s.won && s.stamps[s.stage] === 0)) {
    return false;
  }
  const p = makePuzzle(s.stage, s.seed);
  const id = CASES[s.stage].id;
  const size = p.cells[0].length;
  if (!integer(s.observed, Math.max(0, p.labels.length - 1)) || !integer(s.phase, s.observed) ||
    !distinct(s.seen, size) || !distinct(s.selected, size) ||
    (!isProbe(id) && s.seen.length > 0)) {
    return false;
  }
  if (id === 'lantern') {
    return s.won === (s.selected.length === p.answer.length && p.answer.every((i: number) => s.selected.includes(i)));
  }
  if (id === 'reverse') {
    p.answer.reverse();
  }
  return s.selected.length <= p.answer.length && s.won === (s.selected.length === p.answer.length) &&
    s.selected.every((i: number, k: number) => (isMulti(id) ? p.answer.includes(i) : p.answer[k] === i) &&
      (!isProbe(id) || s.seen.includes(i)));
}

export class YardGame {
  private state: Journal = fresh();
  private puzzle: Puzzle = makePuzzle(0, this.state.seed);
  private highlight: number = -1;
  private error: number = -1;
  private message: string = '';
  private watching: number = -1;
  private recalled: boolean = false;

  serialize(): string {
    return JSON.stringify(this.state);
  }

  restore(raw: string): boolean {
    try {
      const s = JSON.parse(raw) as Journal;
      if (s.observed === undefined) { s.observed = s.phase; }
      if (!valid(s)) {
        return false;
      }
      this.state = s;
      this.prepare();
      return true;
    } catch (_) {
      return false;
    }
  }

  private prepare(): void {
    this.puzzle = makePuzzle(this.state.stage, this.state.seed);
    this.error = -1;
    this.highlight = -1;
    this.message = '';
    this.watching = -1;
    this.recalled = this.state.selected.length > 0;
  }

  open(stage: number, replay: boolean = false): boolean {
    const s = this.state;
    if (!integer(stage, CASES.length - 1) || (stage > 0 && s.stamps[stage-1] === 0)) {
      return false;
    }
    const revisit = stage !== s.stage || replay || s.won;
    if (revisit) {
      const updated = fresh();
      updated.stamps = s.stamps;
      updated.stage = stage;
      this.state = updated;
      this.prepare();
    }
    return true;
  }

  // Rewinding a puzzle must not erase used hints or award a clean stamp.
  retry(): void {
    if (this.state.won) {
      this.open(this.state.stage, true);
      return;
    }
    this.state.phase = 0;
    this.state.observed = 0;
    this.state.seen = [];
    this.state.selected = [];
    this.prepare();
    this.message = '已还原本关，再试一次吧。';
  }

  private remaining(): number[] {
    const answer = this.puzzle.answer.slice();
    const id = CASES[this.state.stage].id;
    if (id === 'reverse') {
      answer.reverse();
    }
    const left = answer.filter((i: number) => !this.state.selected.includes(i));
    if (id === 'lantern') {
      return left.concat(this.state.selected.filter((i: number) => !answer.includes(i)));
    }
    return left;
  }

  hint(): void {
    const s = this.state;
    if (s.won || this.watching >= 0) {
      return;
    }
    this.error = -1;
    s.hints = Math.min(2, s.hints + 1);
    const id = CASES[s.stage].id;
    this.message = CASES[s.stage].clue;
    if (s.hints === 2 && this.ready()) {
      this.highlight = this.remaining()[0];
      this.message = isProbe(id) && !s.seen.includes(this.highlight) ? '先点开圆圈里的线索。' : '试试圆圈里的位置。';
    }
  }

  private ready(): boolean {
    const s = this.state;
    const id = CASES[s.stage].id;
    if (id === 'chorus' || id === 'home' || id === 'sprout' || id === 'tide') {
      return s.observed === this.puzzle.cells.length - 1;
    }
    if (id === 'wind') {
      return s.phase > 0;
    }
    return !isMemory(id) || this.recalled;
  }

  tool(): void {
    const s = this.state;
    const id = CASES[s.stage].id;
    if (s.won || this.watching >= 0 || !CASES[s.stage].tool) {
      return;
    }
    this.highlight = -1;
    this.error = -1;
    this.message = '';
    if (isMemory(id)) {
      this.recalled = false;
      this.watching = 0;
      s.selected = [];
      this.message = id === 'bush' ? '记住它们藏在哪儿。' : '先记住亮起的位置。';
    } else if (id === 'wind' || id === 'chorus') {
      s.phase = s.phase % (this.puzzle.cells.length - 1) + 1;
    } else {
      s.phase = (s.phase + 1) % this.puzzle.cells.length;
    }
    s.observed = Math.max(s.observed, s.phase);
  }

  // The view schedules one call per flash. A backgrounded screen has no outstanding timers.
  tick(): void {
    if (this.watching < 0) {
      return;
    }
    if (CASES[this.state.stage].id === 'bush' || ++this.watching >= this.puzzle.answer.length) {
      this.watching = -1;
      this.recalled = true;
      this.message = CASES[this.state.stage].id === 'reverse' ? '从最后一扇开始。' : '轮到你了。';
    }
  }

  cancelPreview(): void {
    if (this.watching >= 0) {
      this.watching = -1;
      this.recalled = false;
      this.message = '刚刚中断了，再看一遍吧。';
    }
  }

  clearError(): void {
    this.error = -1;
  }

  tap(i: number): string {
    const s = this.state;
    const id = CASES[s.stage].id;
    if (s.won || this.watching >= 0 || !integer(i, this.puzzle.cells[0].length - 1)) {
      return '';
    }
    this.error = -1;
    this.message = '';
    if (!this.ready()) {
      this.message = id === 'chorus' ? '听完第三拍再选。' : id === 'home' ? '看完三个时段再选。' : '先按下「' + CASES[s.stage].tool + '」。';
      return 'tap';
    }
    if (isProbe(id) && !s.seen.includes(i)) {
      s.seen.push(i);
      if (id === 'shell') {
        const echo = this.puzzle.answer.includes(i);
        this.message = echo ? '咚咚！再点它确认。' : '咚。里面很安静。';
        return echo ? 'tool' : 'tap';
      }
      this.message = '再点一次，确认你的选择。';
      return 'tap';
    }
    const prior = s.selected.indexOf(i);
    if (id === 'lantern') {
      if (prior < 0) {
        s.selected.push(i);
      } else {
        s.selected.splice(prior, 1);
      }
    } else if (id === 'crossing' && prior >= 0 && prior === s.selected.length - 1) {
      s.selected.pop();
      this.highlight = -1;
      return 'tap';
    } else if (prior >= 0) {
      return '';
    } else if (isMulti(id) ? this.puzzle.answer.includes(i) : this.remaining()[0] === i) {
      s.selected.push(i);
    } else {
      this.error = i;
      s.mistakes = Math.min(9999, s.mistakes + 1);
      this.message = id === 'crossing' ? '沿着相邻的荷叶走。' :
        id === 'spark' || id === 'reverse' ? '顺序不对，刚才的进度还在。' : '再看看，线索还在这里。';
      return 'miss';
    }
    this.highlight = -1;
    if (this.remaining().length === 0) {
      s.won = true;
      s.stamps[s.stage] = Math.max(s.stamps[s.stage], s.hints === 0 ? 2 : 1);
      this.message = CASES[s.stage].reveal;
      return 'stamp';
    }
    return 'find';
  }

  view(): YardView {
    const s = this.state;
    const p = this.puzzle;
    const file = CASES[s.stage];
    const active = this.watching >= 0;
    const lamps = file.id === 'lantern';
    const images = p.cells[s.phase].slice();
    const badges: number[] = [];
    const picked = lamps ? [] as number[] : s.selected.slice();
    for (let i = 0; i < images.length; i++) {
      let badge = 0;
      if (lamps) {
        if (litAt(i, p.answer.concat(s.selected))) {
          images[i] = p.cells[1][i];
        }
      } else if (isProbe(file.id) && s.seen.includes(i)) {
        images[i] = p.cells[1][i];
      } else if (isMemory(file.id)) {
        if (active && (file.id === 'bush' || p.answer[this.watching] === i)) {
          images[i] = p.cells[1][i];
          if (file.id !== 'bush') {
            badge = this.watching + 1;
          }
        } else if (s.selected.includes(i)) {
          images[i] = p.cells[1][i];
        }
      }
      badges.push(badge);
    }
    let status = p.labels.length > 0 ? p.labels[s.phase] : '';
    if (!lamps && p.answer.length > 1) {
      status = (status ? status + '  ·  ' : '') + s.selected.length + ' / ' + p.answer.length;
    }
    if (lamps) {
      status = images.filter((a: string) => a === 'on').length + ' / 9';
    }
    return {
      stage: s.stage, phase: s.phase, images: images, picked: picked, badges: badges, status: status,
      note: this.message, tool: active ? '仔细看' : file.tool, focus: this.highlight, mistake: this.error,
      hints: s.hints, stamps: s.stamps.slice(), won: s.won, preview: active,
      progress: s.stamps.filter((v: number) => v !== 0).length, misses: s.mistakes
    };
  }
}
