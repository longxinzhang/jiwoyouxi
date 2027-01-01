#pragma once
#include <algorithm>
#include <array>
#include <cmath>
#include <cstdint>
#include <vector>

namespace yard {
constexpr float PI=3.14159265359f;
struct V {
    float x=0,y=0,z=0;
    V operator+(V b) const {return {x+b.x,y+b.y,z+b.z};}
    V operator-(V b) const {return {x-b.x,y-b.y,z-b.z};}
    V operator*(float k) const {return {x*k,y*k,z*k};}
    float dot(V b) const {return x*b.x+y*b.y+z*b.z;}
    V cross(V b) const {return {y*b.z-z*b.y,z*b.x-x*b.z,x*b.y-y*b.x};}
    float length() const {return std::sqrt(dot(*this));}
    V unit() const {return (*this)*(1/std::max(length(),1.e-7f));}
};
struct M {
    float a[16] = {1,0,0,0, 0,1,0,0, 0,0,1,0, 0,0,0,1};
    M operator*(const M& b) const {
        M m;
        for(int i=0;i<16;i++) {
            int r=i%4,c=i-r;
            m.a[i]=a[r]*b.a[c]+a[r+4]*b.a[c+1]+a[r+8]*b.a[c+2]+a[r+12]*b.a[c+3];
        }
        return m;
    }
    static M frame(V x,V y,V z,V p={}) {
        return {{x.x,x.y,x.z,0, y.x,y.y,y.z,0, z.x,z.y,z.z,0, p.x,p.y,p.z,1}};
    }
};
inline M at(V v) {return M::frame({1,0,0},{0,1,0},{0,0,1},v);}
inline M scale(V s) {return M::frame({s.x,0,0},{0,s.y,0},{0,0,s.z});}
inline M rx(float t) {float c=cosf(t),s=sinf(t);return M::frame({1,0,0},{0,c,s},{0,-s,c});}
inline M ry(float t) {float c=cosf(t),s=sinf(t);return M::frame({c,0,-s},{0,1,0},{s,0,c});}
inline M rz(float t) {float c=cosf(t),s=sinf(t);return M::frame({c,s,0},{-s,c,0},{0,0,1});}
inline M euler(float yaw,float pitch=0,float roll=0) {return ry(yaw)*rx(pitch)*rz(roll);}
inline M link(V start,V end,float radius) {
    V d=end-start,u=d.unit();
    V x=(std::abs(u.z)<.95f?V{0,0,1}:V{1,0,0}).cross(u).unit();
    return M::frame(x*radius,d*.5f,x.cross(u)*radius,(start+end)*.5f);
}
inline M camera(V eye,V aim,float fov,float aspect) {
    const float near=.29f,far=170.f;
    V z=(eye-aim).unit(),x=V{0,1,0}.cross(z).unit(),y=z.cross(x);
    M view={{x.x,y.x,z.x,0,x.y,y.y,z.y,0,x.z,y.z,z.z,0,-x.dot(eye),-y.dot(eye),-z.dot(eye),1}};
    if(fov<0) {
        const float k=-2/fov;
        M ortho={{k/aspect,0,0,0,0,k,0,0,0,0,-2/(far-near),0,0,0,-(far+near)/(far-near),1}};
        return ortho*view;
    }
    float s=1/tanf(fov*.5f);
    M p={{s/aspect,0,0,0,0,s,0,0,0,0,(near+far)/(near-far),-1,0,0,2*near*far/(near-far),0}};
    return p*view;
}

struct Vertex { V p,n; };
struct Mesh {
    std::vector<Vertex> vertices;
    std::vector<uint16_t> indices;
    void patch(int nx,int ny,int start) {
        for(int y=0;y<ny;++y)for(int x=0;x<nx;++x){
            uint16_t a=start+y*(nx+1)+x,b=a+1,c=a+nx+1,d=c+1;
            indices.insert(indices.end(),{a,c,b,b,c,d});
        }
    }
};
enum Shape { BALL, BOX, CYL, CONE, TORUS, PEBBLE, EYE, BILL, FEATHER, SHIRT, SHADE, GLASS, HEAD, PALM, PANTS, SOLE, SNEAKER,
    BROW, BEAK, BEAKLINE, MANDIBLE, SLEEVE, POCKET, CUFFARM, LAPEL, HULL, COUNT };
enum Finish { MATTE, CHECK, FABRIC, GLOW, GRASS, WOOD, ROAD, TILE, SKY, HANDLE, PORCELAIN, STITCH, COTTON, STUDIO, LEATHER, WATER, SEAM };
inline Mesh ellipsoid(int slices,int stacks,float start=-PI*.5f,float end=PI*.5f) {
    Mesh m;
    for(int y=0;y<=stacks;y++) {
        const float v=start+(end-start)*float(y)/stacks;
        for(int x=0;x<=slices;x++){
            const float u=2*PI*x/slices;
            V p={cosf(u)*cosf(v),sinf(v),sinf(u)*cosf(v)};
            m.vertices.push_back({p,p});
        }
    }
    m.patch(slices,stacks,0);return m;
}
// Rounded corners use actual bevel geometry, so specular highlights follow the contour.
inline Mesh roundedBox() {
    Mesh m;
    const float steps[]={-1.f,-.86f,-.74f,.74f,.86f,1.f};
    for(int i=0;i<6;i++) {
        V z=i<2?V{1,0,0}:i<4?V{0,1,0}:V{0,0,1};
        if(i%2)z=z*(-1);
        V x=i<2?V{0,0,1}:V{1,0,0},y=x.cross(z);
        int first=m.vertices.size();
        for(float b:steps)for(float a:steps) {
            V p=z+x*a+y*b;
            V q=z*.74f+x*std::clamp(a,-.74f,.74f)+y*std::clamp(b,-.74f,.74f);
            V n=(p-q).unit();
            m.vertices.push_back({q+n*.26f,n});
        }
        m.patch(5,5,first);
    }
    return m;
}
inline Mesh lathe(int type) {
    const int n=24;
    Mesh m;
    const float shirtR[]={0,.92f,1,1,.92f,.86f,.79f,.59f,0};
    const float h[]={-1,-1,-.95f,-.86f,-.1f,.48f,.8f,1,1};
    const float cylR[]={0,.94f,1,1,1,1,1,.94f,0};
    for(int j=0;j<9;j++)for(int i=0;i<=n;i++){
        float a=2*PI*i/n,c=cosf(a),s=sinf(a);
        float r=type==SHIRT?shirtR[j]:cylR[j];
        if(type==CONE)r*=.02f+.49f*(1-h[j]);
        float slope=type==CONE?.49f:type==SHIRT?.15f:0.f;
        V normal=j<2?V{0,-1,0}:j>=7?V{0,1,0}:V{c,slope,s}.unit();
        m.vertices.push_back({{r*c,h[j],r*s},normal});
    }
    m.patch(n,8,0);return m;
}
Mesh sculptMesh(int kind);
inline Mesh buildMesh(int shape) {
    if(shape>=HEAD||shape==SHIRT)return sculptMesh(shape);
    if(shape==BOX)return roundedBox();
    if(shape==CYL||shape==CONE)return lathe(shape);
    if(shape==EYE)return ellipsoid(24,10,-PI*.5f,.015f);
    if(shape==PEBBLE)return ellipsoid(10,7);
    if(shape==BALL||shape==GLASS)return ellipsoid(26,18);
    if(shape==SHADE){
        Mesh m;
        m.vertices={{{-1,0,-1},{0,1,0}},{{1,0,-1},{0,1,0}},{{-1,0,1},{0,1,0}},{{1,0,1},{0,1,0}}};
        m.patch(1,1,0);return m;
    }
    Mesh m;
    if(shape==TORUS){
        for(int j=0;j<=8;j++)for(int i=0;i<=36;i++){
            float a=2*PI*i/36,b=2*PI*j/8;
            V radial={cosf(a),0,sinf(a)};
            V normal=radial*cosf(b)+V{0,sinf(b),0};
            m.vertices.push_back({radial*.88f+normal*.12f,normal});
        }
        m.patch(36,8,0);return m;
    }
    // Swept, curved, tapered cross sections for the beak and the two head tufts.
    for(int j=0;j<=16;j++)for(int i=0;i<=16;i++){
        float t=float(j)/16,a=float(i)*2*PI/16;
        float w=std::sqrt(std::max(.0001f,1-t*t)),c=cosf(a),s=sinf(a);
        V pos,n;
        if(shape==BILL) {
            float r=1-t*.93f;
            pos={c*r,s*r*.65f+.48f*sinf(t*PI)-.45f*t,t};
            n=V{c,1.5f*s,1.f-1.5f*s*(1.5f*cosf(t*PI)-.45f)}.unit();
        } else {
            pos={t,w*c+.74f*sinf(t*2.6f),w*s};
            n=V{.5f*t-.24f*c*cosf(t*2.6f),w*c,w*s}.unit();
        }
        m.vertices.push_back({pos,n});
    }
    m.patch(16,16,0);return m;
}
struct Part { M matrix; float red,green,blue,finish; };
struct World {
    std::array<std::vector<Part>,COUNT> parts;
    void clear(){for(auto &v:parts)v.clear();}
    void put(int k,const M& m,uint32_t color,int style=MATTE){
        parts[k].push_back({m,((color>>16)&255)/255.f,((color>>8)&255)/255.f,(color&255)/255.f,float(style)});
    }
    void unit(int k,const M& root,V center,V r,uint32_t c,int style=MATTE,M rot={}){
        put(k,root*at(center)*rot*scale(r),c,style);
    }
};
} // namespace yard
