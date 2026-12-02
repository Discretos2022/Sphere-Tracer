#pragma once


__device__ __host__ int sign(float f) { return (f < 0.0f) ? -1 : 1; }

__device__ __host__ float clamp(float f, float min, float max)
{
   if (f < min) return min;
   else if (f > max) return max;
   return f;
}

__device__ __host__ float fract(float f) { return f - floor(f); }