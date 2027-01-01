export function exercise(start, assert, plain) {
  const g=start();g.press(-1);for(let j=0;j<1400&&!g.s.end;j++){
    g.tick(.035);const angle=(450-g.s.values[0])%360;if(g.free(angle))g.press(0);
  }
  assert.equal(g.s.end,1);assert(g.mastered());const b=start();b.press(-1);for(let i=0;i<4;i++)b.press(0);assert.equal(b.s.end,2);
}
