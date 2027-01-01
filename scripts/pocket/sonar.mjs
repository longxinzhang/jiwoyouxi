export function exercise(start, assert, plain) {
  for(let k=0;k<36;k++){
    const g=start();g.s.selected=k;g.press(-2);g.press(9);g.press(9);assert.equal(g.s.steps,0);g.press(-1);
    g.press(0);if(g.s.end)continue;g.press(5);if(g.s.end)continue;
    const x=(g.s.cells[0]-g.s.cells[5]+5)/2, y=g.s.cells[0]-x;
    g.press(y*6+x);assert.equal(g.s.end,1);
  }
}
