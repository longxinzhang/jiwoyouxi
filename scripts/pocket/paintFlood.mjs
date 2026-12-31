export function exercise(start, assert, plain) {
  for(let k=1;k<=55;k++){
    const g=start(4,k);let n=g.region(g.s.cells).length;assert(n<36);
    for(const v of g.s.deck){
      g.press(-v-1);const a=g.region(g.s.cells).length;assert(a>n);n=a;
    }
    assert.equal(g.s.end,1);assert.equal(n,36);
  }
}
