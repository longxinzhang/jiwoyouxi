export function exercise(start, assert, plain) {
  for(const k of [1,2]){
    const g=start(k),bag=[[g.serialize(),[]]],seen=new Set();
    while(bag.length){
      const [raw,p]=bag.shift();g.restore(raw);if(g.s.end)break;
      if(seen.has(String(g.s.cells)))continue;seen.add(String(g.s.cells));
      for(let i=0;i<g.s.cells.length;i++){g.restore(raw);if(g.can(i)){g.press(i);bag.push([g.serialize(),[...p,i]])}}
    }
    assert.equal(g.s.end,1);assert(g.mastered());assert.equal(g.s.steps,g.s.tool*(g.s.tool+2));
  }
}
