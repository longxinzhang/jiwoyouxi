// Hand-drawn vector pieces. No fonts, scripts, filters or linked images in the output.
import { mkdirSync, writeFileSync } from 'node:fs';
import { fileURLToPath } from 'node:url';
const root = fileURLToPath(new URL('../',import.meta.url));
const folder = root+'entry/src/main/resources/rawfile/gamesNext/oddYard/art/';
mkdirSync(folder,{recursive:true});
const ink='#543824', chalk='#FFF9E8', honey='#FFCB49', orange='#ED8637', leaf='#4E945F', mint='#BDE384';
const svg=(s,w=100,h=w)=>`<svg xmlns="http://www.w3.org/2000/svg" width="${w}" height="${h}" viewBox="0 0 ${w} ${h}"><g stroke-linejoin="round" stroke-linecap="round">${s}</g></svg>\n`;
const save=(name,s,w,h)=>writeFileSync(folder+name+'.svg',svg(s,w,h));
const path=(d,c='none',s=ink,k=3.2)=>`<path fill="${c}" stroke="${s}" stroke-width="${k}" d="${d}"/>`;
const fill=(d,c)=>path(d,c,'none',0);
const dot=(x,y,r,c,s='none',k=0)=>`<circle cx="${x}" cy="${y}" r="${r}" fill="${c}" stroke="${s}" stroke-width="${k}"/>`;
const oval=(x,y,a,b,c,s='none',k=0)=>`<ellipse cx="${x}" cy="${y}" rx="${a}" ry="${b}" fill="${c}" stroke="${s}" stroke-width="${k}"/>`;
const box=(x,y,w,h,r,c,s='none',k=0)=>`<rect x="${x}" y="${y}" width="${w}" height="${h}" rx="${r}" fill="${c}" stroke="${s}" stroke-width="${k}"/>`;
const group=(s,t)=>`<g transform="${t}">${s}</g>`;
const move=(s,x,y,k=1)=>group(s,`translate(${x} ${y}) scale(${k})`);
const mirror=s=>group(s,'translate(100 0) scale(-1 1)');
const spin=(s,angle,x=50,y=50)=>group(s,`rotate(${angle} ${x} ${y})`);
const repeat=(n,draw)=>Array.from({length:n},(_,i)=>draw(i)).join('');
const shadow=oval(50,87,33,6,'#203D30').replace('<ellipse','<ellipse opacity=".20"');
const eye=(x,y)=>oval(x,y,3.6,4.8,'#402D26')+dot(x-1,y-1.6,1.25,chalk);
const blush=(x,y)=>oval(x,y,5.6,3.2,'#FF9977');
const smile=path('M44 61 Q50 67 56 61','none',ink,2.8);
const chick=(duck=false)=>{
  const foot=path('M34 79 Q24 81 27 86 Q33 91 43 85 L43 78Z',orange,ink,2.7);
  const wing=path('M21 48 Q6 52 10 66 Q12 73 25 66','#FFA532',ink,3.3);
  return foot+mirror(foot)+wing+mirror(wing)+
    path('M43 21 C30 12 37 6 48 16 Q51 2 58 9 Q61 12 56 20 C78 22 84 42 85 59 Q87 83 52 84 C19 86 12 72 16 51 Q19 27 43 21Z',honey,ink,3.6)+
    fill('M18 59 Q27 80 53 77 Q77 77 83 58 Q85 82 51 82 Q18 83 18 59','#F3A433')+
    oval(50,68,19,11,'#FFE899')+path('M27 40 Q30 31 38 30','none','#FFF2AE',4)+
    eye(36,47)+eye(64,47)+blush(27,55)+blush(73,55)+
    (duck?path('M35 55 Q39 53 44 51 Q50 47 56 51 Q61 53 65 55 C69 65 32 65 35 55Z','#FA8B2E',ink,2.7)+
      path('M39 57 Q50 60 61 57','none','#A34420',1.8):
      path('M42 55 Q50 47 58 55 L51 61 Q49 62 42 55Z','#FF8C30',ink,2.5));
};
save('chick',shadow+chick());
save('duck',shadow+chick(true));
const glass=path('M68 66 L85 83 Q92 93 97 84 Q97 81 76 60Z','#D47C37',ink,3.5)+
 dot(61,49,20,'#B9ECE4',ink,4)+dot(61,49,15, 'none','#FFFAE4',2.6)+eye(60,49)+dot(67,42,3,chalk);
const cap=path('M23 31 Q28 8 50 9 Q70 9 75 30 L54 33 Q37 42 23 31Z','#609975')+
 path('M23 28 Q52 22 76 29 Q84 32 78 35 Q55 31 31 37 Q21 39 23 28Z','#85BB88')+
 path('M41 23 L45 12 M55 22 L54 12','none','#CEDE98',2)+dot(50,9,4,'#FEBC4B',ink,2.5);
const mascot=chick()+cap+glass;
save('detective',mascot);
const pennant=path('M30 24 Q43 15 57 23 Q72 30 86 22 L77 38 L86 50 Q70 59 53 51 Q40 45 30 51Z','#F16643')+
 path('M41 31 L54 37 L42 42Z',chalk,chalk,1)+path('M31 22 V82','none',ink,8)+path('M31 22 V81','none','#B4804C',3)+dot(31,17,6,honey,ink,3);
save('flag_right',shadow+pennant); save('flag_left',shadow+mirror(pennant));
save('flag_down',shadow+path('M46 18 V83','none',ink,7)+path('M46 22 Q64 38 62 74 L52 64 L46 72Z','#F16643')+dot(46,16,6,honey,ink,3));
const mushroom=path('M38 49 Q19 88 49 87 Q82 88 62 49Z','#FFF0C9')+path('M36 65 H64 L62 54 H38Z','#EDC798','none')+
 eye(43,70)+eye(57,70)+path('M47 76 Q50 79 53 76','none',ink,2)+
 path('M8 50 Q16 12 50 12 Q84 12 92 50 C97 69 4 69 8 50Z','#E75F40',ink,3.6)+
 path('M11 50 Q46 65 89 49 Q92 59 51 60 Q14 60 11 50','#C84832','none')+
 dot(31,43,7.5,chalk)+dot(69,43,7.5,chalk);
save('cap_three',shadow+mushroom+dot(50,27,7.5,chalk));
save('cap_two',shadow+mushroom);
const egg=path('M50 13 C69 13 84 50 80 65 C75 95 24 94 20 65 C16 47 34 13 50 13Z',chalk)+
 fill('M23 61 Q30 79 54 77 Q73 75 78 50 Q81 80 52 84 Q25 85 23 61','#EAC799')+
 oval(37,43,5,7,'#EEC994')+dot(55,56,4,'#E3B87F')+dot(50,34,3.5,'#E5BD84');
save('egg',shadow+egg);
const sound=path('M73 22 Q82 25 83 36','none','#674625',4);
save('egg_quiet',shadow+egg+sound);
save('egg_echo',shadow+egg+sound+move(sound,8,-9)+path('M29 53 L40 61 L49 49 L59 62 L74 49','none',ink,3.2));
const bush=path('M18 84 C-4 80 7 53 21 55 Q24 35 44 45 Q60 32 74 52 C94 47 105 79 80 84Z','#69AC5B','#365037',3.4)+
 fill('M12 70 Q25 81 36 71 Q47 82 59 73 Q68 80 89 67 Q91 83 67 82 L24 82 Q12 80 12 70','#388057')+
 path('M18 64 Q23 57 29 60 M45 55 Q51 48 57 54 M66 69 Q71 60 80 63','none','#BDD967',4);
save('bush',shadow+bush); save('peek',shadow+move(chick(),13,0,.73)+bush);
const stem=path('M50 76 V40 M47 73 Q20 74 19 56 Q40 52 47 73 M53 78 Q81 77 83 60 Q59 59 53 78','#6EAE56','#386147',3.2);
save('flower',shadow+stem+repeat(8,i=>spin(oval(50,21,9,14,'#FFBA3B',ink,2.3),45*i,50,40))+
  dot(50,40,16,'#874929',ink,3)+dot(44,38,2,chalk)+dot(55,38,2,chalk)+path('M47 45 Q50 49 53 45','none',chalk,2));
save('bud',shadow+stem+path('M28 30 Q50 2 72 30 Q72 54 50 54 Q28 53 28 30Z','#F9B939')+
 path('M26 31 Q50 35 50 50 Q53 34 74 31 Q73 54 50 56 Q26 51 26 31','#7DB957','#3B5B38',3));
const wave=path('M14 54 Q25 62 37 54 Q50 62 62 54 Q75 62 86 54 M33 67 Q45 73 55 67 Q62 72 73 69','none','#D9FFFF',4);
save('wave',wave);
save('boat',shadow+path('M15 60 L50 19 L82 60Z',chalk)+path('M6 47 L52 61 L94 47 L73 76 L27 76Z','#FFE1A0')+
 path('M27 76 L52 61 L94 47 L73 76Z','#F19858')+path('M18 82 Q31 88 45 82 Q56 87 77 82','none','#ECFFF9',4));
save('reeds',shadow+path('M49 82 Q14 75 14 32 Q41 46 49 82 M49 82 Q35 44 58 16 L54 82 Q63 42 85 40 Q80 72 49 82Z','#97BD55','#365037',3));
const arrow=path('M17 39 H54 V20 L87 50 L54 80 V61 H17Z','#FFAE49',ink,4);
const dirs=['east','south','west','north'];
const paw=oval(50,60,18,14,ink)+dot(29,44,7,ink)+dot(43,32,7,ink)+dot(60,32,7,ink)+dot(72,44,7,ink);
dirs.forEach((d,i)=>{
 save(d,shadow+spin(arrow,i*90));
 save('print_'+d,dot(50,51,37,'#FFEDB7',ink,3)+spin(paw,i*90+90)+move(spin(arrow,i*90),59,59,.41));
 save('start_'+d,move(chick(),4,-2,.84)+move(spin(arrow,i*90),46,45,.55));
});
const frog=path('M18 42 C9 11 40 10 43 27 H57 C68 3 95 23 82 42 C99 61 77 83 50 82 C20 84 2 60 18 42Z','#84C765','#385433',3.5)+
  oval(50,65,26,13,'#D9E896')+dot(30,34,10,chalk)+dot(70,34,10,chalk)+eye(30,34)+eye(70,34)+blush(25,51)+blush(75,51);
save('frog',shadow+frog+smile);
save('sing',shadow+frog+oval(50,60,14,13,'#703425',ink,2.4)+oval(50,66,9,5,'#F79B85')+
 path('M45 18 L43 11 M53 18 L57 11','none',chalk,4));
const fish=path('M35 48 Q25 28 8 31 Q6 43 14 50 Q6 60 9 72 Q26 70 35 55','#EF7346')+
 path('M26 51 Q42 10 78 32 Q103 52 77 69 Q46 89 26 51',chalk)+fill('M32 47 Q46 21 59 28 Q37 52 53 71 Q37 64 32 47','#F2783A')+
 path('M55 54 Q35 52 48 65 Q60 66 55 54','#ED8540',ink,2)+eye(74,45)+blush(74,56);
save('fish_right',fish);save('fish_left',mirror(fish));
const pad=path('M49 50 L84 27 C62 6 10 21 9 53 C8 97 94 95 91 51 L86 41Z','#8CBE5E','#355842',3.5)+
 path('M48 52 L22 47 M48 52 L37 68 M48 52 L68 63 M48 52 L45 32','none','#609F5B',3)+dot(25,38,4,'#E4FA9B');
save('leaf',shadow+pad);
save('nest',shadow+oval(50,64,39,20,'#DA924D',ink,3.4)+oval(50,55,37,14,'#8E562E',ink,2.4)+
  move(egg,12,14,.61)+move(egg,33,14,.61)+path('M13 59 Q51 79 87 59 Q77 94 44 85 Q18 82 13 59Z','#DF9A4B')+
  path('M25 72 L42 78 M55 78 L72 73','none','#FADC78',4));
const bulb=dot(50,50,24,'#4E827A','#304E43',3)+dot(41,39,6,'#9AD4A6')+path('M38 69 L45 79 H55 L62 69Z','#E2CE95');
save('bulb',bulb);
const rays=repeat(8,i=>spin(path('M50 6 V15','none','#FFED91',5),i*45));
save('firefly',rays+dot(50,50,25,honey,ink,3)+dot(43,42,6,chalk));
save('pebble',shadow+oval(45,65,26,18,'#B8BCAF','#5D675D',3)+oval(67,73,17,12,'#E1D8BB','#6A6660',3));
save('shell',shadow+path('M39 77 C-7 51 8 22 22 27 Q29 10 42 19 Q53 6 62 19 Q78 9 81 29 Q106 33 65 77 L68 84 H32Z','#FFB7A0')+
 path('M24 34 L43 67 M42 26 L49 68 M62 26 L53 68 M78 36 L58 66 M35 76 Q50 70 65 76','none','#B9533D',3));
const moon=fill('M62 19 Q38 51 76 64 C45 104 1 29 62 19','#FFF2A9');
const star=path('M50 10 L62 35 L91 39 L70 59 L75 87 L50 74 L25 87 L30 59 L9 39 L38 35Z','#FFD661',ink,3.5);
const glint=path('M50 8 Q58 43 91 50 Q57 57 50 92 Q43 57 9 50 Q42 43 50 8Z','#FFD661',ink,3.5);
save('glint',glint+eye(43,49)+eye(57,49));save('star',star+eye(42,50)+eye(58,50));
const cottage=shadow+box(18,36,64,48,6,'#D58956',ink,3)+box(63,16,10,19,2,'#EBAD5A',ink,3)+
 path('M9 39 Q6 35 11 32 L45 10 Q50 6 55 10 L90 32 Q97 39 88 44 H12Z','#B14C3D')+
 path('M19 31 L48 13 L69 26','none','#FA9160',4);
save('door',cottage+box(31,49,38,35,4,'#704039',ink,3)+path('M50 50 V81 M35 58 L46 70 M65 58 L54 70','none','#AC7758',3));
save('window',cottage+box(27,48,46,32,4,'#FFE783',ink,3)+path('M50 49 V80 M28 61 H72','none','#B96536',3)+dot(39,55,3,chalk));
save('parcel',shadow+box(15,26,70,55,9,'#E6945B',ink,3.5)+box(11,24,78,21,6,'#FFD283',ink,3)+
  box(42,25,16,56,2,'#6C9E82',ink,3)+path('M51 26 C67 -4 96 32 51 26 C7 32 31 -5 51 26Z','#89CB92'));
const pie=shadow+dot(50,52,36,'#C56D33',ink,4)+dot(50,47,35,'#F2A347',ink,3)+
  repeat(12,i=>spin(dot(50,19,3,'#FFD675'),i*30,50,47))+dot(50,47,23,'#A4542B');
save('cake_star',pie+move(star,26,24,.48));save('cake_moon',pie+move(moon,21,17,.61));
const lamp=(on)=>path('M50 1 V23 M50 74 V95','none',ink,5)+box(33,14,34,12,5,'#77452A',ink,3)+
  oval(50,48,33,30,on?'#FF983E':'#627480',ink,3.2)+oval(50,48,21,30,on?'#FFCF68':'#90A1A4',ink,2)+
  box(33,71,34,11,4,'#803427',ink,3)+path('M46 85 V94 M54 85 V94','none','#F68E4F',3)+
  (on?move(glint,26,24,.48):path('M40 49 H60','none',ink,4));
save('on',rays+lamp(true));save('off',lamp(false));
const cloud=fill('M0 38 Q-3 15 25 20 C29 -2 66 -9 82 16 Q108 9 110 31 Q139 29 144 43 H5Z',chalk);
const tree=(green,deep)=>path('M-9 31 Q38 -11 88 12 Q107 30 95 58 Q135 89 108 122 Q83 152 23 138 L-9 126Z',deep,deep,1)+
 fill('M-8 9 L85 3 Q102 44 68 65 Q111 111 62 118 Q38 116 35 102 L-6 113Z',green)+
 path('M14 38 l15 -8 M52 52 l9 -11 M13 76 l13 9 M50 92 l12 -7','none',deep,6);
const flower=(x,y,c)=>move(repeat(5,i=>spin(oval(0,-6,4,6,c),i*72,0,0))+dot(0,0,4,'#ECA43D'),x,y);
function garden(theme,night,weather='') {
  const sky=weather==='dawn'?(night?'#5B5461':'#FEB98F'):
    weather==='day'?(night?'#44737A':'#B6E1E1'):
    weather==='rain'?(night?'#344B5B':'#91BECE'):night?'#294958':theme===0?'#BDE7E8':'#91D3D6';
  const ground=weather==='sand'?(night?'#708379':'#F6DDAB'):theme===0?(night?'#436950':'#CBDD90'):theme===1?(night?'#266375':'#77CAC9'):(night?'#294946':'#426260');
  const hills=night?'#345E55':theme===0?'#9DC069':'#6AA477';
  const accent=night?'#658773':'#E7EBAB';
  let a=box(0,0,600,600,0,sky);
  a+=(night&&weather!=='dawn'&&weather!=='day'&&weather!=='rain')?move(moon,448,4,.94)+repeat(20,i=>dot(10+i*31,12+(i*37)%86,1.8,chalk)):
    move(cloud,70,21,.95)+move(cloud,377,33,.71)+dot(488,59,33,'#FFF0A4')+move(cloud,451,51,.83);
  a+=fill('M0 50 Q160 45 322 113 Q488 28 600 59 V181 H0Z',hills);
  if(theme===0){
    const fence=path('M0 128 V74 L15 62 L30 74 V128Z',night?'#8D8965':'#FFEDBA',night?'#655C49':'#D8B77F',2);
    a+=move(box(-6,91,612,14,1,night?'#91826C':'#F3D6A0')+repeat(14,i=>move(fence,44*i-2,0)),0,3);
  }
  if(theme===2){
    a+=repeat(12,i=>move(cottage,i*52-8,36+(i%3)*9,.55));
    a+=path('M2 13 Q300 84 599 13','none',ink,3);
    a+=repeat(9,i=>move(lamp(true),77+i*54,27+11*Math.sin(i/8*Math.PI),.30));
  }
  if(weather==='rain'){
    a+=move(cloud,83,14,1.3)+move(cloud,307,20,1.5);
  }
  a+=fill('M0 122 Q135 94 301 115 Q494 128 600 100 L600 600 H0Z',ground);
  const edge=tree(night?'#397053':'#77B963',night?'#285348':'#599E58');
  a+=move(edge,-16,-16,.94)+group(edge,'translate(621 -12) scale(-.91 .87)');
  a+=repeat(29,i=>{
    const x=(i*127+37)%590, y=142+((i*97+30)%426);
    return theme===0 ? path(`M${x} ${y} l-4 -7 m4 7 l6 -10`,'none',accent,3):
      path(`M${x} ${y} q11 4 22 0`,'none',night?'#437678':'#A6DBCC',3);
  });
  if(weather==='rain'){
    a+=repeat(57,i=>path('M'+((i*41)%585+10)+' '+((i*83)%490+77)+' l-6 12','none',night?'#93C6B8':'#EEFFFF',2.5));
  }
  if(theme===1){
    a+=move(pad,-56,311,.98)+move(pad,554,213,1.2)+move(pad,-5,535,1.25)+move(pad,515,536,1.16);
  }
  const hedge=move(bush,-47,504,1.46)+move(bush,25,526,1.37)+move(bush,430,536,1.29)+move(bush,496,507,1.5);
  a+=hedge+flower(34,571,'#FFDB69')+flower(92,592,chalk)+flower(547,576,'#FFA27D')+flower(571,551,chalk);
  return a;
}
for(let i=0;i<3;i++){
 save('scene'+i,garden(i,i===2),600);
 save('night'+i,garden(i,true),600);
}
for (const [key,theme] of [['dawn',2],['day',2],['rain',0],['sand',1]]) {
 save('night_'+key,garden(theme,true,key),600);
 save('scene_'+key,garden(theme,false,key),600);
}
const sprig=path('M8 0 Q2 59 71 114 M36 78 Q49 82 83 77','none','#759D6D',4)+
 fill('M16 41 Q61 39 65 6 Q20 9 16 41 M23 61 Q58 70 72 47 Q42 35 23 61 M47 90 Q47 133 17 124 Q15 94 47 90 M57 82 Q83 53 105 75 Q86 95 57 82','#88AE70')+
 flower(72,113,'#FFBA75');
save('sprig',sprig,122,150);
const icons={
  back:'M46 20 L17 50 L46 80 M19 50 H83',
  pause:'M33 24 V76 M67 24 V76',
  sound:'M15 38 H31 L53 19 V81 L31 62 H15Z M66 35 Q81 50 66 65 M77 22 Q102 50 77 78',
  mute:'M12 38 H28 L51 19 V81 L28 62 H12Z M66 35 L90 63 M90 35 L66 63',
  hint:'M36 65 C32 53 20 52 20 36 C20 0 80 0 80 36 C80 52 68 53 64 65Z M40 78 H60 M44 88 H56 M50 64 V48 L41 39 M50 48 L59 39',
  retry:'M18 41 A34 34 0 1 1 20 68 M16 17 V44 H42',
  book:'M50 30 Q33 16 10 21 V78 Q35 73 50 85 Q65 73 90 78 V21 Q68 16 50 30 V83 M21 38 Q30 36 39 42 M61 42 Q71 36 79 38',
  close:'M22 22 L78 78 M78 22 L22 78',
  next:'M25 51 H77 M54 27 L78 51 L54 75',
  check:'M18 48 L40 72 L83 24',
  lock:'M30 42 V32 A20 20 0 1 1 70 32 V42 M20 42 H80 V84 H20Z M50 59 V67',
  action:'M15 83 L65 33 M26 72 L38 84 L74 48 L62 36 M24 18 V41 M13 30 H36 M78 62 V88 M65 75 H90 M81 11 V31 M71 21 H91'
};
for(const [key,d] of Object.entries(icons)){
 for(const [suffix,c] of [['','#305548'],['_light','#FFF6DE']]){
  save('ui_'+key+suffix,path(d,'none',c,key==='pause'?13:7));
 }
}
save('seal',dot(50,50,46,'#FDE7A4','#B27033',4)+dot(50,50,38,'#FFBB49','#FFF3C8',3)+move(star,14,13,.72));
save('tick',dot(50,50,46,'#367657','#FFFBE1',6)+path(icons.check,'none',chalk,10));

// The three action keys share a 32-unit optical box, including the bulb rays and book ribbon.
for (const dark of [false,true]) {
 const line=dark?'#E5F5D8':'#306149', name=dark?'_dark':'';
 const paper=dark?'#50765E':'#F9F5D5', page=dark?'#426555':'#DCECCC';
 const ribbon=dark?'#FFD281':'#EE9C52';
 save('key_book'+name,
   path('M16 8 Q10 4 3 6 V25 Q9 23 16 27Z',paper,line,2.1)+
   path('M16 8 Q21 4 29 6 V25 Q22 23 16 27Z',page,line,2.1)+
   path('M7 12 Q10 11 12 13 M7 17 Q10 16 12 18','none',line,1.6)+
   path('M21 5 L25 5 L25 16 L23 14 L21 16Z',ribbon,dark?'#FFD281':'#935825',1.1),32);
 save('key_retry'+name,
   path('M6 12 C8 4 18 2 24 8 C31 15 26 28 16 28 Q8 28 5 21','none',line,3)+
   path('M4 5 L5 14 L14 12','none',line,3)+
   path('M16 11 L18 15 L22 17 L18 19 L16 23 L14 19 L10 17 L14 15Z',dark?'#FFD387':'#CB8347','none'),32);
 save('key_hint'+name,
   path('M12 22 C12 19 7 18 7 12 C7 1 25 1 25 12 C25 18 20 19 20 22Z','#FFFADE','#64441F',2.3)+
   path('M16 22 V16 L13 13 M16 16 L19 13','none','#AB641A',2)+
   path('M12 25 H20 M14 28.5 H18 M4 5 L2.5 3 M28 5 L29.5 3 M3.5 13 H1.5 M28.5 13 H30.5','none','#64441F',2.2),32);
}
const badges=root+'entry/src/main/resources/rawfile/app/achievements/';
for(const [key,body] of [['start',mascot],['gold',star],['all',cottage]]) {
  writeFileSync(badges+'ach_odd_'+key+'.svg',svg(dot(50,50,46,'#FFE4A5','#9B663B',3)+move(body,11,11,.78)));
}
