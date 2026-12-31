import { Play } from './Play';
import { MiniSudoku } from './rules/MiniSudoku';
import { ThreadArt } from './rules/ThreadArt';

export function createPlay(id: string): Play {
  switch (id) {
    case 'miniSudoku': return new MiniSudoku();
    case 'threadArt': return new ThreadArt();
    default: throw new Error('Unknown game ' + id);
  }
}
