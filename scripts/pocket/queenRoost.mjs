export function exercise(start, assert, plain) {
  for(let i=1;i<=50;i++){
    const g=start(6,i),p=g.s.deck;
    g.press(p[0]);g.press(p[1]%5);assert.equal(g.birds(),1);
    p.slice(1).forEach(x=>g.press(x));assert.equal(g.birds(),5);assert.equal(g.s.end,1);
  }
}
