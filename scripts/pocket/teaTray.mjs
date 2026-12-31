export function exercise(start, assert, plain) {
  for(let seed=1;seed<50;seed++){
    const g=start(1,seed);for(const c of g.s.deck)g.press(c);
    assert.equal(g.s.end,1);assert(!g.s.path.length);assert(g.mastered());
  }
}
