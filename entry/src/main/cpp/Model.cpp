#include "Model.h"

namespace yard {
namespace {
constexpr unsigned ivory=0xFFF7EE, cocoa=0x39222A, cheek=0xF3918E, pupil=0x231720;
constexpr unsigned pants=0xB57443, top=0xB03550, collar=0x8F223B, sole=0x392726;

struct Rig {
    World& w;
    float time;
    float swing;
    int pose;
    void bone(M frame,V a,V b,float r,unsigned c,int finish=MATTE) {
        w.put(CYL,frame*link(a,b,r),c,finish);
        for (V p:{a,b}) w.unit(PEBBLE,frame,p,{r,r,r},c,finish);
    }
    void brow(M head,float side){
        for(int k=0;k<6;k++){
            auto point=[side](float a){
                float x=side*(.112f+.174f*a);
                float y=side<0?.157f+.042f*sinf(a*PI):.15f-.055f*sinf(a*2.f);
                return V{x,y,.512f*sqrtf(1-x*x/.28f-y*y/.265f)};
            };
            bone(head,point(k/6.f),point((k+1)/6.f),.024f,0xC2ABB1);
        }
    }
    void face(M h){
        w.unit(BALL,h,{0,0,0},{.55f,.526f,.515f},ivory);
        w.unit(FEATHER,h,{.04f,.426f,0},{.40f,.103f,.141f},ivory,MATTE,rz(.27f));
        w.unit(FEATHER,h,{.251f,.319f,.01f},{.26f,.081f,.095f},ivory,MATTE,rz(.05f));
        float blink=std::fmod(time+.67f,4.5f);
        float open=std::max(.05f,std::min(1.f,std::abs(blink-2.7f)*12.f));
        for(float side:{-1.f,1.f}) {
            M e=h*at({side*.169f,.025f,.48f})*ry(side*.32f)*rz(-.025f*side);
            // Flattened upper lids, semicircular amber irises and separate catchlights.
            w.unit(EYE,e,{0,0,0},{.175f,.111f*open,.035f},cocoa);
            w.unit(EYE,e,{0,-.009f*open,.015f},{.151f,.082f*open,.033f},0xF1AB2F);
            w.unit(EYE,e,{-.014f*side,0,.037f},{.087f,.092f*open,.026f},pupil);
            w.unit(PEBBLE,e,{-.021f,-.036f*open,.064f},{.018f,.018f*open,.009f},0xFFF9EE);
            bone(e,{-.163f,.002f,.019f},{.165f,.002f,.019f},.009f,cocoa);
            w.unit(BALL,h,{side*.325f,-.135f,.397f},{.089f,.033f,.014f},cheek,MATTE,ry(side*.61f));
            brow(h,side);
            // Three dark angular strokes on either cheek follow the actual sphere.
            V zig[5]={{.504f,-.116f,.142f},{.488f,-.215f,.134f},{.418f,-.151f,.292f},
                {.418f,-.277f,.201f},{.339f,-.237f,.325f}};
            for(auto& p:zig)p.x*=side*1.03f;
            for(int i=0;i<4;i++)bone(h,zig[i],zig[i+1],.0135f,0x362129);
        }
        w.unit(BILL,h,{0,-.157f,.435f},{.096f,.095f,.205f},0xEC9022);
        w.unit(BILL,h,{0,-.18f,.443f},{.089f,.07f,.188f},0xB65B24,MATTE,rx(.13f));
        w.unit(BILL,h,{0,-.158f,.447f},{.092f,.015f,.199f},cocoa,MATTE,rx(.07f));
    }
    void boot(M root,float f){
        M leg=root*at({f*.17f,.75f,0})*rx(pose==2?-1.19f:pose==4?.57f*f*swing:0);
        if(pose!=2 && pose!=4){
            w.unit(CYL,leg,{0,-.235f,0},{.161f,.37f,.178f},pants);
        } else bone(leg,{0,0,0},{0,-.31f,0},.159f,pants);
        M calf=leg*at({0,-.31f,0})*rx(pose==2?.86f:pose==4?.28f*std::max(0.f,f*swing):0);
        if(pose==2 || pose==4) w.unit(CYL,calf,{0,-.145f,0},{.158f,.167f,.166f},pants);
        w.unit(CYL,calf,{0,-.276f,0},{.164f,.021f,.18f},0x634032);
        M shoe=calf*at({0,-.344f,.064f})*ry(f*.13f);
        w.unit(BOX,shoe,{0,-.063f,.013f},{.174f,.027f,.226f},sole);
        w.unit(BOX,shoe,{0,-.009f,.012f},{.168f,.051f,.212f},ivory);
        w.unit(BALL,shoe,{0,.009f,.018f},{.17f,.089f,.225f},ivory);
    }
    void arm(M t,float f){
        V upper={.291f*f,.563f,.012f},elbow={.442f*f,.318f,.064f},hand={.324f*f,.152f,.211f};
        switch(pose){
            case 0:
                if(f>0){elbow={.466f,.284f,.24f};hand={.04f,.49f,.455f};}
                else { elbow={-.497f,.275f,.06f};hand={-.295f,.106f,.114f}; }
                break;
            case 1:
                elbow={.391f*f,.331f,.213f};
                hand={.06f*f+.21f*swing,.23f+.13f*swing*swing,.539f};
                break;
            case 2: elbow={.474f*f,.326f,.174f};hand={.249f*f,.367f,.46f};break;
            case 3: elbow={.552f*f,.53f+f*swing*.1f,0};hand={.774f*f,.553f+f*swing*.22f,.138f};break;
            case 4: elbow.z=.04f-.15f*swing*f;hand.z=.127f-.28f*swing*f;break;
            case 5: elbow={.427f*f,.345f,.113f};hand={.305f*f,.46f+.125f*swing,.443f};break;
            case 7:
                elbow={.437f*f,.357f,.17f};
                hand=f<0?V{-.41f,.35f+.09f*swing,.51f}:V{.402f,.26f,.313f};
                break;
            case 6: elbow={.47f*f,.79f,.10f};hand={.58f*f,1.023f+.07f*swing,.285f};break;
        }
        bone(t,upper,elbow,.127f,top,CHECK);
        V mid=elbow+(hand-elbow)*.69f;
        bone(t,elbow,mid,.122f,top,CHECK);
        w.put(CYL,t*link(mid-(hand-mid)*.25f,mid+(hand-mid)*.29f,.129f),collar);
        if(pose==0 && f>0) {
            w.unit(BALL,t,hand,{.18f,.154f,.111f},ivory);
            bone(t,hand+V{.08f,0,0},hand+V{.086f,.171f,-.02f},.068f,ivory);
            bone(t,hand+V{-.013f,.047f,.035f},hand+V{-.274f,.141f,.012f},.052f,ivory);
        } else {
            w.unit(BALL,t,hand,{.12f,.118f,.132f},ivory);
            w.unit(PEBBLE,t,hand+V{-.065f*f,.057f,.039f},{.065f,.063f,.084f},ivory);
        }
    }
    void build(const M& root){
        M base=root*at({0,.753f,0});
        w.unit(BALL,base,{0,.011f,0},{.336f,.15f,.223f},pants);
        for(float f:{-1.f,1.f})boot(root,f);
        M t=base*rz((pose==3?.14f:pose==2?.09f:0)*swing)*ry(pose==1?.36f*swing:0);
        w.unit(SHIRT,t,{0,.342f,0},{.381f,.384f,.27f},top,CHECK);
        w.unit(CYL,t,{0,.677f,-.01f},{.319f,.052f,.256f},collar);
        for(float f:{-1.f,1.f}){
            w.unit(BOX,t,{.137f*f,.615f,.198f},{.118f,.081f,.041f},collar,MATTE,ry(.36f*f)*rz(f*.47f));
        }
        bone(t,{0,.599f,.223f},{0,-.026f,.274f},.012f,0x612033);
        for(float y:{.10f,.29f,.47f})w.unit(PEBBLE,t,{.024f,y,.268f-y*.07f},{.016f,.016f,.014f},0xFCD4A4);
        for(float f:{-1.f,1.f})arm(t,f);
        M head=t*at({0,1.16f+.006f*sinf(time*2.1f),.015f})*euler(.045f*sinf(time*1.4f),
            pose==1?.33f:pose==7?-.103f:pose==5?.24f:pose==6?-.14f:.03f,pose==0?-.066f:pose==3?-.08f*swing:.0f);
        face(head);
        if(pose==1){
            V grip={.21f*swing,.21f+.13f*swing*swing,.55f};
            V tip={.57f*swing,-.668f+.42f*swing*swing,.84f};
            bone(t,grip,tip,.017f,0x566779);
            w.unit(BOX,t,tip,{.119f,.05f,.067f},0x35465A);
        }
        if(pose==2){
            w.unit(BOX,t,{0,.363f,.503f},{.248f,.085f,.092f},0x174D54,MATTE,rz(-.32f*swing));
            w.unit(BOX,t,{0,.365f,.581f},{.19f,.049f,.019f},0x8CF0D6,GLOW);
        }
        if(pose==7) {
            w.unit(CYL,head,{0,.506f,0},{.362f,.143f,.33f},ivory);
            for(int k=-1;k<=1;k++)
                w.unit(BALL,head,{k*.212f,.664f,.012f},{.236f,.207f-.035f*std::abs(k),.317f},ivory);
            w.unit(CYL,head,{0,.435f,0},{.365f,.035f,.342f},collar);
            V handle={-.41f,.35f+.09f*swing,.51f};
            V tip={-.91f,.306f+.086f*swing,1.274f};
            bone(t,handle,tip,.042f,0x845337);
            w.unit(BOX,t,tip,{.124f,.036f,.184f},0xBAC5BD,MATTE,ry(-.58f)*rx(-.14f*swing));
        }
        if(pose==5) {
            w.unit(CYL,t,{0,.504f+.125f*swing,.59f},{.385f,.032f,.32f},0xE0AD59);
            w.unit(BALL,t,{0,.582f+.125f*swing,.59f},{.20f,.115f,.187f},0xF6BE53);
        }
    }
};
}
void chicken(World& w,const M& m,int pose,float motion,float time){
    Rig rig{w,time,motion,pose};rig.build(m);
}
void cart(World& w,const M& m,int tint,float speed,float time){
    const unsigned colors[]={0x5CAC93,0xF3A54A,0x5493D3,0xC785CA};
    unsigned color=colors[tint%4];
    w.unit(BOX,m,{0,.295f,0},{.60f,.10f,.74f},0x3A4653);
    w.unit(BOX,m,{0,.438f,0},{.638f,.145f,.726f},color,FABRIC);
    w.unit(BOX,m,{0,.469f,0},{.65f,.027f,.732f},0xFFF1BE);
    w.unit(BOX,m,{0,.655f,-.526f},{.55f,.23f,.155f},color);
    for(float f:{-1.f,1.f}){
        for(float side:{-1.f,1.f}){
            M axis=m*at({side*.584f,.214f,.462f*f})*rz(PI*.5f);
            w.unit(CYL,axis,{0,0,0},{.21f,.11f,.21f},0x302A36);
            w.unit(CYL,axis,{0,-side*.113f,0},{.127f,.02f,.127f},0xEDE9C9);
            w.unit(BOX,axis,{0,-side*.137f,0},{.075f,.016f,.034f},color,MATTE,ry(speed));
        }
        w.unit(BALL,m,{f*.408f,.356f,.72f},{.086f,.064f,.039f},0xFFF6AB,GLOW);
        w.unit(BOX,m,{f*.412f,.336f,-.751f},{.086f,.048f,.028f},0xF7693B,GLOW);
    }
    if(tint==0)chicken(w,m*at({0,.034f,0})*scale({.87f,.87f,.87f}),2,.22f*sinf(time*3),time);
    else {
        w.unit(BALL,m,{0,.898f,0},{.36f,.442f,.312f},color,FABRIC);
        w.unit(BALL,m,{0,1.257f,.034f},{.438f,.413f,.426f},0xFFF1D0);
        for(float x:{-.17f,.17f})w.unit(PEBBLE,m,{x,1.24f,.42f},{.036f,.064f,.045f},0x341F29);
        w.unit(BALL,m,{0,1.445f,.06f},{.478f,.208f,.469f},color);
        w.unit(BILL,m,{0,1.175f,.419f},{.109f,.103f,.18f},0xEF9626);
    }
}
} // namespace yard
