export function exercise(start, assert, plain) {
  const g=start();for(let k=0;k<6;k++){
    const [a,b,n]=g.s.values;for(let j=0;j<a*n/b;j++)g.press(-2);g.press(-3);
  }assert.equal(g.s.end,1);assert(g.mastered());
}
