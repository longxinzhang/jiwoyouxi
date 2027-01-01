#pragma once
#include "Model.h"
#include <EGL/egl.h>
#include <GLES3/gl3.h>

namespace yard {
struct GpuMesh {
    GLuint vao=0, vertices=0, indices=0, instances=0;
    GLsizei count=0;
    void upload(Mesh mesh);
    void draw(const std::vector<Part>& batch);
    void dispose();
};
class Renderer {
    EGLDisplay display=EGL_NO_DISPLAY;
    EGLContext ctx=EGL_NO_CONTEXT;
    EGLSurface surface=EGL_NO_SURFACE;
    GLuint program=0, framebuffer=0, color=0, depth=0;
    int targetW=0,targetH=0;
    GLint view=-1, eyes=-1, type=-1, dark=-1, fog=-1;
    GpuMesh meshes[COUNT];
    World world;
    void resize(int w,int h);
public:
    bool open(void* win);
    bool render(const std::vector<float>& data);
    ~Renderer();
};
}
