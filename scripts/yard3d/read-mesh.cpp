// Emit indexed meshes + instance transforms from the exact rig rendered on device.
#include "Model.h"
#include <cstdio>
#include <cassert>
#include <map>
using namespace yard;
template<class T> void dump(const std::vector<T>& a) {
    uint32_t n=a.size();
    fwrite(&n,4,1,stdout);
    fwrite(a.data(),sizeof(T),n,stdout);
}
int main() {
    static_assert(sizeof(Part)==80 && sizeof(Vertex)==24);
    int count=COUNT;fwrite(&count,4,1,stdout);
    for(int k=0;k<COUNT;k++){
        auto m=buildMesh(k);
        assert(m.vertices.size()<65535);
        assert(!m.vertices.empty() && m.indices.size()%3==0);
        for(auto i:m.indices)assert(i<m.vertices.size());
        for(auto v:m.vertices){
            assert(std::isfinite(v.p.length()));
            assert(std::isfinite(v.n.length())&&v.n.length()>.98f);
        }
        if(k==HEAD||k==PALM||k==PANTS||k==POCKET||k==CUFFARM){
            // A boundary edge here would mean a hole in a sculpted joint.
            std::map<std::pair<unsigned,unsigned>,int> edges;
            for(size_t i=0;i<m.indices.size();i+=3)for(int j=0;j<3;j++){
                unsigned a=m.indices[i+j],b=m.indices[i+(j+1)%3];
                edges[std::minmax(a,b)]++;
            }
            for(auto& edge:edges)if(edge.second!=2){
                V v=m.vertices[edge.first.first].p;
                fprintf(stderr,"shape %d: edge count %d at %g, %g, %g\n",k,edge.second,v.x,v.y,v.z);
                assert(edge.second==2);
            }
        }
        dump(m.vertices);dump(m.indices);
    }
    for(int p=0;p<=7;p++){
        for(float s:{-1.f,-.5f,.5f,1.f}){
            World moving;
            chicken(moving,M{},p,s,1.8f);
            if(p==2)for(int i=0;i<4;i++)cart(moving,M{},i,2,1.8f,s*.13f);
            for(auto& list:moving.parts)
                for(auto& obj:list)for(float f:obj.matrix.a)assert(std::isfinite(f));
        }
        World world; chicken(world,M{},p,0,0);
        for(auto& list:world.parts){
            for(auto& obj:list)for(float f:obj.matrix.a)assert(std::isfinite(f));
            dump(list);
        }
    }
}
