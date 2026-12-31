import { Play } from './Play';
import { MiniSudoku } from './rules/MiniSudoku';
import { ThreadArt } from './rules/ThreadArt';
import { TentGrove } from './rules/TentGrove';
import { FloralCode } from './rules/FloralCode';

export function createPlay(id: string): Play {
  switch (id) {
    case 'miniSudoku': return new MiniSudoku();
    case 'threadArt': return new ThreadArt();
    case 'tentGrove': return new TentGrove();
    case 'floralCode': return new FloralCode();
    default: throw new Error('Unknown game ' + id);
  }
}
