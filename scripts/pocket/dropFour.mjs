export function exercise(start, assert, plain) {
  for(let i=0;i<30;i++){
    const g=start(2,i+1);
    while(!g.s.end){const k=[3,2,4,1,5,0,6].find(x=>g.hole(x)>=0);g.press(k);}
    assert(g.s.steps<=21);
  }
  const g=start();g.s.cells[35]=g.s.cells[36]=g.s.cells[37]=1;g.press(3);assert.equal(g.s.end,1);
}
