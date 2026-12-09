

#include <cmath>
#include <cstdio>
#include <curand_kernel.h>
#include "vector.cuh"
#include "geometry.cuh"
#include "material.cuh"
#include "random.cuh"
#include "noise.cuh"
#include "scene.cuh"


struct sphere_march_result
{
    ray_simple ray;
    float3_simple point;
    float3_simple normal;
    int object_index = -1;
};

struct ray_march_result
{
    ray_simple ray;
    float3_simple point;
    float3_simple color;
    float opacity;
};


__device__ sphere_march_result sphere_march(object_simple* objects, int length, ray_simple ray, float max_travel)
{

    float3_simple start = ray.orig;
    for (float t = 0; t < max_travel;)
    {
        
        int index = -1;
        float dist = max_travel;

        start = ray.orig + unit_vector(ray.dir) * t;

        for (int i = 0; i < length; i++)
        {

            float d = objects[i].signed_distance(start);
            if (d < dist || index == -1)
            {
                index = i;
                dist = d;
            }

        }

        if (dist < 0.001f)
        {

            float3_simple normal = calculate_normal(start, objects, length);

            return sphere_march_result{
                ray,
                start,
                normal,
                index
            };

        }

        else {
            t += dist;
        }

    }

    return sphere_march_result{ {}, {}, {}, -1 };
}


__device__ float light_ray(object_simple* objects, int length, int light_index, int volume_index, ray_simple ray, float step, float max_travel)
{

    float distance = 0.0f;

    float3_simple point = ray.orig;

    int segment_i = 1;
    for (float t = step; t < max_travel; t += step)
    {

        point = ray.orig + unit_vector(ray.dir) * t;

        // Exit of the volume
        if (objects[volume_index].signed_distance(point) > 0.0f)
            break;

        float density = objects[volume_index].density(point);

        distance += density * step;

        segment_i += 1;
    }

    float absoption = objects[volume_index].material.absorption;
    float transmittance = exp(-distance * absoption);

    return transmittance;
}


__device__ ray_march_result ray_march(object_simple* objects, int length, int object_index, ray_simple ray, float step, float max_travel, curandState *rand_states)
{

    float distance = 0.0f;

    float3_simple point = ray.orig;

    float3_simple light_color = objects[object_index].material.color;
    float transmittance = 1.0f;

    int segment_i = 1;
    for (float t = step; t < max_travel; t += step)
    {

        point = ray.orig + unit_vector(ray.dir) * t;

        // Exit of the volume
        if (objects[object_index].signed_distance(point) > 0.0f)
            break;

        float density = objects[object_index].density(point);

        if (objects[object_index].material.type == MaterialType::SUPER_CLOUD)
        {
            for (int i = 0; i < length; i++) {

                if (objects[i].material.type == MaterialType::LIGHT)
                {
                    float3_simple to_the_light = objects[i].center - point;
                    ray_simple ray_to_the_light = ray_simple{ point, unit_vector(to_the_light) };

                    float local_transmittance = light_ray(objects, length, i, object_index, ray_to_the_light, step, max_travel);

                    light_color = light_color + objects[i].material.color * local_transmittance * density * step * transmittance * objects[object_index].material.absorption;

                    // light_color *= light_ray(objects, length, i, object_index, ray_to_the_light, step, max_travel);

                }
            
            }
        }

        else if (objects[object_index].material.type == MaterialType::FIRE)
        {

            float3_simple color = float3_simple(2.5f * density, 2.5f * density * density * density, density * density * density * density * density * density);

            light_color = (light_color + color * step) * 1.01f;

        }
        
        transmittance *= exp(-density * step * objects[object_index].material.absorption);

    }

    float absoption = objects[object_index].material.absorption;
    float result = 1.0f - transmittance;

    return ray_march_result{
        ray,
        point,
        light_color,
        result,
    };
}


__device__ float3_simple get_sky_color(ray_simple ray)
{
    // return {};
    float3_simple unit_direction = unit_vector(ray.dir);
    float t = 0.5f * (unit_direction.y + 1.0f);

    return (1.0f - t) * float3_simple{ 1, 1, 1 } + t * float3_simple{ 0.5, 0.7, 1 };
}


__device__ float3_simple get_color(object_simple* objects, int length, ray_simple initial_ray, float max_travel, int max_depth, float step, curandState *rand_states)
{

    float3_simple global_attenuation = {1,1,1};

    float3_simple global_volume_color = {};
    float global_opacity = {};

    ray_simple ray = initial_ray;
    for (int i = 0; i < max_depth; i++) {
        
        sphere_march_result r = sphere_march(objects, length, ray, max_travel);

        if (r.object_index == -1) {
            float3_simple attenuation = global_attenuation * get_sky_color(ray);
            return mix(attenuation, global_volume_color, global_opacity);
        }

        object_simple object = objects[r.object_index];
        
        switch (object.material.type) {

            case MaterialType::LIGHT:
            case MaterialType::CONSTANT: {
                return mix(object.material.color, global_volume_color, global_opacity);
            }

            case MaterialType::NORMAL:{
                float3_simple color = 0.5f * (r.normal + float3_simple{1, 1, 1});
                return mix(color, global_volume_color, global_opacity);
            }

            case MaterialType::LAMBERTIAN: {

                float3_simple scatter_direction = r.normal + random_in_hemisphere(r.normal, rand_states);

                if (scatter_direction.near_zero())
                    scatter_direction = r.normal;

                ray_simple scattered(r.point + r.normal * 0.005f, scatter_direction);
                float3_simple attenuation = object.material.color;

                if (scattered.dir.length_squared() == 0.0)
                    return mix(attenuation, global_volume_color, global_opacity);

                global_attenuation = global_attenuation * attenuation;

                ray = scattered;

                break;
            }

            case MaterialType::CLOUD: {

                ray = ray_simple{ r.point, ray.dir };
                ray_march_result ray_result = ray_march(objects, length, r.object_index, ray, step, max_travel, rand_states);

                global_volume_color = global_volume_color + ray_result.color * ray_result.opacity * (1.0f - global_opacity);
                global_opacity = global_opacity + ray_result.opacity * (1.0 - global_opacity);

                ray_simple new_ray = ray_simple{ ray_result.point, ray_result.ray.dir };
                ray = new_ray;

                i--;

                break;
            }

            case MaterialType::SUPER_CLOUD: {

                ray = ray_simple{ r.point, ray.dir };
                ray_march_result ray_result = ray_march(objects, length, r.object_index, ray, step, max_travel, rand_states);

                global_volume_color = global_volume_color + ray_result.color * ray_result.opacity * (1.0f - global_opacity);
                global_opacity = global_opacity + ray_result.opacity * (1.0 - global_opacity);

                if (global_opacity > 0.99f) return global_volume_color;

                ray_simple new_ray = ray_simple{ ray_result.point, ray_result.ray.dir };
                ray = new_ray;

                i--;

                break;
            }

            case MaterialType::FIRE: {

                ray = ray_simple{ r.point, ray.dir };
                ray_march_result ray_result = ray_march(objects, length, r.object_index, ray, step, max_travel, rand_states);

                global_volume_color = global_volume_color + ray_result.color * ray_result.opacity * (1.0f - global_opacity);
                global_opacity = global_opacity + ray_result.opacity * (1.0 - global_opacity);

                ray_simple new_ray = ray_simple{ ray_result.point, ray_result.ray.dir };
                ray = new_ray;

                i--;

                break;
            }

        }

    }

    // Max depth return black
    return {};

}


__global__ void renderKernel(unsigned char *image, int width, int height, int samples_per_pixel, int max_depth,
                             float cam_center_x, float cam_center_y, float cam_center_z, float pixel00_x,
                             float pixel00_y, float pixel00_z, float delta_u_x, float delta_u_y, float delta_u_z,
                             float delta_v_x, float delta_v_y, float delta_v_z, curandState *rand_states)
{

    int x = blockIdx.x * blockDim.x + threadIdx.x;
    int y = blockIdx.y * blockDim.y + threadIdx.y;


    // Strict bounds checking
    if (x >= width || y >= height)
        return;

    int pixel_idx = y * width + x;
    int base_idx = pixel_idx * 3;

    // Double check bounds for memory access
    if (pixel_idx >= width * height || base_idx + 2 >= width * height * 3)
    {
        return;
    }

    curandState *local_rand_state = &rand_states[pixel_idx];


    const int MAX_OBJECTS = 20;
    object_simple objects[MAX_OBJECTS];
    int length = build_scene_4(objects);


    // Convert parameters to float3_simple
    float3_simple camera_center(cam_center_x, cam_center_y, cam_center_z);
    float3_simple pixel00_loc(pixel00_x, pixel00_y, pixel00_z);
    float3_simple pixel_delta_u(delta_u_x, delta_u_y, delta_u_z);
    float3_simple pixel_delta_v(delta_v_x, delta_v_y, delta_v_z);
    

    float3_simple pixel_color(0, 0, 0);

    float MAX_TRAVEL = 10000;


    float3_simple mean_color(0, 0, 0);
    for (int s = 0; s < samples_per_pixel; s++)
    {
        
        float offset_x = random_float(local_rand_state) - 0.5f;
        float offset_y = random_float(local_rand_state) - 0.5f;

        float3_simple pixel_center = pixel00_loc + (x + offset_x) * pixel_delta_u + (y + offset_y) * pixel_delta_v;
        float3_simple ray_direction = pixel_center - camera_center;
        ray_simple ray(camera_center, unit_vector(ray_direction));

        mean_color = mean_color + get_color(objects, length, ray, MAX_TRAVEL, max_depth, 0.1f, local_rand_state);

    }

    pixel_color = mean_color / samples_per_pixel;

    // pixel_color = pixel_color + float3_simple(0.5, 0.5, 0.5);

    // Gamma correction (gamma=2)
    pixel_color.x = sqrtf(fmaxf(pixel_color.x, 0.0f));
    pixel_color.y = sqrtf(fmaxf(pixel_color.y, 0.0f));
    pixel_color.z = sqrtf(fmaxf(pixel_color.z, 0.0f));

    // Convert to bytes with clamping
    unsigned char r = (unsigned char)(255.0f * fminf(fmaxf(pixel_color.x, 0.0f), 1.0f));
    unsigned char g = (unsigned char)(255.0f * fminf(fmaxf(pixel_color.y, 0.0f), 1.0f));
    unsigned char b = (unsigned char)(255.0f * fminf(fmaxf(pixel_color.z, 0.0f), 1.0f));

    // Store in image buffer - each kernel writes to its own unique location
    image[base_idx] = r;
    image[base_idx + 1] = g;
    image[base_idx + 2] = b;
    
    // image[base_idx] = char((x * y) * 255 / 800);
    // image[base_idx + 1] = char((x * y) * 255 / 800);
    // image[base_idx + 2] = char((x * y) * 255 / 800);

}





extern "C" unsigned long long renderPixels(unsigned char *image, int width, int height, double cam_center_x,
                                       double cam_center_y, double cam_center_z, double pixel00_x, double pixel00_y,
                                       double pixel00_z, double delta_u_x, double delta_u_y, double delta_u_z,
                                       double delta_v_x, double delta_v_y, double delta_v_z, int samples_per_pixel,
                                       int max_depth)
{

    
    unsigned char *d_image;
    size_t image_size = width * height * 3 * sizeof(unsigned char);
    int num_pixels = width * height;

    curandState *d_rand_states;

    cudaError_t malloc_err = cudaMalloc(&d_image, image_size);
    cudaError_t malloc_rand_err = cudaMalloc(&d_rand_states, num_pixels * sizeof(curandState));

    if (malloc_err != cudaSuccess || malloc_rand_err != cudaSuccess)
    {
        printf("CUDA malloc error: %s, %s\n", cudaGetErrorString(malloc_err), cudaGetErrorString(malloc_rand_err));
        return 0;
    }


    int threads_per_block = 256;
    int num_blocks = (num_pixels + threads_per_block - 1) / threads_per_block;
    init_random_states<<<num_blocks, threads_per_block>>>(d_rand_states, num_pixels, 2005);


    cudaDeviceSynchronize();


    // Set up grid and block dimensions for the tile
    dim3 block_size(32, 4);
    dim3 grid_size((width + block_size.x - 1) / block_size.x, (height + block_size.y - 1) / block_size.y);
    printf("Tile grid size: (%d, %d), Block size: (%d, %d)\n", grid_size.x, grid_size.y, block_size.x, block_size.y);


    renderKernel<<<grid_size, block_size>>>(d_image, width, height, samples_per_pixel, max_depth, (float)cam_center_x,
                                           (float)cam_center_y, (float)cam_center_z, (float)pixel00_x, (float)pixel00_y,
                                           (float)pixel00_z, (float)delta_u_x, (float)delta_u_y, (float)delta_u_z,
                                           (float)delta_v_x, (float)delta_v_y, (float)delta_v_z, d_rand_states);


    // Check for kernel errors
    cudaError_t kernel_err = cudaGetLastError();
    if (kernel_err != cudaSuccess)
    {
        printf("CUDA kernel error: %s\n", cudaGetErrorString(kernel_err));
        cudaFree(d_image);
        cudaFree(d_rand_states);
        return 0;
    }

    cudaDeviceSynchronize();

    // Copy result back to host
    cudaError_t copy_err = cudaMemcpy(image, d_image, image_size, cudaMemcpyDeviceToHost);
    if (copy_err != cudaSuccess)
    {
        printf("Memory copy error: %s\n", cudaGetErrorString(copy_err));
        cudaFree(d_image);
        cudaFree(d_rand_states);
        return 0;
    }

    // Clean up
    cudaFree(d_image);
    cudaFree(d_rand_states);

    
    return 0;

}