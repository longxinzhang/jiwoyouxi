export function exercise(start, assert, plain) {
  for(let k=1;k<=60;k++){
    const g=start(k%11+1,k);assert(g.count()>=6);
    for(const i of g.s.deck)g.press(i);
    assert.equal(g.count(),1);assert.equal(g.s.end,1);
  }
}
