export function exercise(start, assert, plain) {
  for(let k=1;k<=45;k++){
    const g=start(3,k*907);
    g.s.deck.forEach((v,i)=>{if(!g.s.cells[i]){g.press(v+8);g.press(i);}});
    assert.equal(g.s.end,1);assert(g.mastered());
  }
}
