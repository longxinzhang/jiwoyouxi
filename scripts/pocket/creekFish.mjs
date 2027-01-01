export function exercise(start, assert, plain) {
  const g=start();for(let k=0;k<3;k++){
    g.press(-1);g.tick(4);assert.equal(g.s.phase,2);g.press(-1);
    for(let j=0;j<4;j++){g.tick(.8);g.press(-1)}
  }assert.equal(g.s.end,1);assert(g.mastered());
  const b=start();b.press(-1);b.tick(4);b.press(-1);b.press(-1);b.press(-1);b.press(-1);assert.equal(b.s.tool,2);
}
