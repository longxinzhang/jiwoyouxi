export function exercise(start, assert, plain) {
  const g=start();g.press(-1);
  for(let k=0;k<500&&!g.s.end;k++){
    const x=[35,122,222,317].find(x=>g.s.cells.every((a,i)=>i%3||Math.abs(a-x)>32||Math.abs(g.s.cells[i+1]-245)>55));
    if(x)g.drag(x,245,false);g.tick(.04);
  }
  assert.equal(g.s.end,1);assert(g.mastered());
  const h=start();h.press(-1);h.s.values[0]=h.s.cells[0];h.s.cells[1]=258;h.tick(.02);assert.equal(h.s.tool,2);
}
