export function exercise(start, assert, plain) {
  for(let k=1;k<90;k++){
    const g=start(k%2+1,k*3007);assert(g.step()>=0);
    for(const p of g.s.deck)g.press(p);
    assert.equal(g.s.end,1);assert(g.mastered());
  }
}
