export function exercise(start, assert, plain) {
  const g=start();g.press(-4);g.press(-1);assert.equal(g.s.selected,1);
  for(let k=0;k<12;k++)g.tick(.07);assert.equal(g.s.steps,1);assert.equal(g.s.path.length,4);
  for(let k=0;k<50&&!g.s.end;k++)g.tick(.1);assert.equal(g.s.end,2);
  const f=start();for(const d of [1,1,1,1,11,11,-1,-1,-1,-1]){
    f.s.values[0]=f.s.path[0]+d;f.press(-1-[-1,-11,11,1].indexOf(d));
    let n=f.s.steps;for(let i=0;i<6&&f.s.steps===n;i++)f.tick(.1);
  }
  assert.equal(f.s.end,1);
}
