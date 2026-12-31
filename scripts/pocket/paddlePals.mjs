export function exercise(start, assert, plain) {
  const g=start();g.press(-1);
  for(let j=0;j<5;j++){
    const a=g.s.values;a[2]=18;a[3]=19;a[4]=0;a[5]=-260;a[1]=160;
    g.tick(.04);
  }
  assert.equal(g.s.end,1);assert.equal(g.s.score,500);
  const b=start();b.drag(180,0,true);const a=b.s.values;a[3]=300;a[4]=0;b.tick(.04);assert(a[5]<0);
  for(let k=0;k<2000&&!b.s.end;k++)b.tick(.04);assert(b.s.end);
}
