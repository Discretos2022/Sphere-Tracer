#pragma once

#include <cmath>
#include <cstdlib>
#include "random.cuh"
#include "math_utils.cuh"


//==============================================================================
// VECTOR 2D STRUCTURE AND FUNCTIONS
//==============================================================================

/**
 * Simple 2D vector structure optimized for CUDA
 * Provides basic vector operations for ray tracing computations
 */

struct float2_simple
{
   float x, y;
   __device__ __host__ float2_simple() : x(0), y(0) {}
   __device__ __host__ float2_simple(float x_, float y_) : x(x_), y(y_) {}

   __device__ __host__ float2_simple operator+(const float2_simple &other) const
   {
      return float2_simple(x + other.x, y + other.y);
   }

   __device__ __host__ float2_simple operator-(const float2_simple &other) const
   {
      return float2_simple(x - other.x, y - other.y);
   }

   __device__ __host__ float2_simple operator*(const float2_simple &other) const
   {
      return float2_simple(x * other.x, y * other.y);
   }

   __device__ __host__ float2_simple operator/(const float2_simple &other) const
   {
      return float2_simple(x / other.x, y / other.y);
   }

   __device__ __host__ float2_simple operator+(float t) const { return float2_simple(x + t, y + t); }

   __device__ __host__ float2_simple operator*(float t) const { return float2_simple(x * t, y * t); }

   __device__ __host__ float2_simple operator/(float t) const { return float2_simple(x / t, y / t); }

   __device__ __host__ float2_simple operator-() const { return float2_simple(-x, -y); }

   __device__ __host__ float length() const { return sqrtf(x * x + y * y); }

   __device__ __host__ float length_squared() const { return x * x + y * y; }

   __device__ __host__ bool near_zero() const {
      float s = 1e-8;
      return (fabsf(x) < s) && (fabsf(y) < s);
   }
};

__device__ __host__ float2_simple operator*(float t, const float2_simple &v) { return v * t; }

/** Compute dot product of two vectors */
__device__ __host__ float dot(const float2_simple &a, const float2_simple &b)
{
   return a.x * b.x + a.y * b.y;
}

/** Normalize a vector to unit length */
__device__ __host__ float2_simple unit_vector(const float2_simple &v) { return v / v.length(); }

/** Return the maximum of two vectors */
__device__ __host__ float2_simple max(const float2_simple &a, const float2_simple &b) { return { max(a.x, b.x), max(a.y, b.y) }; }

/** Return the minimum of two vectors */
__device__ __host__ float2_simple min(const float2_simple &a, const float2_simple &b) { return { min(a.x, b.x), min(a.y, b.y) }; }

/** Return the absolute of a vector */
__device__ __host__ float2_simple abs(const float2_simple &v) { return { abs(v.x), abs(v.y) }; }

/** Return the rounded values of a vector */
__device__ __host__ float2_simple floor(const float2_simple &v) { return { floor(v.x), floor(v.y) }; }

/** Return the decimal values of a vector */
__device__ __host__ float2_simple fract(const float2_simple &v) { return { fract(v.x), fract(v.y) }; }



//==============================================================================
// VECTOR 3D STRUCTURE AND FUNCTIONS
//==============================================================================

/**
 * Simple 3D vector structure optimized for CUDA
 * Provides basic vector operations for ray tracing computations
 */

struct float3_simple
{
   float x, y, z;
   __device__ __host__ float3_simple() : x(0), y(0), z(0) {}
   __device__ __host__ float3_simple(float x_, float y_, float z_) : x(x_), y(y_), z(z_) {}
   __device__ __host__ float3_simple(float f_) : x(f_), y(f_), z(f_) {}

   __device__ __host__ float3_simple operator+(const float3_simple &other) const
   {
      return float3_simple(x + other.x, y + other.y, z + other.z);
   }

   __device__ __host__ float3_simple operator-(const float3_simple &other) const
   {
      return float3_simple(x - other.x, y - other.y, z - other.z);
   }

   __device__ __host__ float3_simple operator*(const float3_simple &other) const
   {
      return float3_simple(x * other.x, y * other.y, z * other.z);
   }

   __device__ __host__ float3_simple operator/(const float3_simple &other) const
   {
      return float3_simple(x / other.x, y / other.y, z / other.z);
   }

   __device__ __host__ float3_simple operator+(float t) const { return float3_simple(x + t, y + t, z + t); }

   __device__ __host__ float3_simple operator-(float t) const { return float3_simple(x - t, y - t, z - t); }
   
   __device__ __host__ float3_simple operator*(float t) const { return float3_simple(x * t, y * t, z * t); }
   
   __device__ __host__ float3_simple operator/(float t) const { return float3_simple(x / t, y / t, z / t); }

   __device__ __host__ float3_simple operator-() const { return float3_simple(-x, -y, -z); }

   __device__ __host__ float length() const { return sqrtf(x * x + y * y + z * z); }

   __device__ __host__ float length_squared() const { return x * x + y * y + z * z; }

   __device__ __host__ bool near_zero() const {
      float s = 1e-8;
      return (fabsf(x) < s) && (fabsf(y) < s) && (fabsf(z) < s);
   }

   __device__ __host__ float2_simple xy() { return { x, y }; }
   __device__ __host__ float2_simple xz() { return { x, z }; }
   __device__ __host__ float2_simple yx() { return { y, x }; }
   __device__ __host__ float2_simple yz() { return { y, z }; }
   __device__ __host__ float2_simple zx() { return { z, x }; }
   __device__ __host__ float2_simple zy() { return { z, y }; }

   __device__ __host__ float3_simple yzx() { return { y, z, x }; }
   __device__ __host__ float3_simple zxy() { return { z, x, y }; }

};

__device__ __host__ float3_simple operator*(float t, const float3_simple &v) { return v * t; }

__device__ __host__ float3_simple operator+(float t, const float3_simple &v) { return v + t; }

__device__ __host__ float3_simple operator+=(float3_simple &a, const float3_simple &b)
{
   a.x += b.x;
   a.y += b.y;
   a.z += b.z;

   return a;
}

__device__ __host__ float3_simple operator*=(float3_simple &a, const float3_simple &b)
{
   a.x *= b.x;
   a.y *= b.y;
   a.z *= b.z;

   return a;
}

__device__ __host__ float3_simple operator-(float t, const float3_simple &v) { return float3_simple{ t, t, t } - v; }


/** Compute dot product of two vectors */
__device__ __host__ float dot(const float3_simple &a, const float3_simple &b)
{
   return a.x * b.x + a.y * b.y + a.z * b.z;
}

/** Compute cross product of two vectors */
__device__ __host__ float3_simple cross(const float3_simple &a, const float3_simple &b)
{
   return float3_simple(a.y * b.z - a.z * b.y, a.z * b.x - a.x * b.z, a.x * b.y - a.y * b.x);
}

/** Normalize a vector to unit length */
__device__ __host__ float3_simple unit_vector(const float3_simple &v) { return v / v.length(); }


/** Return the maximum of two vectors */
__device__ __host__ float3_simple max(const float3_simple &a, const float3_simple &b) { return { max(a.x, b.x), max(a.y, b.y), max(a.z, b.z) }; }
__device__ __host__ float3_simple max(const float3_simple &a, const float &f) { return { max(a, float3_simple{ f, f, f }) }; }
__device__ __host__ float3_simple max(const float &f, const float3_simple &a) { return { max(a, float3_simple{ f, f, f }) }; }

/** Return the minimum of two vectors */
__device__ __host__ float3_simple min(const float3_simple &a, const float3_simple &b) { return { min(a.x, b.x), min(a.y, b.y), min(a.z, b.z) }; }

/** Return the absolute of a vector */
__device__ __host__ float3_simple abs(const float3_simple &v) { return { abs(v.x), abs(v.y), abs(v.z) }; }

/** Return the mix of two vectors */
__device__ __host__ float3_simple mix(const float3_simple &x, const float3_simple &y, const float a) { return { x * (1.0f - a) + y * a }; }

/** Return the rounded values of a vector */
__device__ __host__ float3_simple floor(const float3_simple &v) { return { floor(v.x), floor(v.y), floor(v.z) }; }

/** Return the decimal values of a vector */
__device__ __host__ float3_simple fract(const float3_simple &v) { return { fract(v.x), fract(v.y), fract(v.z) }; }

/** Return the step values of a vector */
__device__ __host__ float3_simple step(const float3_simple &e, const float3_simple &v) { return { step(e.x, v.x), step(e.y, v.y), step(e.z, v.z) }; }




//==============================================================================
// VECTOR 4D STRUCTURE AND FUNCTIONS
//==============================================================================

/**
 * Simple 4D vector structure optimized for CUDA
 * Provides basic vector operations for ray tracing computations
 */

struct float4_simple
{
   float x, y, z, w;
   __device__ __host__ float4_simple() : x(0), y(0), z(0), w(0) {}
   __device__ __host__ float4_simple(float x_, float y_, float z_, float w_) : x(x_), y(y_), z(z_), w(w_) {}
   __device__ __host__ float4_simple(float f_) : x(f_), y(f_), z(f_), w(f_) {}

   __device__ __host__ float4_simple operator+(const float4_simple &other) const
   {
      return float4_simple(x + other.x, y + other.y, z + other.z, w + other.w);
   }

   __device__ __host__ float4_simple operator-(const float4_simple &other) const
   {
      return float4_simple(x - other.x, y - other.y, z - other.z, w - other.w);
   }

   __device__ __host__ float4_simple operator*(const float4_simple &other) const
   {
      return float4_simple(x * other.x, y * other.y, z * other.z, w * other.w);
   }

   __device__ __host__ float4_simple operator/(const float4_simple &other) const
   {
      return float4_simple(x / other.x, y / other.y, z / other.z, w / other.w);
   }

   __device__ __host__ float4_simple operator+(float t) const { return float4_simple(x + t, y + t, z + t, w + t); }

   __device__ __host__ float4_simple operator*(float t) const { return float4_simple(x * t, y * t, z * t, w * t); }

   __device__ __host__ float4_simple operator/(float t) const { return float4_simple(x / t, y / t, z / t, w / t); }

   __device__ __host__ float4_simple operator-() const { return float4_simple(-x, -y, -z, -w); }

   __device__ __host__ float length() const { return sqrtf(x * x + y * y + z * z + w * w); }

   __device__ __host__ float length_squared() const { return x * x + y * y + z * z + w * w; }

   __device__ __host__ bool near_zero() const {
      float s = 1e-8;
      return (fabsf(x) < s) && (fabsf(y) < s) && (fabsf(z) < s) && (fabsf(w) < s);
   }
};

// __device__ __host__ float2_simple operator*(float t, const float2_simple &v) { return v * t; }

__device__ __host__ float4_simple operator*=(float4_simple &a, const float4_simple &b)
{
   a.x *= b.x;
   a.y *= b.y;
   a.z *= b.z;
   a.w *= b.w;

   return a;
}

__device__ __host__ float4_simple operator-(float t, const float4_simple &v) { return float4_simple{ t, t, t, t } - v; }

/** Compute dot product of two vectors */
__device__ __host__ float dot(const float4_simple &a, const float4_simple &b)
{
   return a.x * b.x + a.y * b.y + a.z * b.z + a.w * b.w;
}

/** Normalize a vector to unit length */
__device__ __host__ float4_simple unit_vector(const float4_simple &v) { return v / v.length(); }

/** Return the maximum of two vectors */
__device__ __host__ float4_simple max(const float4_simple &a, const float4_simple &b) { return { max(a.x, b.x), max(a.y, b.y), max(a.z, b.z), max(a.w, b.w) }; }

/** Return the minimum of two vectors */
__device__ __host__ float4_simple min(const float4_simple &a, const float4_simple &b) { return { min(a.x, b.x), min(a.y, b.y), min(a.z, b.z), min(a.w, b.w) }; }

// /** Return the absolute of a vector */
// __device__ __host__ float2_simple abs(const float2_simple &v) { return { abs(v.x), abs(v.y) }; }

// /** Return the rounded values of a vector */
// __device__ __host__ float2_simple floor(const float2_simple &v) { return { floor(v.x), floor(v.y) }; }

// /** Return the decimal values of a vector */
// __device__ __host__ float2_simple fract(const float2_simple &v) { return { fract(v.x), fract(v.y) }; }




//==============================================================================
// RANDOM VECTORS AND HEMISHPERE
//==============================================================================

__device__ __host__ bool interval(float a, float b, float x)
{
   return (x >= a) && (x <= b);
}


__device__ float3_simple random_in_unit_sphere(curandState* random_state)
{
   float u = (float)random_float(random_state);
   float v = (float)random_float(random_state);
   float w = (float)random_float(random_state);

   float theta = u * 2.0f * M_PI;
   float phi = acosf(2.0f * v - 1.0f);
   
   float r = powf(w, 1.0f / 3.0f); 

   float sin_phi, cos_phi;
   __sincosf(phi, &sin_phi, &cos_phi);

   float3_simple p;
   p.x = r * sin_phi * cosf(theta);
   p.y = r * sin_phi * sinf(theta);
   p.z = r * cos_phi;

   return p;
}

// __device__ float3_simple random_in_unit_sphere(curandState* random_state)
// {
//    while (true) {
//       float x = random_float(random_state) * 2.0f - 1.0f;
//       float y = random_float(random_state) * 2.0f - 1.0f;
//       float z = random_float(random_state) * 2.0f - 1.0f;
   
//       float3_simple p = { x, y, z };
//       float l = p.length_squared();
   
//       if (interval(1e-160, 1, l))
//          continue;
//       return p;
//    }
// }

__device__ float3_simple random_in_hemisphere(float3_simple normal, curandState* random_state)
{
   float3_simple in_unit_sphere = random_in_unit_sphere(random_state);
   if (dot(in_unit_sphere, normal) > 0.0)
      return in_unit_sphere;
   else
      return -in_unit_sphere;
}