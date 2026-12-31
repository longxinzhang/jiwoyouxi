export function exercise(start, assert, plain) {
  for(let k=1;k<=36;k++){
    const g=start(1,k);g.press(0);assert.equal(g.s.steps,0);
    while(!g.s.end)g.press(g.s.cells.indexOf(1,1));assert.equal(g.s.cells.filter(x=>x===1).length,1);
  }
  const g=start();g.s.cells=g.s.cells.map((_,i)=>i<4?1:0);g.press(1);assert.equal(g.s.end,1);
}
