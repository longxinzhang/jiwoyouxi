export function exercise(start, assert, plain) {
  for(let k=1;k<=30;k++){
    const g=start(6,k);const path=plain(g.s.deck);
    assert(path.length>=12);
    for(const i of path.slice(1)){g.view();g.drag(44+i%5*67,44+Math.floor(i/5)*67,false)}
    assert.equal(g.s.end,1);
  }
}
