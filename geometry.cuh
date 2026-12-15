
#pragma once

#include <cmath>
#include <cstdio>
#include <cstdlib>
#include "vector.cuh"
#include "material.cuh"
#include "math_utils.cuh"
#include "noise.cuh"


enum class GeometryType : uint8_t
{
   SPHERE,
   BOX,
   TORUS,
   BOX_FRAME,
   CYLINDER,
   PYRAMIDE,
};


//==============================================================================
// RAY TRACING DATA STRUCTURES AND FUNCTIONS
//==============================================================================

/**
 * Simple ray structure for ray tracing calculations
 */
struct ray_simple
{
   float3_simple orig, dir; ///< Ray origin and direction

   __device__ __host__ ray_simple() {}
   __device__ __host__ ray_simple(const float3_simple &origin, const float3_simple &direction)
       : orig(origin), dir(direction)
   {
   }

   /** Get point along ray at parameter t */
   __device__ __host__ float3_simple at(float t) const { return orig + t * dir; }
};

/** Convert a normal to a debug RGB color */
__device__ __host__ inline float3_simple normal_to_color(const float3_simple &n)
{
   return float3_simple(0.5f * (n.x + 1.0f), 0.5f * (n.y + 1.0f), 0.5f * (n.z + 1.0f));
}




//==============================================================================
// SDF FUNCTIONS
//==============================================================================


/** Return the SDF value with a sphere */
__device__ __host__ inline float sdf_sphere(float3_simple p, float radius)
{ 
   // float3_simple v = center - p;
   return p.length() - radius;
}

/** Return the SDF value with a box */
__device__ __host__ inline float sdf_box(float3_simple p, float3_simple size)
{ 
   float3_simple offset = abs(p) - size;

   float unsigned_dst = max(offset, {0, 0, 0}).length();

   float3_simple m = min(offset, {0, 0, 0});

   float max_1 = max(m.x, m.y);
   float dst_inside_box = max(m.z, max_1);

   return unsigned_dst + dst_inside_box;
}

/** Return the SDF value with a torus */
__device__ __host__ inline float sdf_torus(float3_simple p, float2_simple t)
{
   float2_simple q = float2_simple{ p.xz().length() - t.x, p.y };
   return q.length() - t.y;
}

__device__ __host__ inline float sdf_box_frame(float3_simple p, float3_simple size, float e)
{
   p = abs(p) - size;
   float3_simple q = abs(p + e) - e;
   return min(min(
      max({ p.x, q.y, q.z }, {}).length() + min(max(p.x, max(q.y, q.z)), 0.0f),
      max({ q.x, p.y, q.z }, {}).length() + min(max(q.x, max(p.y, q.z)), 0.0f)),
      max({ q.x, q.y, p.z }, {}).length() + min(max(q.x, max(q.y, p.z)), 0.0f)
   );
}

__device__ __host__ inline float sdf_cylinder(float3_simple p, float2_simple h)
{
   float2_simple d = abs(float2_simple{ p.xz().length(), p.y }) - h;
   return min(max(d.x, d.y), 0.0f) + max(d, {}).length();
}

__device__ __host__ inline float sdf_pyramide(float3_simple p, float h)
{

   float m2 = h*h + 0.25;
    
   p.x = abs(p.x);
   p.z = abs(p.z);

   if (p.z > p.x)
   {
      float x = p.x;
      p.x = p.z;
      p.z = x;
   }

   p.x -= 0.5f;
   p.z -= 0.5f;

   float3_simple q = { p.z, h * p.y - 0.5f * p.x, h * p.x + 0.5f * p.y };
   float s = max(-q.x, 0.0f);
   float t = clamp( (q.y - 0.5f * p.z) / (m2 + 0.25f), 0.0f, 1.0f );
   float a = m2 * (q.x + s) * (q.x + s) + q.y * q.y;
   float b = m2 * (q.x + 0.5f * t) * (q.x + 0.5f * t) + (q.y - m2 * t) * (q.y - m2 * t);
      
   float d2 = min(q.y, -q.x * m2 - q.y * 0.5f) > 0.0 ? 0.0 : min(a, b);
   return sqrt( (d2 + q.z * q.z) / m2 ) * sign(max(q.z, -p.y));

}

/** Return the max value */
__device__ __host__ inline float smooth_max(float a, float b, float k)
{
   return log(exp(k * a) + exp(k * b)) / k;
}

/** Return the min value */
__device__ __host__ inline float smooth_min(float a, float b, float k)
{
   return -smooth_max(-a, -b, k);
}




//==============================================================================
// GEOMETRY STRUCTURES AND FUNCTIONS
//==============================================================================


/**
 * Simple object structure for sphere tracing calculations
 */
struct object_simple
{

   GeometryType type;
   float3_simple center;
   
   // Sphere
   float radius;
   
   // Box
   float3_simple size;

   // Torus
   float2_simple t;

   // Box Frame
   float e;

   // Cylinder, Pyramide
   float h;

   // Cylinder
   float l;

   material_simple material;

   
   __device__ __host__ float signed_distance(float3_simple p) const
   { 
      switch (type)
      {
         case GeometryType::SPHERE:
            return sdf_sphere(p - center, radius);

         case GeometryType::BOX:
            return sdf_box(p - center, size);

         case GeometryType::TORUS:
            return sdf_torus(p - center, t);

         case GeometryType::BOX_FRAME:
            return sdf_box_frame(p - center, size, e);

         case GeometryType::CYLINDER:
            return sdf_cylinder(p - center, { h, l });

         case GeometryType::PYRAMIDE:
            return sdf_pyramide(p - center, h);

      }

      return 0;
   }

   __device__ __host__ float density(float3_simple p) const
   { 
      if (material.type == MaterialType::CLOUD)
      {
         switch (type)
         {
            case GeometryType::SPHERE:
               return fmaxf(0.0f, -sdf_sphere(p - center, radius) / radius) / 2;
   
            case GeometryType::BOX:
               return fmaxf(0.0f, -sdf_box(p - center, size)) / 2;
   
            case GeometryType::TORUS:
               return fmaxf(0.0f, -sdf_torus(p - center, t)) / 2;
   
         }
      }
      else if (material.type == MaterialType::SUPER_CLOUD)
      {

         float3_simple inter_p = p;

         float n = fbm_without_gradient(inter_p / 20, 10);

         float density_geometry = 0.0f;

         switch (type)
         {
            case GeometryType::SPHERE:{
               density_geometry = fmaxf(0.0f, -sdf_sphere(p - center, radius)) / radius;
               break;
            }
   
            case GeometryType::BOX:{
               density_geometry = fmaxf(0.0f, -sdf_box(p - center, size)) / 2;
               // float dist = fmaxf(0.0f, -sdf_box(p - center, size));
               // float smooth = smoothstep(0.0f, 10.0f, dist);
               // density_geometry = smooth;
               break;
            }
   
            case GeometryType::TORUS:{
               density_geometry = fmaxf(0.0f, sdf_torus(p - center, t)) / 2;
               break;
            }
   
         }

         return density_geometry * clamp(n, 0.0f, 1.0f);
      }
      else if (material.type == MaterialType::FIRE)
      {

         switch (type)
         {
            case GeometryType::SPHERE:{
               // density_geometry = fmaxf(0.0f, -sdf_sphere(p - center, radius)) / radius;
               break;
            }
   
            case GeometryType::BOX:{
               
               float3_simple q = (p - center) / size;
               
               float strength = material.strength; // 15.0f;
               // float h = q.z * 2.0f; // clamp(q.y + 0.5f, 0.0f, 1.0f);
               float T3 = max(1.0f, 1.25f * strength);

               q.y -= 0.0f;
                
               float n = fbm_without_gradient(strength * (p/size) - float3_simple(0.0f, T3, 0.0f), 4);

               float r1 = 1.5f; // 1.8f;
               float r2 = 0.1f; // 1.5f;

               float3_simple shape = q * float3_simple(r1 + q.y * r2, 0.25f, r1 + q.y * r2);
               float dist = shape.length();
               float turbulence = n * max(0.0f, q.y + 0.75f);
               float border = max(0.0f, dist - turbulence);

               float c = 1.0f - 5.0f * pow(border, 1.2f);
               c = clamp(c, 0.0f, 1.0f);

               // 0.0f => 1.0f pour avoir une explosion au dessus de la flamme
               float c1 = n * c * (0.0f - pow(2.50f * q.y, 4.0f));
               c1 = clamp(c1, 0.0f, 1.0f);

               // float a = c * (1.0f - pow(p.y, 3.0f));

               return clamp(c1/2.0f, 0.0f, 1.0f);
            }
   
            case GeometryType::TORUS:{
               // density_geometry = fmaxf(0.0f, sdf_torus(p - center, t)) / 2;
               break;
            }
   
         }

         return 1.0f;
      }

      return 0;
   }
   
};

__device__ __host__ inline object_simple create_sphere(float3_simple center, float radius, material_simple material)
{

   object_simple object; 
   object.type = GeometryType::SPHERE;
   object.center = center;
   object.radius = radius;
   object.material = material;

   return object;
}

__device__ __host__ inline object_simple create_box(float3_simple center, float3_simple size, material_simple material)
{

   object_simple object;
   object.type = GeometryType::BOX;
   object.center = center;
   object.size = size;
   object.material = material;

   return object;
}

__device__ __host__ inline object_simple create_torus(float3_simple center, float2_simple t, material_simple material)
{

   object_simple object;
   object.type = GeometryType::TORUS;
   object.center = center;
   object.t = t;
   object.material = material;

   return object;
}

__device__ __host__ inline object_simple create_box_frame(float3_simple center, float3_simple size, float e, material_simple material)
{

   object_simple object;
   object.type = GeometryType::BOX_FRAME;
   object.center = center;
   object.size = size;
   object.e = e;
   object.material = material;

   return object;
}

__device__ __host__ inline object_simple create_cylinder(float3_simple center, float h, float l, material_simple material)
{

   object_simple object;
   object.type = GeometryType::CYLINDER;
   object.center = center;
   object.h = h;
   object.l = l;
   object.material = material;

   return object;
}

__device__ __host__ inline object_simple create_pyramide(float3_simple center, float h, material_simple material)
{

   object_simple object;
   object.type = GeometryType::PYRAMIDE;
   object.center = center;
   object.h = h;
   object.material = material;

   return object;
}



//==============================================================================
// WORLD STRUCTURE AND FUNCTIONS
//==============================================================================

/** Return the SDF value with a box */
__device__ __host__ inline float sdf_world(float3_simple p, object_simple* objects, int length)
{ 
   
   float dist = 1000; // Une grande valeur
   for (int i = 0; i < length; i++)
   {

      float d = objects[i].signed_distance(p);
      if (d < dist)
      {
         dist = d;
      }

   }

   return dist;
}


/** Return normal of surface at this point */
__device__ __host__ inline float3_simple calculate_normal(float3_simple p, object_simple* objects, int length)
{
   const float EPS = 0.0001f;

   float3_simple v1 = {
      sdf_world(p + float3_simple{ EPS, 0.0f, 0.0f }, objects, length),
      sdf_world(p + float3_simple{ 0.0f, EPS, 0.0f }, objects, length),
      sdf_world(p + float3_simple{ 0.0f, 0.0f, EPS }, objects, length)
   };

   float3_simple v2 = {
      sdf_world(p - float3_simple{ EPS, 0.0f, 0.0f }, objects, length),
      sdf_world(p - float3_simple{ 0.0f, EPS, 0.0f }, objects, length),
      sdf_world(p - float3_simple{ 0.0f, 0.0f, EPS }, objects, length)
   };

   return unit_vector(v1 - v2);
}