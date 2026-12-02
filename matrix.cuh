#pragma once

#include "vector.cuh"


//==============================================================================
// MATRIX 3X3 STRUCTURE AND FUNCTIONS
//==============================================================================


struct mat3_simple
{
   float3_simple u, v, w;
   __device__ __host__ mat3_simple() : u({}), v({}), w({}) {}
   __device__ __host__ mat3_simple(float3_simple u_, float3_simple v_, float3_simple w_) : u(u_), v(v_), w(w_) {}

    __device__ __host__ mat3_simple operator*(float t) const
    {
        return mat3_simple{
            { u.x * t, u.y * t, u.z * t },
            { v.x * t, v.y * t, v.z * t },
            { w.x * t, w.y * t, w.z * t },
        };
    }

    __device__ __host__ mat3_simple operator*(const mat3_simple &other) const
    {
        return mat3_simple{
            { u.x * other.u.x + u.y * other.v.x + u.z * other.w.x, u.x * other.u.y + u.y * other.v.y + u.z * other.w.y, u.x * other.u.z + u.y * other.v.z + u.z * other.w.z },
            { v.x * other.u.x + v.y * other.v.x + v.z * other.w.x, v.x * other.u.y + v.y * other.v.y + v.z * other.w.y, v.x * other.u.z + v.y * other.v.z + v.z * other.w.z },
            { w.x * other.u.x + w.y * other.v.x + w.z * other.w.x, w.x * other.u.y + w.y * other.v.y + w.z * other.w.y, w.x * other.u.z + w.y * other.v.z + w.z * other.w.z },
        };
    }

};


__device__ __host__ mat3_simple operator*(float t, const mat3_simple &m) { return m * t; }

__device__ __host__ float3_simple operator*(const mat3_simple &m, const float3_simple &v)
{
    return float3_simple{
        m.u.x * v.x + m.u.y * v.y + m.u.z * v.z,
        m.v.x * v.x + m.v.y * v.y + m.v.z * v.z,
        m.w.x * v.x + m.w.y * v.y + m.w.z * v.z
    };
}