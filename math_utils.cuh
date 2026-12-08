#pragma once


#include <cmath>


__device__ __host__ int sign(float f) { return (f < 0.0f) ? -1 : 1; }

__device__ __host__ float clamp(float f, float min, float max)
{
   if (f < min) return min;
   else if (f > max) return max;
   return f;
}

__device__ __host__ float fract(float f) { return f - floor(f); }

__device__ __host__ float step(float edge, float x) { return x < edge ? 0.0f : 1.0f; }

__device__ __host__ float smoothstep(float edge0, float edge1, float x)
{
   float t = fmaxf(0.0f, fminf(1.0f, (x - edge0) / (edge1 - edge0)));
   return t * t * (3.0f - 2.0f * t);
}


// __device__ __host__ HenyeyGreenstein(float g, float costh)
// {
//    return (1.0f / (4.0f * 4.14f)) * ((1.0f - g * g) / pow(1.0f + g * g - 2.0f - 2.0f * g * costh, 1.5f));
// }