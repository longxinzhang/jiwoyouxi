#include "Renderer.h"
#include <ace/xcomponent/native_interface_xcomponent.h>
#include <napi/native_api.h>
#include <condition_variable>
#include <mutex>
#include <thread>
#include <memory>
#include <unordered_map>
#include <atomic>

// Game logic runs on ArkTS. The worker exclusively owns its EGL context.
// One pending command buffer bounds memory and latency even during resizes.
namespace {
class Surface {
    std::thread worker;
    std::mutex gate;
    std::condition_variable signal;
    std::vector<float> pending;
    bool dying=false;
    bool ready=false;
    int resizeFrames=0;
    std::atomic<int> state{0};
    void run(void* window) {
        yard::Renderer renderer;
        if (!renderer.open(window)) {state=-1;return;}
        std::vector<float> frame;
        for(;;) {
            std::unique_lock<std::mutex> lock(gate);
            signal.wait(lock,[this]{return dying||ready||resizeFrames;});
            if(dying)break;
            if(ready){ready=false;frame.swap(pending);}
            if(resizeFrames>0)--resizeFrames;
            lock.unlock();
            if(frame.empty())continue;
            if (!renderer.render(frame)){state=-1;break;}
            state=1;
        }
    }
public:
    explicit Surface(void* window) {worker=std::thread(&Surface::run,this,window);}
    ~Surface(){
        {std::lock_guard<std::mutex> lock(gate);dying=true;}
        signal.notify_one();
        if(worker.joinable())worker.join();
    }
    void resize(){
        // The new window dimensions may become available only after one buffer swap.
        // Refresh the retained world even when gameplay is currently paused.
        {std::lock_guard<std::mutex> lock(gate);resizeFrames=2;}
        signal.notify_one();
    }
    int submit(const float* data,size_t count) {
        bool skipped=false;
        {std::lock_guard<std::mutex> lock(gate);skipped=ready;pending.assign(data,data+count);ready=true;}
        signal.notify_one();
        const int current=state.load();
        return current==1 && skipped?2:current;
    }
};
using Component=OH_NativeXComponent;
std::mutex guard;
std::unordered_map<Component*,std::unique_ptr<Surface>> surfaces;
void created(Component* c,void* window){
    std::lock_guard<std::mutex> lock(guard);
    surfaces.erase(c);
    if(window)surfaces[c]=std::make_unique<Surface>(window);
}
void destroyed(Component* c,void*) {
    std::unique_ptr<Surface> stopped;
    {std::lock_guard<std::mutex> lock(guard);
        auto it=surfaces.find(c);
        if(it!=surfaces.end()){stopped=std::move(it->second);surfaces.erase(it);}
    }
}
void changed(Component* c,void*) {
    std::lock_guard<std::mutex> lock(guard);
    const auto it=surfaces.find(c);
    if(it!=surfaces.end())it->second->resize();
}
void noop(Component*,void*){}
OH_NativeXComponent_Callback hooks={created,changed,destroyed,noop};
napi_value submit(napi_env env,napi_callback_info info){
    size_t n=1; napi_value args[1]={},result=nullptr;
    void* self=nullptr;
    napi_get_cb_info(env,info,&n,args,nullptr,&self);
    void* raw=nullptr;size_t length=0;
    int status=-1;
    if(n==1 && napi_get_arraybuffer_info(env,args[0],&raw,&length)==napi_ok && raw && length==12288*sizeof(float)){
        length/=sizeof(float);
        const float *data=static_cast<const float*>(raw);
        if(std::isfinite(data[11]) && data[11]>=12 && data[11]<=length && std::fmod(data[11],12.f)==0){
            const auto used=static_cast<size_t>(data[11]);
            std::lock_guard<std::mutex> lock(guard);
            status=0;
            auto it=surfaces.find(static_cast<Component*>(self));
            if(it!=surfaces.end())status=it->second->submit(data,used);
        }
    }
    napi_create_int32(env,status,&result);
    return result;
}
napi_value setup(napi_env env,napi_value exports) {
    Component* c=nullptr;
    napi_value value=nullptr;
    if (napi_get_named_property(env,exports,OH_NATIVE_XCOMPONENT_OBJ,&value)!=napi_ok ||
        napi_unwrap(env,value,reinterpret_cast<void**>(&c))!=napi_ok||!c)return exports;
    OH_NativeXComponent_RegisterCallback(c,&hooks);
    napi_value send=nullptr;
    napi_create_function(env,"present",NAPI_AUTO_LENGTH,submit,c,&send);
    napi_set_named_property(env,exports,"present",send);
    return exports;
}
napi_module module={1,0,nullptr,setup,"yard3d",nullptr,{nullptr}};
}
extern "C" __attribute__((constructor)) void RegisterYard3D(){napi_module_register(&module);}
