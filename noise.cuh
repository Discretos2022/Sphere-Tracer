#pragma once

#include "matrix.cuh"
#include "math_utils.cuh"
#include <cmath>


struct noise
{
    float value;
    float3_simple normal;
};

/**
 * Return pseudo random float between 0.0 et 1.0
 */
__device__ __host__ float hash(float3_simple p)
{
    p = 50.0f * fract(p * 0.3183099f + float3_simple{ 0.71f, 0.113f, 0.419f });
    return fract(p.x* p.y * p.z * (p.x + p.y + p.z));
}

/**
 * Return pseudo random float3_simple between 0.0 et 1.0
 */
__device__ __host__ float3_simple hash3(float3_simple p)
{
    return float3_simple(hash(p), hash(p), hash(p));
}


// 3D Value Noise
__device__ __host__ noise noised(float3_simple x)
{

    float3_simple p = floor(x);
    float3_simple w = fract(x);

    float3_simple u = w * w * w * (w * (w * 6.0f - 15.0f) + 10.0f);
    float3_simple du = 30.0f * w * w * (w * (w - 2.0f) + 1.0f);

    float a = hash( p + float3_simple{ 0, 0, 0 } );
    float b = hash( p + float3_simple{ 1, 0, 0 } );
    float c = hash( p + float3_simple{ 0, 1, 0 } );
    float d = hash( p + float3_simple{ 1, 1, 0 } );
    float e = hash( p + float3_simple{ 0, 0, 1 } );
    float f = hash( p + float3_simple{ 1, 0, 1 } );
    float g = hash( p + float3_simple{ 0, 1, 1 } );
    float h = hash( p + float3_simple{ 1, 1, 1 } );

    float k0 =   a;
    float k1 =   b - a;
    float k2 =   c - a;
    float k3 =   e - a;
    float k4 =   a - b - c + d;
    float k5 =   a - c - e + g;
    float k6 =   a - b - e + f;
    float k7 = - a + b + c - d + e - f - g + h;

    return noise{
        -1.0f + 2.0f * (k0 + k1 * u.x + k2 * u.y + k3 * u.z + k4 * u.x * u.y + k5 * u.y * u.z + k6 * u.z * u.x + k7 * u.x * u.y * u.z),
        2.0f * du * float3_simple{ k1 + k4 * u.y + k6 * u.z + k7 * u.y * u.z,
                      k2 + k5 * u.z + k4 * u.x + k7 * u.z * u.x,
                      k3 + k6 * u.x + k5 * u.y + k7 * u.x * u.y }
    };
}

__device__ __host__ noise fbm(float3_simple x, int octaves)
{

    float f = 2.0f;
    float s = 0.5f;
    float a = 0.0f;
    float b = 0.5f;
    float3_simple d = { 0.0f, 0.0f, 0.0f };

    mat3_simple m = mat3_simple{
        { 1.0f, 0.0f, 0.0f },
        { 0.0f, 1.0f, 0.0f },
        { 0.0f, 0.0f, 1.0f },
    };

    // Rotation Matrix
    mat3_simple m3 = mat3_simple{
        {  0.00,  0.80,  0.60 },
        { -0.80,  0.36, -0.48 },
        { -0.60, -0.48,  0.64 },
    };

    // Invert Rotation Matrix
    mat3_simple m3i = mat3_simple{
        {  0.00, -0.80, -0.60 },
        {  0.80,  0.36, -0.48 },
        {  0.60, -0.48,  0.64 },
    };

    for (int i = 0; i < octaves; i++)
    {
        noise n = noised(x);
        a += b * n.value;
        d += b * m * n.normal;
        b *= s;
        x = f * m3 * x;
        m = f * m3i * m;
    }

    return noise{ a, d };
}


__device__ __host__ float fbm_without_gradient(float3_simple x, int octaves)
{

    float f = 2.0f;
    float s = 0.5f;
    float a = 0.0f;
    float b = 0.5f;
    float3_simple d = { 0.0f, 0.0f, 0.0f };

    mat3_simple m = mat3_simple{
        { 1.0f, 0.0f, 0.0f },
        { 0.0f, 1.0f, 0.0f },
        { 0.0f, 0.0f, 1.0f },
    };

    // Rotation Matrix
    mat3_simple m3 = mat3_simple{
        {  0.00,  0.80,  0.60 },
        { -0.80,  0.36, -0.48 },
        { -0.60, -0.48,  0.64 },
    };

    for (int i = 0; i < octaves; i++)
    {
        noise n = noised(x);
        a += b * n.value;
        b *= s;
        x = f * m3 * x;
    }

    return a;
}