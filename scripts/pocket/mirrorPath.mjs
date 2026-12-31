export function exercise(start, assert, plain) {
  for(let k=1;k<45;k++){
    const g=start(k,k*2139);
    for(let step=0;step<6&&!g.s.end;step++){
      const i=g.s.path.find(i=>g.s.deck[i]!==g.s.cells[i]);assert(i>=0);g.press(i);
    }
    assert.equal(g.s.end,1);assert(g.mastered());
  }
}
