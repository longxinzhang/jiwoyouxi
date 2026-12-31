export function exercise(start, assert, plain) {
  const g=start();g.press(-1);g.press(g.s.values[1]);assert.equal(g.s.tool,1);
  for(let k=0;k<12;k++)g.press(g.s.values[0]);assert.equal(g.s.end,1);
  const f=start();f.press(-1);for(let i=0;i<18;i++)f.tick(2);assert.equal(f.s.end,2);
}
