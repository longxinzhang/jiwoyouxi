export function exercise(start, assert, plain) {
  const g=start();g.press(-1);
  for(let k=0;k<1600&&!g.s.end;k++){
    const [,x,,fruit]=g.s.values;g.drag(fruit?x:x<180?309:50,0,false);g.tick(.04);
  }
  assert.equal(g.s.end,1);assert.equal(g.s.tool,3);
  const b=start();b.press(-1);for(let k=0;k<400&&!b.s.end;k++){let a=b.s.values;b.drag(a[3]?(a[1]>180?50:309):a[1],0,false);b.tick(.07)}
  assert.equal(b.s.end,2);
}
