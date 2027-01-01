export function exercise(start, assert, plain) {
  for(let seed=1;seed<=70;seed++){
    const g=start(seed%14+1,seed);assert(g.placed()<8);
    for(const i of g.s.deck)if(!g.s.end)g.press(i);
    assert.equal(g.s.end,1);
  }
}
