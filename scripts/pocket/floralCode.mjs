export function exercise(start, assert, plain) {
  const g=start();const a=plain(g.s.deck);g.press(a[0]);g.press(a[0]);assert.equal(g.s.path.length,1);
  g.press(-1);[a[0],a[2],a[3],a[1]].forEach(x=>g.press(x));assert.deepEqual(plain(g.s.cells.slice(4)),[1,3]);
  a.forEach(x=>g.press(x));assert.equal(g.s.end,1);
  const fail=start();for(let k=0;k<7;k++)a.slice().reverse().forEach(x=>fail.press(x));assert.equal(fail.s.end,2);
}
