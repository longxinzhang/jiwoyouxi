#pragma once
#include "Geometry.h"

namespace yard {
namespace sculpt {
float join(float a,float b,float width) {
    const float t=std::max(0.f,width-std::abs(a-b))/width;
    return std::min(a,b)-t*t*width*.25f;
}
float tube(V p,V a,V b,float r0,float r1) {
    const V v=b-a;
    const float s=std::clamp((p-a).dot(v)/v.dot(v),0.f,1.f);
    return (p-a-v*s).length()-(r0+(r1-r0)*s);
}
float oval(V p,V r) {
    return (V{p.x/r.x,p.y/r.y,p.z/r.z}.length()-1.f)*std::min({r.x,r.y,r.z});
}

// Surface nets share one vertex per straddling cell. The joint between tuft
// and head or finger and palm has a single skin with a continuous normal.
template<class Field>
Mesh skin(V corner,int nx,int ny,int nz,float step,Field field) {
    const int plane=nx*ny;
    const int stride[]={1,nx,plane};
    const int cell[]={0,1,nx,nx+1,plane,plane+1,plane+nx,plane+nx+1};
    Mesh m;
    std::vector<float> values(plane*nz);
    std::vector<uint16_t> ids(plane*nz);
    auto point=[=](int i){
        return corner+V{float(i%nx),float(i/nx%ny),float(i/plane)}*step;
    };
    for(int i=0;i<plane*nz;i++)values[i]=field(point(i));
    const float h=step*.55f;
    const V x={h,0,0},y={0,h,0},z={0,0,h};
    for(int k=0;k<nz-1;k++)for(int j=0;j<ny-1;j++)for(int i=0;i<nx-1;i++){
        const int n=i+j*nx+k*plane;
        int mask=0;
        for(int c=0;c<8;c++)if(values[n+cell[c]]<0)mask|=1<<c;
        if(mask==0||mask==255)continue;
        V sum;
        int count=0;
        for(int c=0;c<7;c++)for(int d=0;d<3;d++){
            if((c>>d)&1)continue;
            const int u=n+cell[c],v=u+stride[d];
            const float a=values[u],b=values[v];
            if((a<0)==(b<0))continue;
            sum=sum+point(u)+(point(v)-point(u))*(a/(a-b));count++;
        }
        const V p=sum*(1.f/count);
        V normal={field(p+x)-field(p-x),field(p+y)-field(p-y),field(p+z)-field(p-z)};
        ids[n]=static_cast<uint16_t>(m.vertices.size());
        m.vertices.push_back({p,normal.unit()});
        if(i==0||j==0||k==0)continue;
        for(int d=0;d<3;d++){
            if((values[n]<0)==(values[n+stride[d]]<0))continue;
            int a=stride[(d+1)%3],b=stride[(d+2)%3];
            if(values[n]>=0)std::swap(a,b);
            m.indices.insert(m.indices.end(),{ids[n],ids[n-a],ids[n-b],ids[n-a],ids[n-a-b],ids[n-b]});
        }
    }
    return m;
}
Mesh head(){
    return skin({-.60f,-.576f,-.551f},49,51,46,.025f,[](V p){
        float r=oval(p,{.509f-.036f*p.y,.51f,.485f});
        if(p.y<.21f)return r;
        // Two curved tufts combed to one side; soft roots, rounded tips.
        V a=p;a.z*=.79f;
        float tuft=tube(a,{.006f,.421f,0},{.214f,.506f,.013f},.087f,.057f);
        tuft=join(tuft,tube(a,{.212f,.503f,.014f},{.341f,.56f,.072f},.057f,.053f),.033f);
        float flick=tube(a,{.222f,.332f,.018f},{.386f,.385f,.043f},.087f,.069f);
        flick=join(flick,tube(a,{.382f,.384f,.043f},{.48f,.32f,.069f},.068f,.049f),.032f);
        return join(join(r,tuft,.067f),flick,.067f);
    });
}
Mesh hand(){
    return skin({-.376f,-.22f,-.153f},51,41,25,.014f,[](V p){
        float palm=oval(p,{.172f,.16f,.097f});
        float finger=tube(p,{-.048f,.048f,.016f},{-.286f,.121f,.023f},.069f,.045f);
        float thumb=tube(p,{.066f,.033f,-.01f},{.082f,.181f,.004f},.074f,.057f);
        return join(join(palm,finger,.031f),thumb,.038f);
    });
}
Mesh trousers(){
    return skin({-.414f,-.666f,-.298f},48,51,34,.018f,[](V p){
        float t=std::clamp(-p.y/.6f,0.f,1.f);
        float r=.177f-.014f*t+.008f*t*t;
        V q={std::abs(p.x)-.18f,p.y,p.z+.015f*t};
        const float leg=std::max(std::hypot(q.x,q.z*.969f)-r,std::max(-.588f-p.y,p.y-.064f));
        return join(leg,oval(p-V{0,.016f,0},{.338f,.158f,.231f}),.053f);
    });
}

// Loft closed, horizontal rings. Section normals come from the neighbouring
// rings, including the taper at the instep and the turned-up shirt opening.
struct Band {float y,w,d,z;};
template<class Sweep>
Mesh loft(int n,int levels,Sweep path){
    Mesh m;
    for(int j=0;j<levels;j++)for(int i=0;i<=n;i++){
        const float a=2*PI*i/n;
        const V across=path(j,a+.01f)-path(j,a-.01f);
        const V rise=path(std::min(j+1,levels-1),a)-path(std::max(j-1,0),a);
        V normal=rise.cross(across).unit();
        if(normal.length()<.8f)normal={0,j==0?-1.f:1.f,0};
        m.vertices.push_back({path(j,a),normal});
    }
    m.patch(n,levels-1,0);
    return m;
}
Mesh shoe(bool rubber){
    const Band upper[]={{-.048f,0,0,0},{-.048f,.166f,.224f,.021f},{-.037f,.172f,.225f,.022f},
        {.015f,.171f,.219f,.019f},{.047f,.168f,.204f,.006f},{.066f,.158f,.164f,-.022f},
        {.081f,.153f,.15f,-.034f},{.088f,0,0,-.032f}};
    const Band sole[]={{-.096f,0,0,0},{-.096f,.152f,.21f,.023f},{-.089f,.174f,.229f,.022f},
        {-.055f,.175f,.23f,.022f},{-.047f,.169f,.226f,.022f},{-.047f,0,0,.022f}};
    return loft(32,rubber?6:8,[&](int j,float a){
        Band b=rubber?sole[j]:upper[j];
        auto round=[](float v){return copysignf(powf(fabsf(v),.77f),v);};
        return V{round(cosf(a))*b.w,b.y,b.z+b.d*round(sinf(a))};
    });
}
Mesh jacket(){
    const Band profile[]={{-1,0,0,0},{-1,.967f,.974f,0},{-.986f,1.f,.99f,0},{-.905f,1,1,0},
        {-.34f,.961f,1,.022f},{.35f,.912f,.955f,.04f},{.65f,.887f,.872f,.02f},
        {.82f,.777f,.771f,0},{.98f,.644f,.627f,0},{1,0,0,0}};
    return loft(64,10,[&](int j,float a){
        Band b=profile[j];
        const float split=std::max(0.f,1-std::abs(cosf(a))*7.1f);
        float y=b.y;
        if(j<=3&&sinf(a)>0)y+=.442f*split-.047f*cosf(2*a);
        return V{cosf(a)*b.w,y,b.z+sinf(a)*b.d};
    });
}
Mesh brow(){
    return loft(12,22,[](int j,float a){
        const float s=(j-10.5f)/10.5f;
        const float r=sqrtf(std::max(0.f,1.f-std::pow(std::abs(s),10.f)));
        return V{.141f*s,.047f*(1-s*s)+.031f*r*cosf(a),-.021f*s*s-.027f*r*sinf(a)};
    });
}
Mesh mouth(int kind){
    // The two halves meet along a curved, dark seam, including in profile.
    return loft(24,19,[=](int j,float a){
        a=-a;
        float t=j/18.f;
        const float length=kind==MANDIBLE?.156f:.186f;
        const float width=(kind==BEAKLINE?.096f:.094f)*(kind==MANDIBLE?1-t:sqrtf(1-t*t));
        const float arc=.018f*sinf(t*PI);
        const float top=.127f*(1-t*t);
        const float base=.021f*(1-t);
        float y=-.011f+arc-.006f*t;
        if(kind==BEAK) y+=sinf(a)>0?top*sinf(a):base*sinf(a);
        else if(kind==MANDIBLE)y-=(.084f*sqrtf(1-t))*std::max(.0f,-sinf(a))+.007f+.067f*t;
        else y+=.011f*sinf(a);
        return V{width*cosf(a),y,length*t};
    });
}

// A single curved sleeve wraps around the elbow. The two sides use mirrored
// local frames, keeping the plaid continuous across the bend.
Mesh pocket(){
    // A bent, tucked sleeve. Crop the wrist against the cuff plane.
    return skin({-.647f,-.135f,-.157f},36,53,31,.016f,[](V p){
        V a={-.275f,.509f,.008f},b={-.436f,.263f,.028f},c={-.436f,.195f,.068f};
        V end={-.332f,.018f,.159f};
        const float arm=tube(p,a,b,.128f,.121f);
        float sleeve=join(tube(p,b,c,.121f,.122f),tube(p,c,end,.122f,.114f),.028f);
        return -join(-join(arm,sleeve,.032f),-(p-end).dot((end-c).unit()),.021f);
    });
}
Mesh cuffArm(){
    return skin({.076f,.106f,-.144f},36,39,41,.016f,[](V p){
        V a={.269f,.503f,.011f},b={.433f,.289f,.207f},c={.411f,.285f,.253f};
        V end={.244f,.407f,.366f};
        float arm=tube(p,a,b,.132f,.117f);
        float lower=join(tube(p,b,c,.12f,.125f),tube(p,c,end,.125f,.133f),.027f);
        return -join(-join(arm,lower,.044f),-(p-end).dot((end-c).unit()),.021f);
    });
}
Mesh hull(){
    const Band profile[]={{-1,0,0,0},{-.99f,.632f,.754f,0},{-.83f,.878f,.96f,0},
        {-.57f,.963f,.984f,0},{-.12f,1,1,0},{.34f,.984f,.986f,0},{.69f,.934f,.951f,0},
        {.902f,.824f,.873f,0},{.98f,.61f,.647f,0},{1,0,0,0}};
    return loft(36,10,[&](int j,float angle){
        auto corner=[](float f){return copysignf(powf(fabsf(f),.665f),f);};
        const Band b=profile[j];
        const float z=b.d*corner(sinf(angle));
        return V{b.w*corner(cosf(angle))*(1-.048f*z),b.y,z};
    });
}
Mesh lapel(){
    const Band b[]={{-.102f,0,0,0},{-.097f,.024f,.019f,.028f},{-.074f,.052f,.029f,.025f},
      {.03f,.124f,.03f,0},{.071f,.12f,.029f,-.013f},{.081f,0,0,0}};
    return loft(16,6,[&](int j,float a){
        return V{b[j].w*cosf(a),b[j].y,b[j].z+b[j].d*sinf(a)};
    });
}
Mesh sleeve(){
    return loft(24,25,[](int j,float angle){
        const float t=j/24.f;
        const float bend=std::sin(PI*t);
        V center={.326f+.131f*t+.073f*bend,.577f-.448f*t,.018f+.27f*t*t};
        V dir=V{.131f+.073f*PI*cosf(t*PI),-.448f,.54f*t}.unit();
        V side=V{0,0,1}.cross(dir).unit();
        const V front=dir.cross(side);
        const float radius=(.119f+.012f*bend)*std::min({1.f,std::sqrt(t*13.f),std::sqrt((1-t)*18.f)});
        return center+(side*cosf(angle)-front*sinf(angle))*radius;
    });
}
} // namespace sculpt

Mesh sculptMesh(int kind){
    switch(kind){
        case HEAD:{static const auto mesh=sculpt::head();return mesh;}
        case PALM:{static const auto mesh=sculpt::hand();return mesh;}
        case PANTS:{static const auto mesh=sculpt::trousers();return mesh;}
        case SOLE:return sculpt::shoe(true);
        case SNEAKER:return sculpt::shoe(false);
        case SHIRT:return sculpt::jacket();
        case BROW:return sculpt::brow();
        case SLEEVE:return sculpt::sleeve();
        case CUFFARM:{static const auto mesh=sculpt::cuffArm();return mesh;}
        case POCKET:{static const auto mesh=sculpt::pocket();return mesh;}
        case LAPEL:return sculpt::lapel();
        case HULL:return sculpt::hull();
        default:return sculpt::mouth(kind);
    }
}
} // namespace yard
