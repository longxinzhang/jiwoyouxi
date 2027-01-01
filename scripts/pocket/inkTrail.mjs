export function exercise(start, assert, plain) {
  for(let k=1;k<=30;k++){
    const g=start(6,k);const path=plain(g.s.deck);
    assert(path.length>=12);
    for(const i of path.slice(1)){g.view();g.drag(44+i%5*67,44+Math.floor(i/5)*67,false)}
    assert.equal(g.s.end,1);
  }
  const swift=start();
  swift.s.cells=Array(25).fill(1);swift.s.path=[0];swift.s.deck=[0,1,2,3,4,9];
  swift.view();swift.drag(310,45,false);assert.deepEqual(plain(swift.s.path),[0,1,2,3,4]);
  swift.s.path=[0];swift.s.cells[2]=0;swift.view();swift.drag(310,45,false);
  assert.deepEqual(plain(swift.s.path),[0,1],'never hop across a skipped obstacle');
}
