export function exercise(start, assert, plain) {
  for(let seed=1;seed<=40;seed++){
    const g=start(4,seed);let moves=0;
    while(!g.s.end&&moves++<26){
      const q=g.balance();assert(q);
      let k=g.s.cells.findIndex(n=>(n^q)<n);
      g.press(k*7+(g.s.cells[k]^q));
    }
    assert.equal(g.s.end,1);
  }
}
