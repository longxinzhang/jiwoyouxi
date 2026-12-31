export function exercise(start, assert, plain) {
  for(let seed=1;seed<64;seed++){
    const g=start(1+seed%6,seed);
    const s=g.s;
    assert(s.cells.includes(0));
    const given=s.deck.findIndex(Boolean);
    const old=s.selected;g.press(given);assert.equal(s.selected,old);
    for(let k=0;k<16&&!s.end;k++){
      const pos=s.cells.findIndex((v,i)=>!v&&[1,2,3,4].filter(x=>!g.conflict(i,x)).length===1);
      assert(pos>=0);
      g.press(pos);g.press(-[1,2,3,4].find(x=>!g.conflict(pos,x)));
    }
    assert.equal(s.end,1);
  }
}
