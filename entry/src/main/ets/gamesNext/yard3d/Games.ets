import { Studio } from './Studio';
import { Golf } from './games/Golf';
import { Kart } from './games/Kart';

export function makeStudio(id:string):Studio {
  switch(id){
    case 'chickGolf': return new Golf();
    case 'cushionKart': return new Kart();
    default: throw new Error('Unregistered 3D game');
  }
}
