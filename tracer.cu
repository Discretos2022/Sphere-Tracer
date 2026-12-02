

#include <cmath>
#include <cstdio>
#include <curand_kernel.h>
#include "vector.cuh"
#include "geometry.cuh"
#include "material.cuh"
#include "random.cuh"
#include "noise.cuh"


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


__device__ ray_march_result ray_march(object_simple* objects, int object_index, ray_simple ray, float step, float max_travel, curandState *rand_states)
{

    float distance = 0.0f;

    float3_simple point = ray.orig;

    int segment_i = 1;
    for (float t = step; t < max_travel; t += step)
    {

        point = ray.orig + unit_vector(ray.dir) * t;

        // Exit of the volume
        if (objects[object_index].signed_distance(point) > 0.0f)
            break;

        float density = objects[object_index].density(point);

        distance += density * step;

        segment_i += 1;

        // if (objects[object_index].material.type == MaterialType::SUPER_CLOUD)
        // {

        //     float scattering = objects[object_index].material.scattering;

        //     float r = random_float(rand_states);

        //     if (r < 0.1f && density > 0.3f)
        //     {
        //         ray.dir = random_in_unit_sphere(rand_states);

        //         float absoption = objects[object_index].material.absorption;
        //         float result = 1.0f - exp(-distance * absoption);

        //         return ray_march_result{
        //             ray,
        //             point,
        //             {objects[object_index].material.color},
        //             result,
        //         };
        //     }

        // }

    }

    float absoption = objects[object_index].material.absorption;
    float result = 1.0f - exp(-distance * absoption);

    return ray_march_result{
        ray,
        point,
        {objects[object_index].material.color},
        result,
    };
}


__device__ float3_simple get_sky_color(ray_simple ray)
{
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

        if (r.object_index == -1){
            float3_simple attenuation = global_attenuation * get_sky_color(ray);
            return mix(attenuation, global_volume_color, global_opacity);
        }

        object_simple object = objects[r.object_index];
        
        switch (object.material.type) {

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
                ray_march_result ray_result = ray_march(objects, r.object_index, ray, step, max_travel, rand_states);

                global_volume_color = global_volume_color + ray_result.color * ray_result.opacity * (1.0f - global_opacity);
                global_opacity = global_opacity + ray_result.opacity * (1.0 - global_opacity);

                ray_simple new_ray = ray_simple{ ray_result.point, ray_result.ray.dir };
                ray = new_ray;

                i--;

                break;
            }

            case MaterialType::SUPER_CLOUD: {

                ray = ray_simple{ r.point, ray.dir };
                ray_march_result ray_result = ray_march(objects, r.object_index, ray, step, max_travel, rand_states);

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
    
    material_simple normal = create_normal_material();
    material_simple cloud = create_cloud_material({0.4f, 0.4f, 0.4f}, 2);
    material_simple ground = create_lambertian_material({0.0f, 0.5f, 0.0f});
    material_simple sun = create_lambertian_material({10.0f, 10.0f, 10.0f});
    material_simple lamber_blue = create_lambertian_material({0.0f, 0.3f, 4.0f});
    material_simple lamber_yellow = create_lambertian_material({1.0f, 1.0f, 0.0f});
    material_simple lamber_gray = create_lambertian_material({0.7f, 0.7f, 0.7f});
    material_simple super_cloud = create_super_cloud_material({0.4f, 0.4f, 0.4f}, 2, 0.01f);

    // Create world
    const int length = 10;
    object_simple objects[length] =
    {
        // create_sphere({-10, 15, -10}, 2, sun),
        create_box({0, -1, 0}, {100, 1, 100}, ground),
        create_sphere({0, 1, 0}, 1, normal),

        create_box({-10, 4, -5}, {3, 3, 3}, cloud),
        create_sphere({4, 4, -3}, 2, cloud),

        create_torus({4, 1, 0}, {0.70f, 0.2f}, normal),
        
        create_box({-40, 10, -80}, {8, 8, 8}, normal),

        create_box_frame({-2, 1, 7}, {1, 1, 1}, 0.2f, lamber_blue),
        create_cylinder({12, 0, 4}, 1, 2, lamber_yellow),
        create_pyramide({8, 0, 12}, 2, sun),

        create_box({0, 20, 0}, {100, 1, 100}, super_cloud),
    };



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