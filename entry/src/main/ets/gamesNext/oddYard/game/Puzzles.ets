import { CASES } from './Cases';

export interface Puzzle {
  cells: string[][];
  answer: number[];
  labels: string[];
}

// Only the seed and the player's actions are saved. The scene can be reproduced after a resize or cold start.
class Shuffle {
  private value: number;

  constructor(seed: number) {
    this.value = seed;
  }

  next(n: number): number {
    this.value = (this.value * 1664525 + 1013904223) >>> 0;
    return Math.floor(this.value / 4294967296 * n);
  }

  indices(n: number): number[] {
    const slots: number[] = [];
    for (let i = 0; i < n; i++) {
      const j = this.next(i + 1);
      if (i !== j) {
        slots[i] = slots[j];
      }
      slots[j] = i;
    }
    return slots;
  }
}

function layer(n: number, normal: string, indices: number[] = [], other: string = ''): string[] {
  const art: string[] = [];
  for (let i = 0; i < n; i++) {
    art.push(indices.includes(i) ? other : normal);
  }
  return art;
}

function puzzle(answer: number[], cells: string[][], labels: string[] = []): Puzzle {
  return { cells: cells, answer: answer, labels: labels };
}

function transform(i: number, mode: number): number {
  let x = i % 4;
  let y = Math.floor(i / 4);
  if (mode >= 4) {
    x = 3 - x;
  }
  for (let r = 0; r < mode % 4; r++) {
    const prev = x;
    x = 3 - y;
    y = prev;
  }
  return y * 4 + x;
}

function route(mail: boolean, rng: Shuffle): Puzzle {
  const walk = mail ? [0, 1, 5, 6, 10, 9, 13] : [0, 1, 5, 6, 7, 11, 15, 14, 13];
  const path: number[] = [];
  const orientation = rng.next(8);
  walk.forEach((i: number) => path.push(transform(i, orientation)));
  const board = layer(16, mail ? 'door' : 'wave');
  for (let k = 0; k < path.length - 1; k++) {
    const delta = path[k+1] - path[k];
    const direction = delta === 1 ? 'east' : delta === -1 ? 'west' : delta === 4 ? 'south' : 'north';
    board[path[k]] = mail ? (k === 0 ? 'start_' : 'print_') + direction : (k === 0 ? 'chick' : 'leaf');
  }
  const target = path[path.length - 1];
  if (!mail) {
    board[target] = 'nest';
  }
  return puzzle(mail ? [target] : path, [board]);
}

export function litAt(index: number, presses: number[]): boolean {
  let on = true;
  for (let k = 0; k < presses.length; k++) {
    const d = Math.abs(index % 3 - presses[k] % 3) + Math.abs(Math.floor(index / 3) - Math.floor(presses[k] / 3));
    if (d <= 1) {
      on = !on;
    }
  }
  return on;
}

export function makePuzzle(stage: number, seed: number): Puzzle {
  const file = CASES[stage];
  const n = file.size * file.size;
  const rng = new Shuffle(seed);
  const p = rng.indices(n);
  const one = p.slice(0, 1);
  const two = p.slice(0, 2);
  switch (file.id) {
    case 'guest':
      return puzzle(one, [layer(n, 'chick', one, 'duck')]);
    case 'wind':
      return puzzle(one, [layer(n, 'flag_down'), layer(n, 'flag_right', one, 'flag_left'),
        layer(n, 'flag_left', one, 'flag_right')], ['无风', '向右吹', '向左吹']);
    case 'spots':
      return puzzle(two, [layer(n, 'cap_three', two, 'cap_two')]);
    case 'shell':
      return puzzle(one, [layer(n, 'egg'), layer(n, 'egg_quiet', one, 'egg_echo')]);
    case 'bush':
      return puzzle(two, [layer(n, 'bush'), layer(n, 'bush', two, 'peek')]);
    case 'sprout':
      return puzzle(one, [layer(n, 'bud', p.slice(0, 6), 'flower'),
        layer(n, 'bud', one.concat(p.slice(6, 12)), 'flower')], ['晴天', '雨天']);
    case 'port': {
      const row = rng.next(3) + 1;
      const col = rng.next(3) + 1;
      const port = layer(n, 'boat', [0, 1, 2, 3, 4, 8, 12], 'reeds');
      port[row * 4] = 'east';
      port[col] = 'south';
      return puzzle([row * 4 + col], [port]);
    }
    case 'chorus':
      return puzzle(one, [layer(n, 'frog'), layer(n, 'frog', p.slice(1, 4), 'sing'),
        layer(n, 'frog', p.slice(4, 7), 'sing'), layer(n, 'frog', p.slice(7), 'sing')],
        ['准备', '第一拍', '第二拍', '第三拍']);
    case 'koi': {
      const left = rng.next(n / 2) * 2;
      const fish = layer(n, 'fish_right');
      for (let i = 0; i < n; i += 2) {
        fish[i] = i === left ? 'fish_left' : 'fish_right';
        fish[i+1] = i === left ? 'fish_right' : 'fish_left';
      }
      return puzzle([left, left + 1], [fish]);
    }
    case 'crossing':
    case 'mail':
      return route(file.id === 'mail', rng);
    case 'spark':
      return puzzle(p.slice(0, 3), [layer(n, 'bulb'), layer(n, 'firefly')]);
    case 'tide':
      return puzzle(two, [layer(n, 'wave', p.slice(0, 7), 'shell'),
        layer(n, 'pebble', two.concat(p.slice(7, 12)), 'shell')], ['涨潮', '退潮']);
    case 'bakery':
      return puzzle(two, [layer(n, 'parcel'), layer(n, 'cake_star', two, 'cake_moon')]);
    case 'lantern':
      return puzzle(p.slice(0, 3), [layer(n, 'off'), layer(n, 'on')]);
    case 'march': {
      const stars: string[] = [];
      for (let i = 0; i < n; i++) {
        stars.push((i % 2 === 0) !== two.includes(i) ? 'star' : 'glint');
      }
      return puzzle(two, [stars]);
    }
    case 'reverse':
      return puzzle(p.slice(0, 4), [layer(n, 'door'), layer(n, 'window')]);
    default:
      // Pairwise overlap is intentional. Only the first house is present at all three times.
      return puzzle(one, [layer(n, 'door', p.slice(0, 8), 'window'),
        layer(n, 'door', p.slice(0, 4).concat(p.slice(8, 12)), 'window'),
        layer(n, 'door', one.concat(p.slice(4, 7), p.slice(8, 10), p.slice(12, 14)), 'window')],
        ['清晨', '午后', '夜晚']);
  }
}
