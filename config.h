#pragma once
/**
 * Ce fichier sert à centraliser les configurations pour les différents rendus
 */

 #include <cstdint>

enum class RenderMode : uint8_t
{
    WINDOW,
    FILE,
    VIDEO,
};


// Config pour rendre aerial_explosion
namespace config
{

    // Precision
    const int samples_per_pixels = 1;
    const int max_depth = 1;
    const float volume_march_step_size = 2.0f;
    const float light_march_step_size = 2.0f * 10.0f;

    // Sky Color
    const bool black = true;

    // Volume Parametres
    const float henyey_greenstein_g = 0.3f;
    const float temperature_factor = 400.0f;

    // Camera
    const float lookfrom_x = 0;
    const float lookfrom_y = 100;
    const float lookfrom_z = 1500;
    const float lookat_x = 200;
    const float lookat_y = 350;
    const float lookat_z = 0;

    // Permet de selectionner le mode de rendu
    // 0 : Rendu dans une fenetre SDL
    // 1 : Rendu dans un fichier .png
    // 2 : Rendu sur une liste de .vdb pour faire une video
    const RenderMode render_mode = RenderMode::VIDEO;

    // render_mode == RenderMode::VIDEO
    inline const char* folder_path = "res/aerial_explosion_VDB/";
    inline const char* output_name = "output/aerial_explosion_";
    inline const char* video_name = "aerial_explosion";

    const int density_grid_index = 0;
    const int temperature_grid_index = 2;

}


// Config pour rendre le logo ISC
// namespace config
// {

//     // Precision
//     const int samples_per_pixels = 1;
//     const int max_depth = 1;
//     const float volume_march_step_size = 2.0f;
//     const float light_march_step_size = 2.0f * 10.0f;

//     // Sky Color
//     const bool black = true;

//     // Volume Parametres
//     const float henyey_greenstein_g = 0.3f;
//     const float temperature_factor = 500.0f;

//     // Camera
//     const float lookfrom_x = -300;
//     const float lookfrom_y = 30;
//     const float lookfrom_z = 70;
//     const float lookat_x = 0;
//     const float lookat_y = 30;
//     const float lookat_z = 70;

//     // Permet de selectionner le mode de rendu
//     // 0 : Rendu dans une fenetre SDL
//     // 1 : Rendu dans un fichier .png
//     // 2 : Rendu sur une liste de .vdb pour faire une video
//     const RenderMode render_mode = RenderMode::VIDEO;

//     // render_mode == RenderMode::VIDEO
//     inline const char* folder_path = "res/isc_explosion_VDB/";
//     inline const char* output_name = "output/isc_explosion_";
//     inline const char* video_name = "isc_explosion";

//     const int density_grid_index = 1;
//     const int temperature_grid_index = 3;

// }
