#pragma once

#include <cstdint>
#include "vector.cuh"


enum class MaterialType : uint8_t
{

   CONSTANT,
   NORMAL,
   LAMBERTIAN,
   CLOUD,
   SUPER_CLOUD,
   LIGHT,
   FIRE,
   EXPLOSION

};



struct material_simple
{

   MaterialType type;
   float3_simple color;

   // CLOUD, SUPER_CLOUD, EXPLOSION
   float absorption;

   // SUPER_CLOUD, EXPLOSION
   float scattering;

   // FIRE
   float strength;

};




__device__ __host__ inline material_simple create_constant_material(float3_simple color)
{

   material_simple material;
   material.type = MaterialType::CONSTANT;
   material.color = color;

   return material;
}

__device__ __host__ inline material_simple create_normal_material()
{

   material_simple material;
   material.type = MaterialType::NORMAL;

   return material;
}

__device__ __host__ inline material_simple create_lambertian_material(float3_simple color)
{

   material_simple material;
   material.type = MaterialType::LAMBERTIAN;
   material.color = color;

   return material;
}

__device__ __host__ inline material_simple create_cloud_material(float3_simple color, float absorption)
{

   material_simple material;
   material.type = MaterialType::CLOUD;
   material.color = color;
   material.absorption = absorption;

   return material;
}

__device__ __host__ inline material_simple create_super_cloud_material(float3_simple color, float absorption, float scattering)
{

   material_simple material;
   material.type = MaterialType::SUPER_CLOUD;
   material.color = color;
   material.absorption = absorption;
   material.scattering = scattering;

   return material;
}

__device__ __host__ inline material_simple create_light_material(float3_simple color)
{

   material_simple material;
   material.type = MaterialType::LIGHT;
   material.color = color;

   return material;
}

__device__ __host__ inline material_simple create_fire_material(float3_simple color, float strength)
{

   material_simple material;
   material.type = MaterialType::FIRE;
   material.color = color;
   material.strength = strength;
   material.absorption = 10.0f;

   return material;
}

__device__ __host__ inline material_simple create_explosion_material(float absorption, float scattering)
{

   material_simple material;
   material.type = MaterialType::EXPLOSION;
   material.absorption = absorption;
   material.scattering = scattering;

   return material;
}