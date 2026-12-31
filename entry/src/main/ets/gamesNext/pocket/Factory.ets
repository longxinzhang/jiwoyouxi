import { Play } from './Play';
import { MiniSudoku } from './rules/MiniSudoku';

export function createPlay(id: string): Play {
  switch (id) {
    case 'miniSudoku': return new MiniSudoku();
    default: throw new Error('Unknown game ' + id);
  }
}
