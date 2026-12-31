export function exercise(start, assert, plain) {
  for(let k=1;k<=60;k++){
    const g=start(2,k*953);
    for(const i of g.s.deck)g.press(i);
    assert.equal(g.s.end,1);assert.equal(g.s.steps,g.s.deck.length);
  }
}
