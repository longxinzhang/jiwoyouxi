#include "Model.h"
#include "Sculpt.h"

namespace yard {
namespace {
constexpr unsigned ivory=0xFFF9F7, cheek=0xF19C98, pupil=0x251611;
constexpr unsigned pants=0xC88D57, top=0xBC3955, collar=0x93283F;

struct Rig {
    World& w;
    float time;
    float swing;
    int pose;
    void bone(M frame,V a,V b,float r,unsigned c,int finish=MATTE) {
        w.put(CYL,frame*link(a,b,r),c,finish);
        for (V p:{a,b}) w.unit(PEBBLE,frame,p,{r,r,r},c,finish);
    }
    void face(M h){
        w.put(HEAD,h,ivory,PORCELAIN);
        const float blink=std::fmod(time+.67f,4.5f);
        const float open=std::max(.038f,std::min(1.f,std::abs(blink-2.7f)*12.f));
        for(float side:{-1.f,1.f}) {
            M e=h*at({side*.163f,.023f,.456f})*ry(side*.31f)*rz(-.04f*side);
            w.unit(EYE,e,{0,0,.002f},{.185f,.127f*open,.046f},0x301A15);
            w.unit(EYE,e,{0,-.007f*open,.019f},{.163f,.102f*open,.038f},0xE7A02A);
            w.unit(EYE,e,{-.018f*side,0,.041f},{.087f,.102f*open,.027f},pupil);
            w.unit(BALL,e,{-.031f,-.043f*open,.064f},{.019f,.019f*open,.008f},0xFFEFD9,GLOW);
            bone(e,{-.175f,0,.026f},{.176f,0,.026f},.01f,0x2A1814);
            w.unit(BALL,h,{side*.317f,-.137f,.369f},{.089f,.03f,.014f},
                cheek,MATTE,ry(side*.627f)*rx(.27f));
            w.unit(BROW,h,{.174f*side,side<0?.162f:.149f,.435f},
                {.937f,side<0?1.f:-.834f,1},0xC5ACA4,MATTE,ry(side*.34f)*rz(side<0?.16f:-.27f));
            V zig[5]={{.486f,-.108f,.127f},{.48f,-.222f,.081f},{.404f,-.149f,.283f},
                {.406f,-.276f,.177f},{.338f,-.238f,.304f}};
            for(auto& p:zig)p.x*=side;
            for(int i=0;i<4;i++)bone(h,zig[i],zig[i+1],.0158f,0x351F23);
        }
        M beak=h*at({0,-.169f,.447f})*rx(.045f);
        w.put(BEAK,beak,0xED9A21);
        w.put(MANDIBLE,beak,0xDA7621);
        w.put(BEAKLINE,beak*at({0,-.003f,.005f}),0x452112);
    }
    void boot(M root,float f){
        M leg=root*at({f*.18f,.751f,0})*rx(pose==2?-1.19f:pose==4?.57f*f*swing:0);
        if(pose==2||pose==4)bone(leg,{0,0,0},{0,-.31f,0},.164f,pants,COTTON);
        M calf=leg*at({0,-.31f,-.014f})*rx(pose==2?.86f:pose==4?.28f*std::max(0.f,f*swing):0);
        if(pose==2||pose==4)w.unit(CYL,calf,{0,-.145f,0},{.166f,.167f,.173f},pants,COTTON);
        w.unit(CYL,calf,{0,-.278f,0},{.177f,.019f,.186f},0x5C372B);
        M shoe=calf*at({0,-.344f,.038f})*ry(f*.146f);
        w.put(SOLE,shoe,0x3A292A,LEATHER);
        w.put(SNEAKER,shoe,0xFFFAF4,PORCELAIN);
    }
    void arm(M t,float f){
        V upper={.291f*f,.563f,.012f},elbow={.442f*f,.318f,.064f},hand={.324f*f,.152f,.211f};
        switch(pose){
            case 0:
                if(f>0){elbow={.467f,.29f,.273f};hand={.098f,.512f,.419f};}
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
        if(pose==0&&f<0){
            w.put(POCKET,t,top,STITCH);
            w.put(CYL,t*link({-.34f,.03f,.152f},{-.325f,.005f,.166f},.113f),collar);
            return;
        }
        if(pose==0){
            w.put(CUFFARM,t,top,STITCH);
            w.put(CYL,t*link({.263f,.393f,.35f},{.233f,.415f,.373f},.137f),0x672033);
            w.put(PALM,t*at({.124f,.511f,.402f})*rz(.03f),ivory,PORCELAIN);
            return;
        }
        if(pose==2){
            w.unit(SLEEVE,t,{0,.268f,.01f},{f,.54f,1.36f},top,STITCH);
            elbow={f*.445f,.332f,.373f};
            bone(t,elbow,hand,.111f,top,CHECK);
        }else{
            bone(t,upper,elbow,.119f,top,CHECK);
            V mid=elbow+(hand-elbow)*.705f;
            bone(t,elbow,mid,.122f,top,CHECK);
            w.put(CYL,t*link(mid-(hand-mid)*.22f,mid+(hand-mid)*.27f,.129f),collar);
        }
        w.unit(BALL,t,hand,{.122f,.114f,.131f},ivory,PORCELAIN);
        w.unit(BALL,t,hand+V{-.064f*f,.066f,.04f},{.059f,.067f,.077f},ivory,PORCELAIN);
    }
    void build(const M& root){
        M base=root*at({0,.753f,0});
        if(pose!=2&&pose!=4)w.put(PANTS,base,pants,COTTON);
        else w.unit(BALL,base,{0,.011f,0},{.337f,.166f,.241f},pants,COTTON);
        for(float f:{-1.f,1.f})boot(root,f);
        M t=base*rz((pose==3?.144f:pose==2?.113f:0)*swing)*ry(pose==1?.36f*swing:0);
        w.unit(SHIRT,t,{0,.304f,0},{.397f,.396f,.318f},top,CHECK);
        w.unit(CYL,t,{0,.68f,-.004f},{.308f,.054f,.292f},collar);
        w.unit(CYL,t,{0,.64f,-.006f},{.315f,.022f,.298f},0x53202D);
        for(float f:{-1.f,1.f}){
            w.unit(LAPEL,t,{.124f*f,.592f,.254f},{1.22f,1.16f,1.f},collar,MATTE,ry(.461f*f)*rz(-f*.35f));
            // Follow the curved hem so stitch ends never emerge as floating dots.
            for(int j=0;j<4;j++){
                auto stitch=[f](int i,float sign){
                    float a=.61f+.127f*i;
                    return V{f*.389f*sinf(a),.079f+.009f*i,.004f+sign*.326f*cosf(a)};
                };
                bone(t,stitch(j,1),stitch(j+1,1),.0094f,0x64182D);
                if(f<0)bone(t,stitch(j,-1),stitch(j+1,-1),.009f,0x622837);
            }
            bone(t,{0,.103f,.34f},{f*.056f,-.069f,.324f},.011f,0x601D30);
        }
        bone(t,{0,.582f,.296f},{0,.414f,.329f},.014f,0x602133);
        bone(t,{0,.414f,.329f},{0,.103f,.336f},.014f,0x602133);
        for(float f:{-1.f,1.f})arm(t,f);
        M head=t*at({0,1.126f+.007f*sinf(time*2.1f),.012f})*euler(.029f*sinf(time*1.4f),
            pose==1?.33f:pose==7?-.11f:pose==5?.24f:pose==6?-.14f:.03f,pose==0?-.079f:pose==3?-.08f*swing:.0f);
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
void cart(World& w,const M& m,int tint,float speed,float time,float lean){
    const unsigned colors[]={0x218D78,0xDE7835,0x4386DC,0x9C5FCB};
    unsigned color=colors[tint%4];
    constexpr unsigned cream=0xFFF3C3,iron=0x282633,silver=0xC3CED5;
    w.unit(HULL,m,{0,.267f,0},{.72f,.125f,.881f},iron,LEATHER);
    w.unit(HULL,m,{0,.397f,.011f},{.727f,.165f,.885f},color,LEATHER);
    w.unit(HULL,m,{0,.429f,.011f},{.736f,.025f,.89f},cream);
    w.unit(HULL,m,{0,.535f,.046f},{.659f,.147f,.742f},color,FABRIC);
    w.unit(HULL,m,{0,.612f,.071f},{.474f,.137f,.539f},0x783D27,LEATHER);
    w.unit(HULL,m,{0,.733f,-.367f},{.459f,.255f,.179f},0x733D32,LEATHER,rx(-.19f));
    // A hinged twin-strut wing, stitched bumper, rear placard and twin exhausts.
    w.unit(BOX,m,{0,.821f,-.834f},{.701f,.046f,.159f},color,LEATHER,rx(.14f));
    w.unit(BOX,m,{0,.865f,-.842f},{.696f,.009f,.027f},cream,MATTE,rx(.14f));
    w.unit(BOX,m,{0,.406f,-.889f},{.185f,.095f,.023f},cream);
    // Rear race numbers read from the chase camera, looking along +Z.
    const unsigned mask[]={6,91,79,102};
    for(int i=0;i<7;i++){
        if(!(mask[tint]&(1u<<i)))continue;
        const float x[]={0,-1,-1,0,1,1,0},y[]={1,.5f,-.5f,-1,-.5f,.5f,0};
        V size=x[i]==0?V{.048f,.012f,.008f}:V{.012f,.034f,.008f};
        w.unit(BOX,m,{x[i]*.047f+(tint==0?.047f:0),.407f+y[i]*.066f,-.916f},size,0x424648);
    }
    for(float f:{-1.f,1.f}){
        w.unit(BOX,m,{f*.675f,.821f,-.842f},{.029f,.097f,.172f},cream,MATTE,rx(.15f));
        w.unit(BOX,m,{f*.363f,.643f,-.715f},{.042f,.196f,.068f},iron,MATTE,rx(-.38f));
        w.unit(BOX,m,{f*.543f,.311f,-.757f},{.116f,.052f,.104f},iron);
        M pipe=m*at({f*.435f,.228f,-.848f})*rx(PI*.5f);
        w.unit(CYL,pipe,{0,0,0},{.085f,.146f,.085f},silver,LEATHER);
        w.unit(CYL,pipe,{0,-.145f,0},{.068f,.012f,.068f},0x16182A);
        w.unit(BALL,m,{f*.421f,.453f,.819f},{.12f,.085f,.073f},0xFFF6C4,GLOW);
        w.unit(BOX,m,{f*.40f,.436f,-.829f},{.147f,.074f,.071f},0x662C34);
        w.unit(BOX,m,{f*.402f,.438f,-.894f},{.105f,.041f,.027f},0xFF483C,GLOW);
        w.unit(BOX,m,{f*.413f,.447f,-.922f},{.07f,.011f,.006f},0xFFD59C,GLOW);
        for(float side:{-1.f,1.f}){
            M axis=m*at({side*.674f,.25f,.52f*f})*rz(PI*.5f)*ry(speed);
            w.unit(CYL,axis,{0,0,0},{.248f,.137f,.248f},0x252231,LEATHER);
            w.unit(CYL,axis,{0,-side*.126f,0},{.228f,.022f,.228f},0x342E3C);
            w.unit(CYL,axis,{0,-side*.15f,0},{.152f,.016f,.152f},cream,LEATHER);
            w.unit(CYL,axis,{0,-side*.172f,0},{.087f,.018f,.087f},color,LEATHER);
            for(int k=0;k<3;k++){
                w.unit(BOX,axis,{0,-side*.176f,0},{.134f,.013f,.018f},color,MATTE,ry(k*PI/3));
            }
            w.unit(CYL,axis,{0,-side*.191f,0},{.049f,.016f,.049f},0xFFC152);
        }
    }
    if(tint==0)chicken(w,m*at({0,.166f,0})*scale({.875f,.875f,.875f}),2,
        std::clamp(lean*4.6f+.105f*sinf(time*3),-.94f,.94f),time);
    else {
        w.unit(BALL,m,{0,.898f,0},{.36f,.442f,.312f},color,FABRIC);
        w.unit(BALL,m,{0,1.257f,.034f},{.438f,.413f,.426f},0xFFF1D0);
        for(float x:{-.17f,.17f})w.unit(PEBBLE,m,{x,1.24f,.42f},{.036f,.064f,.045f},0x341F29);
        w.unit(BALL,m,{0,1.445f,.06f},{.478f,.208f,.469f},color);
        w.unit(BILL,m,{0,1.175f,.419f},{.109f,.103f,.18f},0xEF9626);
    }
}
} // namespace yard
