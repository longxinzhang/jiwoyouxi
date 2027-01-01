import { window } from '@kit.ArkUI';

// Serialize bar changes so a quick exit cannot leave the lobby in game mode.
export class FullScreen {
  private pending:Promise<void>=Promise.resolve();
  private host:window.Window | undefined;
  private restoreStatus:boolean=false;
  private restoreIndicator:boolean=false;

  enter(win:window.Window,landscape:boolean):void {
    this.host=win;
    try{
      this.restoreStatus=win.getWindowAvoidArea(window.AvoidAreaType.TYPE_SYSTEM).topRect.height>0;
      this.restoreIndicator=win.getWindowAvoidArea(window.AvoidAreaType.TYPE_NAVIGATION_INDICATOR).bottomRect.height>0;
    }catch(_){this.restoreStatus=true;this.restoreIndicator=true;}
    this.pending=this.pending.then(async()=>{
      if(this.host!==win)return;
      await win.setSpecificSystemBarEnabled('status',false).catch(()=>{});
      if(this.host!==win)return;
      await win.setSpecificSystemBarEnabled('navigationIndicator',false).catch(()=>{});
      if(this.host===win&&landscape)await win.setPreferredOrientation(window.Orientation.AUTO_ROTATION_LANDSCAPE).catch(()=>{});
    }).catch(()=>{});
  }
  release():void {
    const win=this.host;
    this.host=undefined;
    if(!win)return;
    this.pending=this.pending.then(async()=>{
      if(this.restoreStatus)await win.setSpecificSystemBarEnabled('status',true).catch(()=>{});
      if(this.restoreIndicator)await win.setSpecificSystemBarEnabled('navigationIndicator',true).catch(()=>{});
    }).catch(()=>{});
  }
}
