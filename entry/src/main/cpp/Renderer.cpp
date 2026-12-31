#include "Renderer.h"
#include <hilog/log.h>
#include <string>

namespace yard {
namespace {
void logError(const char* message){
    OH_LOG_Print(LOG_APP,LOG_ERROR,0x0,"Yard3D","%{public}s (%{public}x)",message,eglGetError());
}
constexpr char vert[]=R"shader(#version 300 es
precision highp float;
layout(location=0) in vec3 aPosition;
layout(location=1) in vec3 aNormal;
layout(location=2) in mat4 model;
layout(location=6) in vec4 paint;
uniform mat4 viewProj;
out highp vec3 position;
out vec3 normal;
out vec3 local;
flat out vec4 tint;
void main() {
  vec4 p=model*vec4(aPosition,1.);
  position=p.xyz; local=aPosition; tint=paint;
  mat3 rot=mat3(model);
  vec3 inv=max(vec3(dot(rot[0],rot[0]),dot(rot[1],rot[1]),dot(rot[2],rot[2])),vec3(.0000001));
  normal=normalize(rot*(aNormal/inv));
  gl_Position=viewProj*p;
  // The alignment handles are part of the puzzle UI even when a tower occludes a pier.
  if(paint.a==9.)gl_Position.z=-.97*gl_Position.w;
})shader";
constexpr char frag[]=R"shader(#version 300 es
precision highp float;
in vec3 position;
in vec3 normal;
in vec3 local;
flat in vec4 tint;
uniform int kind;
uniform vec3 eye;
uniform float night;
uniform vec3 sky;
out vec4 pixel;
float stripe(float x, float thickness){
  float w=min(.29,fwidth(x)*.55+.012);
  return 1.-smoothstep(thickness-w,thickness+w,abs(fract(x)-.5));
}
void main(){
  if(kind==10){
    float d=dot(local.xz,local.xz);
    pixel=vec4(.115,.079,.137,.36*(1.-smoothstep(.01,1.,d)));return;
  }
  vec3 N=normalize(normal);
  vec3 V=normalize(eye-position);
  vec3 L=normalize(vec3(-.53,.85,.48));
  float diffuse=dot(N,L)*.5+.5;
  float edge=pow(clamp(1.-dot(V,N),0.,1.),3.);
  vec3 c=tint.rgb;
  int style=int(tint.a+.5);
  if(style==11){
    float checks=stripe(local.x*6.6+1.22*local.z,.061)+stripe(local.y*5.7+local.z*2.1,.068);
    c=mix(c,vec3(1.,.48,.56),checks*.315);
  }else if(style==1){
    float warp=stripe(local.x*2.65+.18*local.z,.061);
    float weft=stripe(local.y*2.65+.2*local.x,.066);
    c=mix(c,vec3(.99,.45,.55),.34*warp+.29*weft);
  }else if(style==2) {
    c*=.98+.018*sin(local.y*42.);
  }else if(style==4){
    c*=1.-.052*mod(floor(position.x*1.25)+floor(position.z*1.25),2.);
  }else if(style==5){
    c*=.95+.045*sin(20.*position.x+sin(position.z*2.));
  }else if(style==6){
    c*=.95+.03*mod(floor(position.x)+floor(position.z),2.);
  }else if(style==7){
    c=mix(c,vec3(.85,.87,.73),.4*max(stripe(position.x*.64,.018),stripe(position.z*.64,.018)));
  }
  float spec=pow(max(dot(normalize(V+L),N),.0),40.);
  vec3 warm=mix(vec3(1.,.954,.90),vec3(.86,.94,1.),night);
  vec3 light=mix(vec3(.46,.43,.52),warm*1.09,smoothstep(.08,.97,diffuse));
  vec3 lit=c*light*(.96+.07*N.y)+.10*spec*warm;
  lit+=vec3(.12,.13,.16)*edge+vec3(.035,.025,.018);
  if(style==10 || style==11 || style==12 || style==14 || style==1){
    // Soft key, cool fill and a warm back rim on the character's materials.
    vec3 source=normalize(vec3(.87,.64,.53));
    float key=dot(N,source)*.5+.5;
    float rim=clamp(1.-dot(N,V),0.,1.);
    vec3 front=mix(vec3(.48,.46,.59),vec3(1.08,1.,.92),smoothstep(.13,1.,key));
    vec3 bounce=vec3(.15,.055,.028)*max(-N.y,0.);
    float lip=smoothstep(.0,1.,dot(N,normalize(vec3(-.7,.5,-.9))));
    lit=c*(front+bounce)+.24*lip*vec3(.68,.8,1.)+vec3(.72,.82,1.)*pow(rim,5.)*.31;
    if(style==10)lit+=vec3(.077,.053,.036)*smoothstep(.28,.91,key);
    if(style==14)lit+=vec3(.195,.168,.14)*spec;
    if(style==12)lit*=1.-.33*smoothstep(-.28,.04,local.y);
    if(style==1&&kind==9){
      lit*=1.-.29*smoothstep(.23,.98,local.y);
      lit*=.46+.54*smoothstep(-.984,-.93,local.y);
    }
  }
  lit*=1.-night*.14;
  if(style==13){
    float h=smoothstep(-1.,4.,position.y);
    vec3 high=mix(vec3(.57,.61,.74),vec3(.13,.17,.26),night);
    vec3 low=mix(vec3(.94,.827,.77),vec3(.38,.38,.48),night);
    lit=mix(low,high,h)-.055*length(position.xz)*.32;
    lit+=vec3(.143,.092,.047)*smoothstep(-2.,1.,position.x)*exp(-abs(position.y));
  }
  if(style==15){
    float u=position.x+.21*sin(position.z*2.);
    float v=position.z+.103*sin(position.x*3.);
    float wave=sin(v*14.+sin(u*3.14)*2.)*.5+.5;
    lit=mix(c*.93,c*1.03,wave*.48);
    lit+=vec3(.081,.12,.12)*smoothstep(.92,.985,wave)*smoothstep(.55,.94,sin(u*4.));
    lit*=1.-.31*night;
  }else if(style==17){
    float flow=.5+.5*sin(.54*position.x+cos(position.z*.61));
    lit=mix(c,sky,.55+.135*flow)*(.95-.16*night);
  }
  if(style==3)lit=c*1.13;
  if(style==9)lit=c*(.76+.42*abs(dot(V,N)));
  if(style==8)lit=mix(c,sky,smoothstep(-.1,.6,local.y));
  float f=smoothstep(25.,75.,length(eye-position));
  pixel=vec4(mix(lit,sky,f),1.);
  if(kind==11){
    pixel=vec4(mix(vec3(.76,.95,1.),vec3(1.),spec),.07+.53*edge+spec*.45);
  }
})shader";

GLuint shader(GLenum type,const char* source){
    GLuint s=glCreateShader(type);glShaderSource(s,1,&source,nullptr);glCompileShader(s);
    GLint ok=0;glGetShaderiv(s,GL_COMPILE_STATUS,&ok);
    if(!ok){char msg[1024]={};glGetShaderInfoLog(s,1024,nullptr,msg);logError(msg);glDeleteShader(s);return 0;}
    return s;
}
}
void GpuMesh::upload(Mesh mesh){
    count=static_cast<GLsizei>(mesh.indices.size());
    glGenVertexArrays(1,&vao);glBindVertexArray(vao);
    glGenBuffers(1,&vertices);glBindBuffer(GL_ARRAY_BUFFER,vertices);
    glBufferData(GL_ARRAY_BUFFER,mesh.vertices.size()*sizeof(Vertex),mesh.vertices.data(),GL_STATIC_DRAW);
    for(int i=0;i<2;i++){
        glEnableVertexAttribArray(i);
        glVertexAttribPointer(i,3,GL_FLOAT,GL_FALSE,sizeof(Vertex),reinterpret_cast<void*>(i*sizeof(V)));
    }
    glGenBuffers(1,&indices);glBindBuffer(GL_ELEMENT_ARRAY_BUFFER,indices);
    glBufferData(GL_ELEMENT_ARRAY_BUFFER,mesh.indices.size()*sizeof(uint16_t),mesh.indices.data(),GL_STATIC_DRAW);
    glGenBuffers(1,&instances);glBindBuffer(GL_ARRAY_BUFFER,instances);
    for(int i=0;i<5;i++){
        glEnableVertexAttribArray(i+2);
        glVertexAttribPointer(i+2,4,GL_FLOAT,GL_FALSE,sizeof(Part),reinterpret_cast<void*>(i*4*sizeof(float)));
        glVertexAttribDivisor(i+2,1);
    }
    glBindVertexArray(0);
}
void GpuMesh::draw(const std::vector<Part>& batch){
    glBindVertexArray(vao);glBindBuffer(GL_ARRAY_BUFFER,instances);
    glBufferData(GL_ARRAY_BUFFER,batch.size()*sizeof(Part),batch.data(),GL_STREAM_DRAW);
    glDrawElementsInstanced(GL_TRIANGLES,count,GL_UNSIGNED_SHORT,nullptr,static_cast<GLsizei>(batch.size()));
}
void GpuMesh::dispose(){
    GLuint buffers[]={vertices,indices,instances};glDeleteBuffers(3,buffers);glDeleteVertexArrays(1,&vao);
}
bool Renderer::open(void* win){
    display=eglGetDisplay(EGL_DEFAULT_DISPLAY);
    if(display==EGL_NO_DISPLAY||!eglInitialize(display,nullptr,nullptr)){logError("display");return false;}
    const EGLint fmt[]={EGL_SURFACE_TYPE,EGL_WINDOW_BIT,EGL_RENDERABLE_TYPE,EGL_OPENGL_ES3_BIT,
        EGL_RED_SIZE,8,EGL_GREEN_SIZE,8,EGL_BLUE_SIZE,8,EGL_ALPHA_SIZE,8,EGL_NONE};
    EGLConfig config=nullptr;
    EGLint n=0;
    if(!eglChooseConfig(display,fmt,&config,1,&n)||!n){logError("config");return false;}
    const EGLint attrs[]={EGL_CONTEXT_CLIENT_VERSION,3,EGL_NONE};
    ctx=eglCreateContext(display,config,EGL_NO_CONTEXT,attrs);
    if(ctx==EGL_NO_CONTEXT){logError("context");return false;}
    surface=eglCreateWindowSurface(display,config,reinterpret_cast<EGLNativeWindowType>(win),nullptr);
    if(surface==EGL_NO_SURFACE||!eglMakeCurrent(display,surface,surface,ctx)){logError("surface");return false;}
    GLuint a=shader(GL_VERTEX_SHADER,vert),b=shader(GL_FRAGMENT_SHADER,frag);
    if(!a||!b)return false;
    program=glCreateProgram();glAttachShader(program,a);glAttachShader(program,b);glLinkProgram(program);
    glDeleteShader(a);glDeleteShader(b);
    GLint linked=0;glGetProgramiv(program,GL_LINK_STATUS,&linked);
    if(!linked){char msg[1024]={};glGetProgramInfoLog(program,1024,nullptr,msg);logError(msg);return false;}
    view=glGetUniformLocation(program,"viewProj");eyes=glGetUniformLocation(program,"eye");
    type=glGetUniformLocation(program,"kind");dark=glGetUniformLocation(program,"night");fog=glGetUniformLocation(program,"sky");
    for(int i=0;i<COUNT;i++)meshes[i].upload(buildMesh(i));
    glGenFramebuffers(1,&framebuffer);glGenRenderbuffers(1,&depth);glGenTextures(1,&color);
    return true;
}
void Renderer::resize(int w,int h){
    if(w==targetW&&h==targetH)return;
    targetW=w;targetH=h;
    glBindFramebuffer(GL_FRAMEBUFFER,framebuffer);
    glBindTexture(GL_TEXTURE_2D,color);
    glTexImage2D(GL_TEXTURE_2D,0,GL_RGBA8,w,h,0,GL_RGBA,GL_UNSIGNED_BYTE,nullptr);
    glTexParameteri(GL_TEXTURE_2D,GL_TEXTURE_MIN_FILTER,GL_LINEAR);
    glTexParameteri(GL_TEXTURE_2D,GL_TEXTURE_MAG_FILTER,GL_LINEAR);
    glFramebufferTexture2D(GL_FRAMEBUFFER,GL_COLOR_ATTACHMENT0,GL_TEXTURE_2D,color,0);
    glBindRenderbuffer(GL_RENDERBUFFER,depth);
    glRenderbufferStorage(GL_RENDERBUFFER,GL_DEPTH_COMPONENT24,w,h);
    glFramebufferRenderbuffer(GL_FRAMEBUFFER,GL_DEPTH_ATTACHMENT,GL_RENDERBUFFER,depth);
}
bool Renderer::render(const std::vector<float>& data){
    if(data.size()<12)return false;
    const float* a=data.data();
    EGLint width=0,height=0;
    eglQuerySurface(display,surface,EGL_WIDTH,&width);eglQuerySurface(display,surface,EGL_HEIGHT,&height);
    if(width<1||height<1)return true;
    const float resolution=std::min(1.f,std::clamp(a[10],640.f,1800.f)/std::max(width,height));
    resize(std::max(1,int(width*resolution)),std::max(1,int(height*resolution)));
    glBindFramebuffer(GL_FRAMEBUFFER,framebuffer);
    glViewport(0,0,targetW,targetH);
    const V eye={a[0],a[1],a[2]}, aim={a[3],a[4],a[5]};
    M matrix=camera(eye,aim,a[6],float(width)/height);
    if(data.size()>=24 && a[12]==22.f && a[13]>0 && a[14]>0){
        M focus=at({a[15],a[16],0})*scale({a[13],a[14],1});
        matrix=focus*camera(eye,aim,a[6],float(width)*a[13]/(height*a[14]));
    }
    const int sky=int(a[9]);
    const float r=((sky>>16)&255)/255.f,g=((sky>>8)&255)/255.f,b=(sky&255)/255.f;
    glClearColor(r,g,b,1);glClear(GL_COLOR_BUFFER_BIT|GL_DEPTH_BUFFER_BIT);
    glUseProgram(program);glUniformMatrix4fv(view,1,GL_FALSE,matrix.a);
    glUniform3f(eyes,eye.x,eye.y,eye.z);glUniform1f(dark,a[8]);glUniform3f(fog,r,g,b);
    world.clear();
    for(size_t k=12;k+11<data.size();k+=12){
        const float* p=a+k;int shape=int(p[0]);
        const M m=at({p[1],p[2],p[3]})*euler(p[7],p[8],p[9])*scale({p[4],p[5],p[6]});
        if(shape==20)chicken(world,m,int(p[10]),p[11],a[7]);
        else if(shape==21)cart(world,m,std::clamp(int(p[10]),0,3),p[11],a[7],p[9]);
        else if(shape>=0&&shape<COUNT)world.put(shape,m,uint32_t(p[10]),int(p[11]));
    }
    glEnable(GL_DEPTH_TEST);glDepthFunc(GL_LEQUAL);
    glDisable(GL_CULL_FACE);glDisable(GL_BLEND);
    // Draw opaque sculpted meshes first and leave shadows and glass to the end.
    for(int order=0;order<COUNT;order++){
        const int k=(order+GLASS+1)%COUNT;
        if(k==SHADE){
            glDepthMask(GL_FALSE);glEnable(GL_BLEND);glBlendFunc(GL_SRC_ALPHA,GL_ONE_MINUS_SRC_ALPHA);
        }
        if(world.parts[k].empty())continue;
        glUniform1i(type,k);meshes[k].draw(world.parts[k]);
    }
    glDepthMask(GL_TRUE);glBindVertexArray(0);
    glBindFramebuffer(GL_READ_FRAMEBUFFER,framebuffer);
    glBindFramebuffer(GL_DRAW_FRAMEBUFFER,0);
    glBlitFramebuffer(0,0,targetW,targetH,0,0,width,height,GL_COLOR_BUFFER_BIT,GL_LINEAR);
    return eglSwapBuffers(display,surface);
}
Renderer::~Renderer(){
    if(display==EGL_NO_DISPLAY)return;
    if(ctx!=EGL_NO_CONTEXT && eglGetCurrentContext()==ctx) {
        for(auto& mesh:meshes)mesh.dispose();
        if(program)glDeleteProgram(program);
        glDeleteTextures(1,&color);glDeleteRenderbuffers(1,&depth);glDeleteFramebuffers(1,&framebuffer);
        eglMakeCurrent(display,EGL_NO_SURFACE,EGL_NO_SURFACE,EGL_NO_CONTEXT);
    }
    if(surface!=EGL_NO_SURFACE)eglDestroySurface(display,surface);
    if(ctx!=EGL_NO_CONTEXT)eglDestroyContext(display,ctx);
    // The display belongs to the process. Other ArkUI surfaces can still be using it.
    eglReleaseThread();
}
} // namespace yard
