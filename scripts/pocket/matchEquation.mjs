export function exercise(start, assert, plain) {
  for(let k=0;k<27;k++){
    const g=start();g.rand=()=>k;g.setup();const [a,b]=g.s.deck;
    assert(g.lit(a)&&!g.lit(b));g.press(a);g.press(b);assert.equal(g.s.end,1);assert(g.mastered());
  }
}
