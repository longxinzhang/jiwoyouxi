export function exercise(start, assert, plain) {
  for(let k=1;k<=60;k++){
    const g=start(1,430*k);const routes=[[]];
    for(let n=1;n<=g.s.tool;n++)routes[n]=g.s.cells.flatMap((c,i)=>c>n?[]:[[...routes[n-c],i]]).sort((a,b)=>a.length-b.length)[0];
    routes[g.s.tool].forEach(i=>g.press(i));g.press(-2);assert.equal(g.s.end,1);assert(g.mastered());
  }
}
