export function exercise(start, assert, plain) {
  for(let seed=1;seed<=36;seed++){
    const g=start(4,seed);const path=plain(g.s.values);assert.notEqual(g.placed(),g.s.path.length);
    for(const i of path)if(!g.s.end)g.press(i);
    assert.equal(g.s.end,1);
  }
}
