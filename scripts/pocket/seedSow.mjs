export function exercise(start, assert, plain) {
  for(let k=1;k<=60;k++){
    const g=start(2,k);let turns=0;
    const sum=()=>g.s.cells.reduce((a,b)=>a+b,0);const total=sum();
    while(!g.s.end&&turns++<150){
      const a=[0,1,2,3].filter(i=>g.s.cells[i]>0);
      g.press(a[(k+turns)%a.length]);assert.equal(sum(),total);
    }
    assert(g.s.end);assert.equal(g.s.cells[4]+g.s.cells[9],total);
  }
}
