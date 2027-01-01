export function exercise(start, assert, plain) {
  for(let seed=1;seed<35;seed++){
    const g=start(1,seed*457);let best=-1,path;
    for(let mask=0;mask<256;mask++){
      const p=g.s.cells.map((_,i)=>i).filter(i=>mask&(1<<i));const total=a=>p.reduce((n,i)=>n+a[i],0);
      if(total(g.s.cells)<=g.s.tool && total(g.s.deck)>best){best=total(g.s.deck);path=p;}
    }
    path.forEach(i=>g.press(i));g.press(-2);assert.equal(g.s.end,1);assert(g.mastered());
  }
}
