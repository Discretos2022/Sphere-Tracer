#pragma once

#include "vector.cuh"
#include "math_utils.cuh"


__device__ __host__ float3_simple color_from_temp(float temp)
{

    int b1, b2;

    b1 = 0;
    b2 = 500;
    if (temp <= b2) return float3_simple(0);

    b1 = 500;
    b2 = 550;
    if (temp > b1 && temp <= b2)
    {
        float t = (temp - b1) / (b2 - b1);
        return float3_simple(lerp(0, 59, t), lerp(0, 0, t), lerp(0, 0, t));
    }

    b1 = 550;
    b2 = 700;
    if (temp > b1 && temp <= b2)
    {
        float t = (temp - b1) / (b2 - b1);
        return float3_simple(lerp(59, 138, t), lerp(0, 3, t), lerp(0, 0, t));
    }

    b1 = 700;
    b2 = 850;
    if (temp > b1 && temp <= b2)
    {
        float t = (temp - b1) / (b2 - b1);
        return float3_simple(lerp(138, 217, t), lerp(3, 30, t), lerp(0, 0, t));
    }

    b1 = 850;
    b2 = 1000;
    if (temp > b1 && temp <= b2)
    {
        float t = (temp - b1) / (b2 - b1);
        return float3_simple(lerp(217, 255, t), lerp(30, 81, t), lerp(0, 0, t));
    }

    b1 = 1000;
    b2 = 1150;
    if (temp > b1 && temp <= b2)
    {
        float t = (temp - b1) / (b2 - b1);
        return float3_simple(lerp(255, 255, t), lerp(81, 140, t), lerp(0, 26, t));
    }

    b1 = 1150;
    b2 = 1300;
    if (temp > b1 && temp <= b2)
    {
        float t = (temp - b1) / (b2 - b1);
        return float3_simple(lerp(255, 255, t), lerp(140, 196, t), lerp(26, 77, t));
    }

    b1 = 1300;
    b2 = 1400;
    if (temp > b1 && temp <= b2)
    {
        float t = (temp - b1) / (b2 - b1);
        return float3_simple(lerp(255, 255, t), lerp(196, 232, t), lerp(77, 158, t));
    }

    b1 = 1400;
    b2 = 1500;
    if (temp > b1 && temp <= b2)
    {
        float t = (temp - b1) / (b2 - b1);
        return float3_simple(lerp(255, 255, t), lerp(232, 247, t), lerp(158, 230, t));
    }

    b1 = 1500;
    if (temp > b1) return float3_simple(255, 247, 230);

    return float3_simple(0);
}