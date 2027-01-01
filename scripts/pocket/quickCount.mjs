export function exercise(start, assert, plain) {
  const g=start();g.press(g.s.cells.indexOf(1));g.tick(.1);g.press(g.s.cells.indexOf(6));
  assert.equal(g.s.elapsed,2.1);assert.equal(g.s.tool,1);for(let n=2;n<=25;n++)g.press(g.s.cells.indexOf(n));
  assert.equal(g.s.end,1);assert(g.s.score>0);
}
