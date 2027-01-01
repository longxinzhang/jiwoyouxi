export function exercise(start, assert, plain) {
  const g=start();
  for(let i=0;i<3;i++){g.press(-1);g.tick(g.s.deck[i]/10+.1);g.press(-1);}
  assert.equal(g.s.end,1);assert(g.mastered());
  const late=start();for(let i=0;i<5;i++){late.press(0);late.tick(7);}assert.equal(late.s.end,2);
}
