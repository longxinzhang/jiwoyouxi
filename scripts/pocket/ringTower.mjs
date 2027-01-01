export function exercise(start, assert, plain) {
  for(let n=3;n<=6;n++){
    const g=start(n-2);
    function move(q,a,b,c){if(!q)return;move(q-1,a,c,b);g.press(a);g.press(b);move(q-1,c,b,a)}
    move(n,0,2,1);assert.equal(g.s.steps,2**n-1);assert.equal(g.s.end,1);
  }
}
