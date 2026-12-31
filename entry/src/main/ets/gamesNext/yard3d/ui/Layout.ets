import { YardInsets, YardCrease, YardRect, yardPanes } from '../../oddYard/ui/YardLayout';

export interface StudioLayout {
  view:YardRect;
  hud:YardRect;
  pane:YardRect;
  book:YardRect;
  dual:boolean;
  tiny:boolean;
  high:boolean;
}

function rect(x:number,y:number,w:number,h:number):YardRect {
  return {x:x,y:y,width:w,height:h};
}

export function studioLayout(w:number,h:number,insets:YardInsets,folds:YardCrease[],drive:boolean):StudioLayout {
  const panes=yardPanes(w,h,insets,folds).sort((a:YardRect,b:YardRect)=>b.width*b.height-a.width*a.height);
  const available=panes.filter((p:YardRect)=>p.width>=260 && p.height>=230);
  let p=available.length?available[0]:panes[0];
  const tiny=!available.length;
  const spare=available.find((q:YardRect)=>q!==p && q.width>=270 && q.height>=251);
  let book=rect(0,0,0,0);
  let hud=p;
  let view=p;
  const dual=spare!==undefined || (p.width>=645 && p.width>p.height*.88) || (p.width>=505 && p.height<390);
  if(spare!==undefined) {
    if((p.x>spare.x||p.y>spare.y)&&p.width>=270&&p.height>=251)view=spare;
    else hud=spare;
    if(available.length===3 && available.every((q:YardRect)=>q.width>=270 && q.height>=251)) {
      const ordered=available.slice().sort((a:YardRect,b:YardRect)=>a.x-b.x+a.y-b.y);
      book=ordered[0];
      view=ordered[1];
      hud=ordered[2];
      p=ordered[1];
    }
  }else if(dual) {
    const side=Math.floor(Math.max(p.width<575?266:278,Math.min(384,p.width*(drive?.29:.35))));
    hud=rect(p.x+p.width-side,p.y,side,p.height);
    view=rect(p.x,p.y,p.width-side,p.height);
  }
  if(dual) {
    const pad=view.width<410 ? 6 : 12;
    const vw=view.width-pad*2;
    const vh=Math.min(view.height-pad*2,vw*(drive?1.1:1.34));
    const fitted=Math.min(vw,vh*(drive?2.36:1.75));
    view=rect(view.x+(view.width-fitted)/2,view.y+(view.height-vh)/2,fitted,vh);
    hud=rect(hud.x+10,hud.y+5,hud.width-20,hud.height-10);
  }else{
    const aspect=drive?1.19:1.38;
    const vw=Math.min(590,Math.max(1,p.width-24));
    const vh=Math.max(1,Math.min(vw*aspect,p.height-223));
    const gap=Math.max(0,(p.height-223-vh)/2);
    const x=p.x+(p.width-vw)/2;
    hud=rect(x,p.y+gap,vw,vh+223);
    view=rect(x,p.y+gap+53,vw,vh);
  }
  return {view:view,hud:hud,pane:p,book:book,dual:dual,tiny:tiny||view.width<212||view.height<156,high:dual&&hud.height>=470};
}
