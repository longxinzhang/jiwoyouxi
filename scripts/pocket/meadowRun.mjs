export function exercise(start, assert, plain) {
  const g=start();g.press(-1);
  for(let k=0;k<3000&&!g.s.end;k++){
    const a=g.s.values;
    if(a[2]<78+(143+g.s.steps*8)*.4&&a[2]>90&&!a[0])g.press(0);
    g.tick(.032);
  }
  assert.equal(g.s.end,1);
  const b=start();b.press(-1);for(let k=0;k<100&&!b.s.end;k++)b.tick(.04);assert.equal(b.s.end,2);
}
