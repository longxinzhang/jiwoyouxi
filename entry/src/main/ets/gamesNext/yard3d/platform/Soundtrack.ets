import { common } from '@kit.AbilityKit';
import { media } from '@kit.MediaKit';
import { audio } from '@kit.AudioKit';
import { YardAudio } from '../../oddYard/platform/YardAudio';

const PREFIX: string = 'gamesNext/yard3d/audio/';

export class Soundtrack {
  private effects: YardAudio = new YardAudio();
  private music: media.SoundPool | undefined = undefined;
  private ctx: common.Context | undefined = undefined;
  private path: string = '';
  private loopId: number = -1;
  private stream: number = -1;
  private decoded:Set<number>=new Set<number>();
  private wanted: boolean = false;
  private busy: boolean = false;
  private disposed: boolean = false;
  private generation: number = 0;

  async init(ctx:common.Context,id:string):Promise<void> {
    if(!canIUse('SystemCapability.Multimedia.Media.SoundPool') ||
      !canIUse('SystemCapability.Multimedia.Audio.Core'))return;
    this.ctx=ctx;
    this.effects.init(ctx,PREFIX,['tap','hit','star','splash','bounce','boost','win','miss']);
    try {
      const pool=await media.createSoundPool(1,{ usage: audio.StreamUsage.STREAM_USAGE_GAME, rendererFlags:0 });
      if(this.disposed){await pool.release();return;}
      this.music=pool;
      pool.on('loadComplete',(value:number)=>{ this.decoded.add(value);this.ensure(); });
      const path=PREFIX+id+'.wav';
      const resource=await ctx.resourceManager.getRawFd(path);
      if(this.disposed){await ctx.resourceManager.closeRawFd(path);return;}
      this.path=path;
      this.loopId=await pool.load(resource.fd,resource.offset,resource.length);
      this.ensure();
    } catch (_) { console.warn('Yard3D music unavailable'); }
  }

  private async ensure():Promise<void>{
    if(!canIUse('SystemCapability.Multimedia.Audio.Renderer'))return;
    const pool=this.music;
    if(!pool || this.busy || this.disposed || !this.wanted || this.stream>=0 ||
      this.loopId<0 || !this.decoded.has(this.loopId))return;
    this.busy=true;
    const generation=this.generation;
    try {
      const channel=await pool.play(this.loopId,{ loop:-1,rate:audio.AudioRendererRate.RENDER_RATE_NORMAL,
        leftVolume:.37,rightVolume:.37,priority:1 });
      if(this.disposed||!this.wanted||generation!==this.generation)await pool.stop(channel).catch(()=>{});
      else this.stream=channel;
    } catch (_) { console.warn('Yard3D loop not started'); }
    this.busy=false;
    if(generation!==this.generation)this.ensure();
  }

  configure(music:boolean,effects:boolean):void {
    this.effects.setEnabled(effects);
    this.wanted=music;
    if(music)this.ensure();
    else {
      this.generation++;
      if(this.stream>=0 && this.music)this.music.stop(this.stream).catch(()=>{});
      this.stream=-1;
    }
  }
  play(effect:string):void { if(effect)this.effects.play(effect); }

  async release():Promise<void>{
    this.disposed=true;
    this.configure(false,false);
    await this.effects.release();
    if(this.music)await this.music.release().catch(()=>{});
    if(this.path && this.ctx)await this.ctx.resourceManager.closeRawFd(this.path).catch(()=>{});
    this.decoded.clear();
    this.music=undefined;
  }
}
