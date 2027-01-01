// ArkUI renders the same logical 360 vp scene at any pixel density. Each rule
// owns its state and inputs. No clocks, UI handles or callbacks enter a save.
export class PlayState {
  undos: number = 0;
  pendingAt: number = 0;
  seed: number = 1;
  random: number = 1;
  level: number = 1;
  cells: number[] = [];
  deck: number[] = [];
  path: number[] = [];
  values: number[] = [];
  selected: number = -1;
  tool: number = 0;
  phase: number = 0;
  steps: number = 0;
  score: number = 0;
  end: number = 0;
  elapsed: number = 0;
  note: string = '';
}

export interface Piece {
  x: number; y: number; w: number; h: number;
  action: number; image: string; label: string;
  tone: number; font: number; angle: number;
}

export interface PlayView {
  pieces: Piece[];
  keys: string[];
  active: number;
  status: string;
  note: string;
  level: number;
  score: number;
  steps: number;
  end: number;
  undo: boolean;
}

export interface PlaySave {
  format: number;
  game: string;
  data: string;
  check: number;
  history?: string[];
}

// A small corruption check for interrupted local preference writes.
function saveCheck(data: string): number {
  let sum = 0;
  for (let i = 0; i < data.length; i++) {
    sum = (sum * 31 + data.charCodeAt(i)) >>> 0;
  }
  return sum;
}

function validList(list: number[]): boolean {
  return Array.isArray(list) && list.length <= 512 && list.every((n: number) => Number.isFinite(n));
}

export function around(i: number, cols: number, rows: number = cols): number[] {
  const out: number[] = [];
  if (i >= cols) out.push(i - cols);
  if (i % cols + 1 < cols) out.push(i + 1);
  if (i + cols < rows*cols) out.push(i + cols);
  if (i % cols !== 0) out.push(i - 1);
  return out;
}

export function series(size: number, start: number = 0): number[] {
  const a: number[] = [];
  for (let i = 0; i < size; i++) a.push(i + start);
  return a;
}

export function clamp(v: number, low: number, high: number): number {
  return Math.max(low, Math.min(high, v));
}

export abstract class Play {
  s: PlayState = new PlayState();
  abstract id: string;
  abstract help: string;
  abstract setup(): void;
  abstract tap(i: number): void;
  abstract draw(): void;
  private previous: string[] = [];
  private pieces: Piece[] = [];
  effect: string = '';
  scene: string = '';
  realTime: boolean = false;
  gesture: boolean = false;
  allowUndo: boolean = true;
  period: number = 40;

  reset(level: number = 1, seed: number = 1 + Math.floor(Math.random()*2000000000)): void {
    this.previous = [];
    this.s = new PlayState();
    this.s.seed = seed;
    this.s.random = seed;
    this.s.level = level;
    this.setup();
    this.effect = '';
  }

  rand(count: number): number {
    this.s.random = (this.s.random * 1664525 + 1013904223) >>> 0;
    return Math.floor(this.s.random / 4294967296 * count);
  }

  shuffled(a: number[]): number[] {
    const copy = a.slice();
    for (let k = copy.length-1; k > 0; k--) {
      const j = this.rand(k+1);
      const v = copy[k];
      copy[k] = copy[j];
      copy[j] = v;
    }
    return copy;
  }

  // Save only before a committed turn, so tapping selectors does not consume Undo.
  move(): void {
    if (!this.realTime && this.allowUndo) {
      this.previous.push(JSON.stringify(this.s));
      if (this.previous.length > 72) this.previous.shift();
    }
    this.s.steps++;
    this.s.note = '';
    this.effect = 'move';
  }

  undo(): boolean {
    if (!this.previous.length || this.s.end !== 0) return false;
    const undos = this.s.undos + 1;
    this.s = JSON.parse(this.previous.pop() as string) as PlayState;
    this.s.undos = undos;
    this.effect = 'tap';
    return true;
  }

  warn(message: string): void {
    this.s.note = message;
    this.effect = 'miss';
  }

  finish(won: boolean, message: string, points: number = -1): void {
    if (this.s.end) return;
    this.s.end = won ? 1 : 2;
    this.s.note = message;
    this.s.score = points < 0 ? (won ? Math.max(10,1000 - this.s.steps*5) : 0) : Math.max(0,Math.floor(points));
    this.effect = won ? 'win' : 'miss';
  }

  press(i: number): void {
    if (this.s.end || !Number.isInteger(i) || i < -this.buttons().length || i >= 600) return;
    this.effect = 'tap';
    this.s.note = '';
    this.tap(i);
  }

  buttons(): string[] { return []; }
  activeKey(): number { return -1; }
  status(): string { return '已走 ' + this.s.steps + ' 步'; }
  playing(): boolean { return this.realTime && this.s.phase > 0 && this.s.end === 0; }
  tick(_seconds: number): void {}
  // Continuous motion uses every tick. Turn-based games run no timer. Sparse
  // changes (beats, countdowns and discrete steps) update ArkUI only on change.
  motionKey(): number { return -1; }
  mastered(): boolean { return false; }
  drag(_x: number, _y: number, _first: boolean): void {}

  // Positive actions address board objects, -1..-6 are the contextual action row.
  // Tone 0 is transparent, 1 paper, 2 focus, 3 matched, 4 muted, 5 warning, 6+ swatches.
  part(action: number, x: number, y: number, w: number, h: number, label: string = '',
    image: string = '', tone: number = 0, font: number = 20, angle: number = 0): void {
    this.pieces.push({ action: action, x: x, y: y, w: w, h: h, label: label,
      image: image, tone: tone, font: font, angle: angle });
  }

  tile(i: number, n: number, label: string = '', image: string = '', tone: number = 1, angle: number = 0): void {
    const pitch = 336 / n;
    this.part(i, 14 + (i%n)*pitch, 14 + Math.floor(i/n)*pitch, pitch-4, pitch-4,
      label, image, tone, Math.min(33, pitch*.43), angle);
  }

  hit(x: number, y: number): number {
    for (let i = this.pieces.length-1; i >= 0; i--) {
      const p = this.pieces[i];
      if (p.action >= 0 && x >= p.x && y >= p.y && x < p.x+p.w && y < p.y+p.h) return p.action;
    }
    return -1;
  }

  view(): PlayView {
    this.pieces = [];
    this.draw();
    return { pieces: this.pieces, keys: this.buttons(), active: this.activeKey(), status: this.status(),
      note: this.s.note, level: this.s.level, score: this.s.score, steps: this.s.steps,
      end: this.s.end, undo: this.previous.length > 0 };
  }

  serialize(): string {
    const data = JSON.stringify(this.s);
    // Bound the restore payload separately from the live history. Never resurrect
    // an already-settled attempt by undoing a result dialog after a restart.
    const history = this.s.end ? [] as string[] : this.previous.slice(-24);
    const save: PlaySave = { format: 1, game: this.id, data: data, history: history,
      check: saveCheck(this.id + data + history.join('')) };
    return JSON.stringify(save);
  }

  restore(raw: string): boolean {
    try {
      const save = JSON.parse(raw) as PlaySave;
      const history = save.history === undefined ? [] as string[] : save.history;
      if (!Array.isArray(history) || history.length > 24 || !history.every((item: string) => typeof item === 'string')) return false;
      if (save.format !== 1 || save.game !== this.id || typeof save.data !== 'string' ||
        save.check !== saveCheck(save.game + save.data + history.join(''))) return false;
      const s = JSON.parse(save.data) as PlayState;
      if (!validList(s.cells) || !validList(s.deck) || !validList(s.path) || !validList(s.values) ||
        !Number.isInteger(s.level) || s.level < 1 || ![0,1,2].includes(s.end) ||
        !Number.isInteger(s.seed) || !Number.isInteger(s.random) || !Number.isInteger(s.steps) || s.steps < 0 ||
        !Number.isFinite(s.score) || !Number.isFinite(s.elapsed) || typeof s.note !== 'string') return false;
      if (s.undos === undefined) s.undos = 0;
      if (s.pendingAt === undefined) s.pendingAt = 0;
      if (!Number.isInteger(s.undos) || s.undos < 0 || !Number.isInteger(s.pendingAt) || s.pendingAt < 0 ||
        (s.pendingAt > 0 && !s.end)) return false;
      for (const entry of history) {
        const previous = JSON.parse(entry) as PlayState;
        if (previous.seed !== s.seed || previous.level !== s.level || previous.end !== 0 ||
          !validList(previous.cells) || !validList(previous.deck) || !validList(previous.path) ||
          !validList(previous.values)) return false;
      }
      this.previous = history;
      this.s = s;
      return true;
    } catch (_) {
      return false;
    }
  }
}
