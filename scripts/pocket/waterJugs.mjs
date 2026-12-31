export function exercise(start, assert, plain) {
  for(let n=0;n<8;n++){
    const g=start();g.rand=()=>n;g.setup();
    const [a,b]=g.s.deck;const q=[[g.serialize(),[]]],seen=new Set();
    let best=[];
    while(q.length){
      const [data,actions]=q.shift();g.restore(data);
      if(g.s.end){best=actions;break;}
      if(seen.has(String(g.s.cells)))continue;seen.add(String(g.s.cells));
      for(const i of [-1,-2,0,1,2,3]){g.restore(data);g.press(i);assert(g.s.cells[0]<=a&&g.s.cells[1]<=b);q.push([g.serialize(),[...actions,i]])}
    }
    assert(best.length>0 && best.length<=10,n+' '+best.length);
  }
}
