export function exercise(start, assert, plain) {
  for(let k=0;k<40;k++){
    const g=start(1,k+1);
    g.press(-2);g.press(0);assert.equal(g.s.cells[0],2);assert(g.undo());g.press(-1);
    g.s.deck.forEach((v,i)=>{if(v)g.press(i)});
    assert.equal(g.s.end,1);
  }
}
