export function exercise(start, assert, plain) {
  const g=start();g.press(-1);
  for(let j=0;j<12;j++){
    let k=0;while(Math.abs(g.s.values[0]-98)>4&&k++<400)g.tick(.02);
    g.press(-1);
  }
  assert.equal(g.s.end,1);assert.equal(g.s.score,1920);
  const lost=start();lost.press(0);lost.press(0);lost.press(0);assert.equal(lost.s.end,2);
}
