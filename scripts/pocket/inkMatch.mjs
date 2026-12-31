export function exercise(start, assert, plain) {
  const g=start();g.press(-1);g.press(g.s.values[1-g.s.tool]);assert.equal(g.s.elapsed,1);
  for(let k=0;k<16;k++)g.press(g.s.values[g.s.tool]);assert.equal(g.s.end,1);
  const f=start();f.press(-1);f.tick(30);assert.equal(f.s.end,2);
}
