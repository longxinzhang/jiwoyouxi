export function exercise(start, assert, plain) {
  const g=start();g.press(-1);
  for(let k=0;k<900&&!g.s.end;k++){
    const s=g.s;if(s.cells.length&&!s.path.length)g.drag(s.cells[0],s.cells[1]+34,true);g.tick(.04);
  }
  assert.equal(g.s.end,1);assert(g.mastered());
  const f=start();f.press(-1);for(let k=0;k<350&&!f.s.end;k++)f.tick(.08);assert.equal(f.s.end,2);
}
