import { displaySync } from '@kit.ArkGraphics2D';

export class Pulse {
  private sync:displaySync.DisplaySync | undefined;
  private timer:number=-1;
  private last:number=0;
  private running:boolean=false;
  private callback:(dt:number)=>void=()=>{};
  private dispatch=():void=>{
    if(!this.running)return;
    const now=Date.now();
    const elapsed=now-this.last;
    if(elapsed<14)return;
    this.last=now;
    this.callback(Math.min(.1,elapsed/1000));
  };

  start(cb:(dt:number)=>void):void {
    if(this.running)return;
    this.running=true;
    this.callback=cb;
    this.last=Date.now();
    try{
      this.sync=displaySync.create();
      this.sync.setExpectedFrameRateRange({min:24,max:60,expected:60});
      this.sync.on('frame',this.dispatch);
      this.sync.start();
    }catch(_){
      this.timer=setInterval(this.dispatch,33);
    }
  }
  stop():void {
    this.running=false;
    clearInterval(this.timer);this.timer=-1;
    if(this.sync){
      try{this.sync.stop();this.sync.off('frame',this.dispatch);}catch(_){}
      this.sync=undefined;
    }
  }
}
