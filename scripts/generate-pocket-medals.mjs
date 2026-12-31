// The original game's emblem is kept at the centre, the silhouette distinguishes each goal.
import { readFileSync, writeFileSync, readdirSync } from 'node:fs';
const root = new URL('../entry/src/main/resources/rawfile/', import.meta.url);
const badges = new URL('app/achievements/', root);
const icons = new URL('gamesNext/pocket/logos/', root);
const star = (x,y,s) => '<path transform="translate('+x+' '+y+') scale('+s+')" d="M0-9L3-3L10-2L5 3L6 10L0 6L-6 10L-5 3L-10-2L-3-3Z" fill="#FFD052" stroke="#80532C" stroke-width="2"/>';
const studios = new URL('gamesNext/yard3d/icons/', root);
const isGame = name => !name.startsWith('music') && !name.startsWith('silent');
for (const name of readdirSync(icons).concat(readdirSync(studios).filter(isGame)).filter(n=>n.endsWith('.svg'))) {
  const file='ach_'+name.replace('.svg','').toLowerCase();
  const start=readFileSync(new URL(file+'.svg',badges),'utf8');
  const body=start.slice(start.indexOf('<g transform="translate(16 8)'),start.lastIndexOf('</g>'));
  if(!body.startsWith('<g transform=')) throw Error(name);
  const trio='<path fill="#71AB91" d="M18 13H82V61Q78 87 50 97Q22 87 18 61Z"/>'+
    '<circle cx="50" cy="42" r="37" fill="#95D4B9"/><circle cx="50" cy="42" r="31" fill="#FFF6D7"/>'+
    body+'<path d="M9 65Q50 74 91 65L89 84Q50 93 11 84Z" fill="#336C57"/>'+star(30,76,.72)+star(50,78,.82)+star(70,76,.72);
  const master='<path fill="#DE8152" d="M4 23H96Q95 62 50 61Q5 62 4 23ZM45 53H55L61 86H39Z"/>'+
    '<rect x="24" y="81" width="52" height="13" rx="5" fill="#D18B3D"/>'+
    '<circle cx="50" cy="41" r="35" fill="#FFD36B"/><circle cx="50" cy="41" r="29" fill="#FFF7D7"/>'+
    body+star(50,79,1.1);
  for (const [tier,svg] of [['trio',trio],['master',master]]) {
    writeFileSync(new URL(file+'_'+tier+'.svg',badges),
      '<svg xmlns="http://www.w3.org/2000/svg" width="100" height="100" viewBox="0 0 100 100"><g stroke="#593B26" stroke-width="3" stroke-linejoin="round" stroke-linecap="round">'+svg+'</g></svg>\n');
  }
}
