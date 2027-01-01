export function exercise(start, assert, plain) {
  for(let seed=1;seed<50;seed++){
    const g=start(1,seed*349);
    for(let j=0;j<12;j++){
      const p=plain(g.pair());assert.equal(p.length,2);g.press(p[0]);g.press(p[1]);
    }
    assert.equal(g.s.end,1);assert(g.mastered());
  }
}
