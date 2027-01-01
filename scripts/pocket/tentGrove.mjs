export function exercise(start, assert, plain) {
  for(let seed=1;seed<=80;seed++){
    const g=start(4,seed);assert(g.match(g.s.deck,[]));
    for(const i of g.s.deck)g.press(i);
    assert.equal(g.s.end,1);
  }
}
