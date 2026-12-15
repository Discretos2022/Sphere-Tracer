#pragma once
/**
 * Ce fichier sert à centraliser les configurations pour les différents rendus
 */

 #include <cstdint>


enum class RenderMode : uint8_t
{
    WINDOW,     // SDL Window
    IMAGE,      // PNG File
    VIDEO,      // MP4 File
};


// Config pour rendre la scène 1 : Les SDF
// namespace config
// {

//     // Scene
//     const int scene_index = 1;

//     // Precision
//     const int samples_per_pixels = 1024;
//     const int max_depth = 5;
//     const float volume_march_step_size = 0.1f;
//     const float light_march_step_size = 1.0f * 10.0f;

//     // Sky Color
//     const bool black = false;

//     // Volume Parametres
//     const float henyey_greenstein_g = 0.3f;
//     const float temperature_factor = 400.0f;

//     // Camera
//     const float lookfrom_x = 20;
//     const float lookfrom_y = 4;
//     const float lookfrom_z = 20;
//     const float lookat_x = 0;
//     const float lookat_y = 0;
//     const float lookat_z = 0;

//     // Render Mode
//     const RenderMode render_mode = RenderMode::IMAGE;

//     // render_mode == RenderMode::VIDEO
//     inline const char* folder_path = "res/ground_explosion_VDB/";
//     inline const char* output_name = "output/ground_explosion_";
//     inline const char* video_name = "ground_explosion";

//     // render_mode == RenderMode::IMAGE
//     inline const char* vdb_path = "";
//     inline const char* output_image = "scene_1";

//     const int density_grid_index = 0;
//     const int temperature_grid_index = 1;

// }


// Config pour rendre la scène 2 : Les SDF... et des nuages ?
// namespace config
// {

//     // Scene
//     const int scene_index = 2;

//     // Precision
//     const int samples_per_pixels = 1024;
//     const int max_depth = 5;
//     const float volume_march_step_size = 0.5f;
//     const float light_march_step_size = 0.5f * 2.0f;

//     // Sky Color
//     const bool black = false;

//     // Volume Parametres
//     const float henyey_greenstein_g = 0.3f;
//     const float temperature_factor = 400.0f;

//     // Camera
//     const float lookfrom_x = 20;
//     const float lookfrom_y = 1;
//     const float lookfrom_z = 20;
//     const float lookat_x = 0;
//     const float lookat_y = 4;
//     const float lookat_z = 0;

//     // Render Mode
//     const RenderMode render_mode = RenderMode::IMAGE;

//     // render_mode == RenderMode::VIDEO
//     inline const char* folder_path = "res/ground_explosion_VDB/";
//     inline const char* output_name = "output/ground_explosion_";
//     inline const char* video_name = "ground_explosion";

//     // render_mode == RenderMode::IMAGE
//     inline const char* vdb_path = "";
//     inline const char* output_image = "scene_2";

//     const int density_grid_index = 0;
//     const int temperature_grid_index = 1;

// }


// Config pour rendre la scène 3 : Les Nuages !
// namespace config
// {

//     // Scene
//     const int scene_index = 3;

//     // Precision
//     const int samples_per_pixels = 1;
//     const int max_depth = 1;
//     const float volume_march_step_size = 1.0f;
//     const float light_march_step_size = 1.0f * 10.0f;

//     // Sky Color
//     const bool black = false;

//     // Volume Parametres
//     const float henyey_greenstein_g = 0.3f;
//     const float temperature_factor = 400.0f;

//     // Camera
//     const float lookfrom_x = 20;
//     const float lookfrom_y = 1;
//     const float lookfrom_z = 20;
//     const float lookat_x = 0;
//     const float lookat_y = 10;
//     const float lookat_z = 0;

//     // Render Mode
//     const RenderMode render_mode = RenderMode::IMAGE;

//     // render_mode == RenderMode::VIDEO
//     inline const char* folder_path = "res/ground_explosion_VDB/";
//     inline const char* output_name = "output/ground_explosion_";
//     inline const char* video_name = "ground_explosion";

//     // render_mode == RenderMode::IMAGE
//     inline const char* vdb_path = "";
//     inline const char* output_image = "scene_3";

//     const int density_grid_index = 0;
//     const int temperature_grid_index = 1;

// }


// Config pour rendre la scène 4 : FIRE !
// namespace config
// {

//     // Scene
//     const int scene_index = 4;

//     // Precision
//     const int samples_per_pixels = 1024;
//     const int max_depth = 2;
//     const float volume_march_step_size = 0.1f;
//     const float light_march_step_size = 0.0f;

//     // Sky Color
//     const bool black = true;

//     // Volume Parametres
//     const float henyey_greenstein_g = 0.3f;
//     const float temperature_factor = 400.0f;

//     // Camera
//     const float lookfrom_x = 20;
//     const float lookfrom_y = 1;
//     const float lookfrom_z = 20;
//     const float lookat_x = 0;
//     const float lookat_y = 5;
//     const float lookat_z = 0;

//     // Render Mode
//     const RenderMode render_mode = RenderMode::IMAGE;

//     // render_mode == RenderMode::VIDEO
//     inline const char* folder_path = "res/ground_explosion_VDB/";
//     inline const char* output_name = "output/ground_explosion_";
//     inline const char* video_name = "ground_explosion";

//     // render_mode == RenderMode::IMAGE
//     inline const char* vdb_path = "";
//     inline const char* output_image = "scene_4";

//     const int density_grid_index = 0;
//     const int temperature_grid_index = 1;

// }


// Config pour rendre ground_explosion
// namespace config
// {

//     // Scene
//     const int scene_index = 5;

//     // Precision
//     const int samples_per_pixels = 1;
//     const int max_depth = 1;
//     const float volume_march_step_size = 2.0f;
//     const float light_march_step_size = 2.0f * 10.0f;

//     // Sky Color
//     const bool black = true;

//     // Volume Parametres
//     const float henyey_greenstein_g = 0.3f;
//     const float temperature_factor = 400.0f;

//     // Camera
//     const float lookfrom_x = 0;
//     const float lookfrom_y = 100;
//     const float lookfrom_z = 700;
//     const float lookat_x = 200;
//     const float lookat_y = 100;
//     const float lookat_z = 0;

//     // Render Mode
//     const RenderMode render_mode = RenderMode::VIDEO;

//     // render_mode == RenderMode::VIDEO
//     inline const char* folder_path = "res/ground_explosion_VDB/";
//     inline const char* output_name = "output/ground_explosion_";
//     inline const char* video_name = "ground_explosion";

//     // render_mode == RenderMode::IMAGE
//     inline const char* vdb_path = "";
//     inline const char* output_image = "";

//     const int density_grid_index = 0;
//     const int temperature_grid_index = 1;

// }


// Config pour rendre aerial_explosion
// namespace config
// {

//     // Scene
//     const int scene_index = 5;

//     // Precision
//     const int samples_per_pixels = 1;
//     const int max_depth = 1;
//     const float volume_march_step_size = 2.0f;
//     const float light_march_step_size = 2.0f * 10.0f;

//     // Sky Color
//     const bool black = true;

//     // Volume Parametres
//     const float henyey_greenstein_g = 0.3f;
//     const float temperature_factor = 400.0f;

//     // Camera
//     const float lookfrom_x = 0;
//     const float lookfrom_y = 100;
//     const float lookfrom_z = 1500;
//     const float lookat_x = 200;
//     const float lookat_y = 350;
//     const float lookat_z = 0;

//     // Render Mode
//     const RenderMode render_mode = RenderMode::VIDEO;

//     // render_mode == RenderMode::VIDEO
//     inline const char* folder_path = "res/aerial_explosion_VDB/";
//     inline const char* output_name = "output/aerial_explosion_";
//     inline const char* video_name = "aerial_explosion";

//     // render_mode == RenderMode::IMAGE
//     inline const char* vdb_path = "";
//     inline const char* output_image = "";

//     const int density_grid_index = 0;
//     const int temperature_grid_index = 2;

// }


// Config pour rendre le logo ISC
namespace config
{

    // Scene
    const int scene_index = 5;

    // Precision
    const int samples_per_pixels = 1;
    const int max_depth = 1;
    const float volume_march_step_size = 2.0f;
    const float light_march_step_size = 2.0f * 10.0f;

    // Sky Color
    const bool black = true;

    // Volume Parametres
    const float henyey_greenstein_g = 0.3f;
    const float temperature_factor = 500.0f;

    // Camera
    const float lookfrom_x = -300;
    const float lookfrom_y = 30;
    const float lookfrom_z = 70;
    const float lookat_x = 0;
    const float lookat_y = 30;
    const float lookat_z = 70;

    // Render Mode
    const RenderMode render_mode = RenderMode::VIDEO;

    // render_mode == RenderMode::VIDEO
    inline const char* folder_path = "res/isc_explosion_VDB/";
    inline const char* output_name = "output/isc_explosion_";
    inline const char* video_name = "isc_explosion";

    // render_mode == RenderMode::IMAGE
    inline const char* vdb_path = "";
    inline const char* output_image = "";

    const int density_grid_index = 1;
    const int temperature_grid_index = 3;

}
