#pragma once
#include "Geometry.h"
namespace yard {
void chicken(World& world, const M& root, int pose, float motion, float time);
void cart(World& world, const M& root, int tint, float speed, float time, float lean=0);
}
