export function exercise(start, assert, plain) {
  const g=start();g.press(-1);for(let r=0;r<5;r++){
    for(let i=0;i<120&&g.playing();i++)g.tick(.07);
    assert.equal(g.s.phase,2);for(const i of g.s.deck.slice())g.press(i);
  }
  assert.equal(g.s.end,1);assert.equal(g.s.score,1500);
  const b=start();b.press(-1);b.tick(.1);assert.equal(b.s.selected,b.s.deck[0]);
}
