export function exercise(start, assert, plain) {
  for(let i=1;i<=50;i++){
    const g=start(2,i*312);assert(g.s.deck.length>=18);
    for(const pos of g.s.deck)g.press(pos);
    assert.equal(g.s.end,1);assert(g.mastered());
  }
}
