export function exercise(start, assert, plain) {
  const g=start();g.press(-1);
  for(let i=0;i<10;i++){const [a,o,b]=g.s.values;assert.equal(new Set(g.s.cells).size,4);g.press(g.s.cells.indexOf([a+b,a-b,a*b][o]));}
  assert.equal(g.s.end,1);const late=start();late.press(-1);late.tick(46);assert.equal(late.s.end,2);
}
