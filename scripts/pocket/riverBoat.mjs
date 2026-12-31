export function exercise(start, assert, plain) {
  const g=start();g.press(0);g.press(-1);assert.equal(g.s.steps,0);g.press(0);
  for(const i of [1,-1,0,1,2,-1,1]){if(i>=0)g.press(i);g.press(-1);}
  assert.equal(g.s.end,1);assert.equal(g.s.steps,7);assert(g.mastered());
}
