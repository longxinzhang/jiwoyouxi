export function exercise(start, assert, plain) {
  const g=start();g.press(1);const v=g.s.cells[1];g.press(-1);assert.equal(g.s.cells[1],v);
  for(let i=0;i<5;i++){g.s.cells=[6,6,5,5,3];g.press(i+5);}
  assert.equal(g.s.end,1);assert.equal(g.s.tool,88);assert(g.mastered());
}
