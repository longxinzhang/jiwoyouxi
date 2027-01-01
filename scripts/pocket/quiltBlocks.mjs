export function exercise(start, assert, plain) {
  const g=start();g.press(33);assert.equal(g.s.tool,2);assert(g.mastered());g.undo();assert.equal(g.s.tool,0);
  g.press(33);g.s.cells.fill(0);g.s.tool=5;g.s.deck[0]=0;
  for(let k=0;k<5;k++)g.s.cells[k]=7;g.press(5);assert.equal(g.s.end,1);
}
