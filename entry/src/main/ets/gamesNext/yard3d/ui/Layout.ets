import { YardInsets, YardCrease, YardRect, yardPanes } from '../../oddYard/ui/YardLayout';

export interface StudioLayout {
  view:YardRect;
  frame:YardRect;
  pane:YardRect;
  title:YardRect;
  tools:YardRect;
  left:YardRect;
  right:YardRect;
  dock:YardRect;
  cue:YardRect;
  tiny:boolean;
}

function rect(x:number,y:number,w:number,h:number):YardRect {
  return {x:x,y:y,width:Math.max(1,w),height:Math.max(1,h)};
}

// The surface is always the full window. Only the thumb targets, camera's
// subject and dialogs need to avoid glass edges, cutouts and hinge bands.
export function studioLayout(w:number,h:number,insets:YardInsets,folds:YardCrease[],drive:boolean):StudioLayout {
  const view=rect(0,0,w,h);
  const panes=yardPanes(w,h,insets,folds);
  const usable=panes.filter((q:YardRect)=>q.width>=240&&q.height>=196);
  const all=usable.length?usable:panes;
  const byRow=all.slice().sort((a:YardRect,b:YardRect)=>a.y-b.y||a.x-b.x);
  const top=byRow.filter((q:YardRect)=>q.y===byRow[0].y);
  const bottom=byRow.filter((q:YardRect)=>q.y===byRow[byRow.length-1].y);
  const panel=top.length===3?top[1]:top.slice().sort((a:YardRect,b:YardRect)=>b.width-a.width)[0];
  const a=top[0],b=top[top.length-1],c=bottom[0],d=bottom[bottom.length-1];
  const narrow=w<370;
  const gap=narrow?8:Math.min(27,Math.max(13,Math.round(Math.min(w,h)*.034)));
  const toolsW=a===b && a.width<342?44:96;
  const tools=rect(b.x+b.width-gap-toolsW,b.y+gap,toolsW,44);
  const title=rect(a.x+gap,a.y+gap,Math.min(245,a.width-2*gap-(a===b?toolsW+7:0)),48);
  const edge=Math.max(gap,Math.min(48,Math.round(w*.036)));
  const up=Math.max(14,Math.min(45,Math.round(h*.07)));
  const spread=c===d?Math.min(c.width/2-edge-5,c.width*.36):Math.min(c.width,d.width)-edge-9;
  const key=Math.max(44,Math.min(83,Math.floor((spread-12)/2.25),Math.round(h*.183)));
  const left=rect(c.x+edge,c.y+c.height-up-key*2.12,key*2+10,key*2.12);
  const right=rect(d.x+d.width-edge-key*2.25-9,d.y+d.height-up-key*2.12,key*2.25+9,key*2.12);
  const bank=bottom.length===3?bottom[1]:bottom.slice().sort((u:YardRect,v:YardRect)=>v.width-u.width)[0];
  const dockW=Math.min(bank.width>=915?624:544,bank.width-2*gap);
  const dockH=bank.width>=460&&h>400?62:52;
  const foot=Math.min(31,Math.max(11,h*.034));
  const dock=rect(bank.x+(bank.width-dockW)/2,bank.y+bank.height-foot-dockH,dockW,dockH);
  const centerSpace=tools.x-title.x-title.width;
  const cueW=Math.min(panel.width-2*gap,340);
  let cue=rect(panel.x+(panel.width-cueW)*.5,panel.y+gap+55,cueW,32);
  if(top.length===3)cue=rect(panel.x+gap,panel.y+gap,panel.width-gap*2,36);
  else if(a===b&&centerSpace>273&&h<500){
    const size=Math.min(centerSpace-18,320);
    cue=rect(title.x+title.width+(centerSpace-size)/2,title.y+5,size,35);
  }else if(!drive&&h>470&&bank===panel)cue=rect(dock.x+(dock.width-cueW)*.5,dock.y-44,cueW,35);
  else if(top.length===2)cue=rect(b.x+gap,b.y+gap+55,b.width-gap*2,35);

  let frame=view;
  if(drive){
    // An off-axis camera keeps the player to one side of a book hinge.
    const x=top.length===2?(panel.x<w/2?-.15:.15)*w:0;
    if(top[0].y!==bottom[0].y)frame=rect(x,panel.y,w,panel.height);
    else frame=rect(x,0,w,h);
  }else{
    const pad=panel===a?gap+51:gap;
    const base=bank===panel?foot+dockH+(h>470?36:4):gap;
    frame=rect(panel.x,panel.y+pad,panel.width,panel.height-pad-base);
  }
  return {view:view,frame:frame,pane:panel,title:title,tools:tools,left:left,right:right,
    dock:dock,cue:cue,tiny:!usable.length||(!drive&&frame.height<105)||w<253||h<235};
}
