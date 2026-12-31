export function exercise(start, assert, plain) {
  for(let seed=1;seed<=30;seed++){
    const g=start(1,seed);assert(g.s.path.length<25);
    for(let i=0;i<25&&!g.s.end;i++)for(let k=0;k<3&&!g.s.end&&g.s.cells[i]!==g.s.deck[i];k++)g.press(i);
    assert.equal(g.s.path.length,25);assert.equal(g.s.end,1);
  }
}
