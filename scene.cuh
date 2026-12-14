#pragma once


// Base scene
// Vec3 lookfrom = Vec3(20, 4, 20);
// Vec3 lookat = Vec3(0, 0, 0);
// Vec3 vup = Vec3(0, 1, 0);
__device__ __host__ int build_scene_1(object_simple *objects)
{

    material_simple normal = create_normal_material();
    material_simple cloud = create_cloud_material({0.4f, 0.4f, 0.4f}, 2);
    material_simple ground = create_lambertian_material({0.0f, 0.5f, 0.0f});
    material_simple sun = create_lambertian_material({10.0f, 10.0f, 10.0f});
    material_simple lamber_blue = create_lambertian_material({0.0f, 0.3f, 4.0f});
    material_simple lamber_yellow = create_lambertian_material({1.0f, 1.0f, 0.0f});

    const int length = 9;
    object_simple temp[length] =
    {
        create_box({0, -1, 0}, {100, 1, 100}, ground),
        create_sphere({0, 1, 0}, 1, normal),

        create_box({-10, 4, -5}, {3, 3, 3}, cloud),
        create_sphere({4, 4, -3}, 2, cloud),

        create_torus({4, 1, 0}, {0.70f, 0.2f}, normal),
        
        create_box({-40, 10, -80}, {8, 8, 8}, normal),

        create_box_frame({-2, 1, 7}, {1, 1, 1}, 0.2f, lamber_blue),
        create_cylinder({12, 0, 4}, 1, 2, lamber_yellow),
        create_pyramide({8, 0, 12}, 2, sun),
    };

    memcpy(objects, temp, sizeof(temp));

    return length;
}


// Vec3 lookfrom = Vec3(20, 1, 20);
// Vec3 lookat = Vec3(0, 4, 0);
// Vec3 vup = Vec3(0, 1, 0);
__device__ __host__ int build_scene_2(object_simple *objects)
{

    material_simple normal = create_normal_material();
    material_simple cloud = create_cloud_material({0.4f, 0.4f, 0.4f}, 2);
    material_simple ground = create_lambertian_material({0.0f, 0.5f, 0.0f});
    material_simple light = create_lambertian_material({10.0f, 10.0f, 10.0f});
    material_simple sun = create_light_material({1.0f, 1.0f, 1.0f});
    material_simple lamber_blue = create_lambertian_material({0.0f, 0.3f, 4.0f});
    material_simple lamber_yellow = create_lambertian_material({1.0f, 1.0f, 0.0f});
    material_simple lamber_gray = create_lambertian_material({0.7f, 0.7f, 0.7f});
    material_simple super_cloud = create_super_cloud_material({0.4f, 0.4f, 0.4f}, 2, 0.01f);
    material_simple super_cloud_2 = create_super_cloud_material({0.4f, 0.4f, 0.4f}, 0.3f, 0.5f);

    const int length = 11;
    object_simple temp[length] =
    {
        create_box({0, 100, 0}, {5, 5, 5}, sun),
        // create_box({0, 70, 0}, {5, 5, 5}, sun),
        create_box({0, -1, 0}, {100, 1, 100}, ground),
        create_sphere({0, 1, 0}, 1, normal),

        create_box({-10, 4, -5}, {3, 3, 3}, cloud),
        create_sphere({4, 4, -3}, 2, cloud),

        create_torus({4, 1, 0}, {0.70f, 0.2f}, normal),
        
        create_box({-40, 10, -80}, {8, 8, 8}, normal),

        create_box_frame({-2, 1, 7}, {1, 1, 1}, 0.2f, lamber_blue),
        create_cylinder({12, 0, 4}, 1, 2, lamber_yellow),
        create_pyramide({8, 0, 12}, 2, light),

        create_box({0, 40, 0}, {200, 10, 200}, super_cloud_2),
    };

    memcpy(objects, temp, sizeof(temp));

    return length;
}

// Vec3 lookfrom = Vec3(20, 1, 20);
// Vec3 lookat = Vec3(0, 10, 0);
// Vec3 vup = Vec3(0, 1, 0);
__device__ __host__ int build_scene_3(object_simple *objects)
{

    material_simple normal = create_normal_material();
    material_simple cloud = create_cloud_material({0.4f, 0.4f, 0.4f}, 2);
    material_simple ground = create_lambertian_material({0.0f, 0.5f, 0.0f});
    material_simple light = create_lambertian_material({10.0f, 10.0f, 10.0f});
    material_simple sun = create_light_material({1.0f, 1.0f, 1.0f});
    material_simple lamber_blue = create_lambertian_material({0.0f, 0.3f, 4.0f});
    material_simple lamber_yellow = create_lambertian_material({1.0f, 1.0f, 0.0f});
    material_simple lamber_gray = create_lambertian_material({0.7f, 0.7f, 0.7f});
    material_simple super_cloud = create_super_cloud_material({0.2f, 0.2f, 0.4f}, 0.2f, 0.5f);

    const int length = 2;
    object_simple temp[length] =
    {
        create_box({0, 100, 0}, {5, 5, 5}, sun),

        // create_sphere({-100, 0, -100}, 50, super_cloud),

        // create_box_frame({-2, 1, 7}, {1, 1, 1}, 0.2f, lamber_blue),

        create_box({0, 40, 0}, {200, 10, 200}, super_cloud),

        // create_box({0, -1, 0}, {100, 1, 100}, ground),
    };

    memcpy(objects, temp, sizeof(temp));

    return length;
}


// Vec3 lookfrom = Vec3(20, 1, 20);
// Vec3 lookat = Vec3(0, 1, 0);
// Vec3 vup = Vec3(0, 1, 0);
__device__ __host__ int build_scene_4(object_simple *objects)
{

    material_simple normal = create_normal_material();
    material_simple cloud = create_cloud_material({0.4f, 0.4f, 0.4f}, 2);
    material_simple ground = create_lambertian_material({0.0f, 0.5f, 0.0f});
    material_simple light = create_lambertian_material({10.0f, 10.0f, 10.0f});
    material_simple sun = create_light_material({1.0f, 1.0f, 1.0f});
    material_simple lamber_blue = create_lambertian_material({0.0f, 0.3f, 4.0f});
    material_simple lamber_yellow = create_lambertian_material({1.0f, 1.0f, 0.0f});
    material_simple lamber_gray = create_lambertian_material({0.7f, 0.7f, 0.7f});
    material_simple super_cloud = create_super_cloud_material({0.4f, 0.4f, 0.4f}, 0.2f, 0.5f);

    material_simple fire = create_fire_material({0.0f, 0.0f, 0.0f}, 15.0f);
    material_simple fire_1 = create_fire_material({0.0f, 0.0f, 0.0f}, 16.0f);
    material_simple fire_2 = create_fire_material({0.0f, 0.0f, 0.0f}, 17.0f);
    material_simple fire_3 = create_fire_material({0.0f, 0.0f, 0.0f}, 14.0f);
    material_simple fire_4 = create_fire_material({0.0f, 0.0f, 0.0f}, 13.0f);

    const int length = 6;
    object_simple temp[length] =
    {
        // create_box({0, 100, 0}, {5, 5, 5}, sun),

        // create_sphere({-100, 0, -100}, 50, super_cloud),

        // create_box_frame({-2, 1, 7}, {1, 1, 1}, 0.2f, lamber_blue),

        // create_box({0, 40, 0}, {200, 10, 200}, fire),

        create_box({-10, 11, -10}, {10, 10, 10}, fire),
        create_box({-20, 11, -80}, {10, 10, 10}, fire_1),
        create_box({-40, 11, -60}, {10, 10, 10}, fire_2),
        create_box({-60, 11, -40}, {10, 10, 10}, fire_3),
        create_box({-30, 11, -40}, {10, 10, 10}, fire_4),

        // create_box({0, 40, 0}, {200, 10, 200}, super_cloud),
        create_box({0, -1, 0}, {100, 1, 100}, ground),
    };

    memcpy(objects, temp, sizeof(temp));

    return length;
}


__device__ __host__ int build_scene_5(object_simple *objects)
{

    material_simple sun = create_light_material({1.0f, 1.0f, 1.0f});

    material_simple explosion = create_explosion_material(0.2f, 0.3f);

    const int length = 2;
    object_simple temp[length] =
    {
        create_box({0, 1000, 0}, {5, 5, 5}, sun),

        // create_sphere({-100, 0, -100}, 50, super_cloud),

        // create_box_frame({-2, 1, 7}, {1, 1, 1}, 0.2f, lamber_blue),

        // create_box({0, 40, 0}, {200, 10, 200}, fire),

        // create_box({0, 40, 0}, {200, 10, 200}, super_cloud),
        create_box({0, 0, 0}, {600, 600, 600}, explosion),
    };

    memcpy(objects, temp, sizeof(temp));

    return length;
}


