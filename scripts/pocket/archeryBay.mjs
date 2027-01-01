export function exercise(start, assert, plain) {
  const g=start();g.press(0);
  const t=(400+Math.sqrt(400**2-4*315*77))/630;
  for(let k=0;k<2000&&!g.s.end;k++){
    const a=g.s.values;
    if(g.s.phase===1 && Math.abs(40+t*(115+170*a[0])-a[5])<5)g.press(-1);
    g.tick(.032);
  }
  assert.equal(g.s.end,1);assert.equal(g.s.steps,5);
}
