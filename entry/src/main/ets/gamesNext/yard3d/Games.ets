import { Studio } from './Studio';
import { Golf } from './games/Golf';
import { Kart } from './games/Kart';
import { Bubble } from './games/Bubble';

export function makeStudio(id:string):Studio {
  switch(id){
    case 'chickGolf': return new Golf();
    case 'cushionKart': return new Kart();
    case 'bubblePath': return new Bubble();
    default: throw new Error('Unregistered 3D game');
  }
}
