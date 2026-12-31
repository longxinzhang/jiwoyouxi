export function exercise(start, assert, plain) {
  for(let k=1;k<=120;k++){
    const g=start(2,k);assert.equal(new Set(g.s.deck).size,3);
    for(const d of g.s.values)if(!g.s.end)g.press(-1-[-1,-6,6,1].indexOf(d));
    assert.equal(g.s.end,1);
  }
}
