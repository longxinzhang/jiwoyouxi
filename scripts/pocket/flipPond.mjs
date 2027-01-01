export function exercise(start, assert, plain) {
  for(let k=1;k<=30;k++){
    const g=start(1,k);assert.equal(g.options(1).length,4);
    let n=0;while(!g.s.end&&n++<36){let a=g.options(1);assert(a.length);g.press(a[k%a.length]);}
    assert(g.s.end);assert(!g.options(2).length&&!g.options(1).length);
  }
}
