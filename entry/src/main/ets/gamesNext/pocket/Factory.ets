import { Play } from './Play';
import { MiniSudoku } from './rules/MiniSudoku';
import { ThreadArt } from './rules/ThreadArt';
import { TentGrove } from './rules/TentGrove';
import { FloralCode } from './rules/FloralCode';
import { CanalSpin } from './rules/CanalSpin';
import { TwentyFour } from './rules/TwentyFour';
import { InkTrail } from './rules/InkTrail';
import { BarnPush } from './rules/BarnPush';
import { IceGlide } from './rules/IceGlide';
import { JuiceSort } from './rules/JuiceSort';
import { RingTower } from './rules/RingTower';
import { TileTrail } from './rules/TileTrail';
import { FenceDuel } from './rules/FenceDuel';
import { FlipPond } from './rules/FlipPond';
import { PegHill } from './rules/PegHill';
import { TwigTake } from './rules/TwigTake';
import { SeedSow } from './rules/SeedSow';
import { QueenRoost } from './rules/QueenRoost';
import { BambooLift } from './rules/BambooLift';
import { MeadowRun } from './rules/MeadowRun';
import { FruitRain } from './rules/FruitRain';
import { SproutSnake } from './rules/SproutSnake';
import { ArcheryBay } from './rules/ArcheryBay';
import { PaddlePals } from './rules/PaddlePals';
import { Burrow } from './rules/Burrow';
import { EchoBeat } from './rules/EchoBeat';

export function createPlay(id: string): Play {
  switch (id) {
    case 'miniSudoku': return new MiniSudoku();
    case 'threadArt': return new ThreadArt();
    case 'tentGrove': return new TentGrove();
    case 'floralCode': return new FloralCode();
    case 'canalSpin': return new CanalSpin();
    case 'twentyFour': return new TwentyFour();
    case 'inkTrail': return new InkTrail();
    case 'barnPush': return new BarnPush();
    case 'iceGlide': return new IceGlide();
    case 'juiceSort': return new JuiceSort();
    case 'ringTower': return new RingTower();
    case 'tileTrail': return new TileTrail();
    case 'fenceDuel': return new FenceDuel();
    case 'flipPond': return new FlipPond();
    case 'pegHill': return new PegHill();
    case 'twigTake': return new TwigTake();
    case 'seedSow': return new SeedSow();
    case 'queenRoost': return new QueenRoost();
    case 'bambooLift': return new BambooLift();
    case 'meadowRun': return new MeadowRun();
    case 'fruitRain': return new FruitRain();
    case 'sproutSnake': return new SproutSnake();
    case 'archeryBay': return new ArcheryBay();
    case 'paddlePals': return new PaddlePals();
    case 'burrow': return new Burrow();
    case 'echoBeat': return new EchoBeat();
    default: throw new Error('Unknown game ' + id);
  }
}
