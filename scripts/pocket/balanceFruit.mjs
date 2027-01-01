export function exercise(start, assert, plain) {
  for(let i=0;i<9;i++){
    const g=start();g.s.selected=i;for(let j=0;j<6;j++){g.press(j);if(j>=3)g.press(j)}
    g.press(-1);const first=[6,0,3][g.s.path[1]];g.press(first);g.press(first+1);g.press(first+1);g.press(-1);
    g.press(-3);g.press(first+[2,0,1][g.s.path[4]]);assert.equal(g.s.end,1);assert(g.mastered());
  }
}
