import { Studio } from './Studio';
import { Golf } from './games/Golf';

export function makeStudio(id:string):Studio {
  switch(id){
    case 'chickGolf': return new Golf();
    default: throw new Error('Unregistered 3D game');
  }
}
