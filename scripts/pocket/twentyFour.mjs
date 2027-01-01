export function exercise(start, assert, plain) {
  function route(v){
    if(v.filter(x=>x!==null).length===1)return v.includes(24)?[]:null;
    for(let i=0;i<4;i++)for(let j=0;j<4;j++)if(i!==j&&v[i]!==null&&v[j]!==null){
      const a=v[i],b=v[j],ops=[a+b,a-b,a*b,a/b];
      for(let k=0;k<4;k++)if(Number.isInteger(ops[k])){
        const t=v.slice();t[i]=null;t[j]=ops[k];const path=route(t);
        if(path)return [i,-k-1,j,...path];
      }
    } return null;
  }
  for(let seed=1;seed<13;seed++){
    const g=start();g.rand=n=>n===12?seed-1:0;g.setup();
    const p=route(plain(g.s.cells));assert(p,'unsolvable set '+g.s.cells);p.forEach(i=>g.press(i));assert.equal(g.s.end,1);
  }
}
