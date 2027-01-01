export function exercise(start, assert, plain) {
  for(let seed=1;seed<=100;seed++){
    const g=start(1,seed);assert(g.full()<4);for(const i of g.s.deck){if(!g.s.end)g.press(i)}
    assert.equal(g.s.end,1);
  }
}
