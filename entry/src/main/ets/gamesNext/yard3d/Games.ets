import { Studio } from './Studio';
import { Golf } from './games/Golf';
import { Kart } from './games/Kart';
import { Bubble } from './games/Bubble';
import { Lens } from './games/Lens';
import { Bistro } from './games/Bistro';

export function makeStudio(id:string):Studio {
  switch(id){
    case 'chickGolf': return new Golf();
    case 'cushionKart': return new Kart();
    case 'bubblePath': return new Bubble();
    case 'lensGarden': return new Lens();
    case 'nightBistro': return new Bistro();
    default: throw new Error('Unregistered 3D game');
  }
}
