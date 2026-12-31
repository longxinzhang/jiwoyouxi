// Emit indexed meshes + instance transforms from the exact rig rendered on device.
#include "Model.h"
#include <cstdio>
#include <cassert>
using namespace yard;
template<class T> void dump(const std::vector<T>& a) {
    uint32_t n=a.size();
    fwrite(&n,4,1,stdout);
    fwrite(a.data(),sizeof(T),n,stdout);
}
int main() {
    static_assert(sizeof(Part)==80 && sizeof(Vertex)==24);
    for(int k=0;k<COUNT;k++){
        auto m=buildMesh(k);
        assert(!m.vertices.empty() && m.indices.size()%3==0);
        for(auto i:m.indices)assert(i<m.vertices.size());
        for(auto v:m.vertices)assert(std::isfinite(v.n.length())&&v.n.length()>.98f);
        dump(m.vertices);dump(m.indices);
    }
    for(int p=0;p<=6;p++){
        World world; chicken(world,M{},p,0,0);
        for(auto& list:world.parts){
            for(auto& obj:list)for(float f:obj.matrix.a)assert(std::isfinite(f));
            dump(list);
        }
    }
}
