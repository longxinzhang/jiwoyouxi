export function exercise(start, assert, plain) {
  for(let k=1;k<=25;k++){
    const g=start(1,k);for(let i=0;i<24&&!g.s.end;i++)g.press((i*7+k)%24);
    assert(g.s.end);assert.equal(g.count(1)+g.count(2),9);assert(!g.s.cells.includes(0));
    for(let j=0;j<9;j++)assert(!g.empty(j).length);
  }
}
