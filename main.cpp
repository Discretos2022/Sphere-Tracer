/**
 * Disc Tracer 1.0
 * Created by Joshua Siedel
 * Copyright © 2026 Joshua Siedel
 */

#include <SDL2/SDL_events.h>
#include <SDL2/SDL_keycode.h>
#include <algorithm>
#include <cstddef>
#include <cstdint>
#include <cstdio>
#include <filesystem>
#include <iostream>
#include <SDL2/SDL.h>
#include <string>
#include <vector>
#include "config.h"
#include "window.hpp"
#include "camera.hpp"
#include "reader.h"
#include "writer.h"


int main()
{

    std::cout << "Disc Tracer 1.0" << "\n";


    if (config::render_mode == RenderMode::VIDEO)
    {
        std::vector<std::filesystem::path> files;
    
        for (const auto &entry : std::filesystem::directory_iterator(config::folder_path))
        {
            files.push_back(entry.path());
        }
    
        std::sort(files.begin(), files.end());
        
        auto start = std::chrono::high_resolution_clock::now();
    
        int counter = 0;
        for (const auto &entry : files)
        {
    
            printf("Working with %s\n", entry.c_str());
    
            uint8_t *nano_density = nullptr;
            uint8_t *nano_temperature = nullptr;
    
            size_t density_size = 0;
            size_t temperature_size = 0;
    
            int result = read_grids(entry.c_str(), &nano_density, &density_size, &nano_temperature, &temperature_size);
            if (result != 0) { return -1; }
    
            Grids grids{};
            grids.density = nano_density;
            grids.density_size = density_size;
            grids.temperature = nano_temperature;
            grids.temperature_size = temperature_size;
    
            int width = 800;
            int height = 600;
    
            Camera camera({0,0,0}, width, height, 3);
    
            bool running = true;
    
            std::vector<unsigned char> image;
            for (int i = 0; i < width * height; i++)
            {
                image.push_back(0);
                image.push_back(0);
                image.push_back(0);
            }
    
            camera.set_samples_per_pixels(config::samples_per_pixels);
            camera.set_max_depth(config::max_depth);
            camera.render(image, grids);
    
            writeImage(image, width, height, config::output_name + std::to_string(counter) + ".png");
    
            counter++;
        
        }

        const auto elpased = std::chrono::high_resolution_clock::now() - start;
        auto sec = std::chrono::duration_cast<std::chrono::seconds>(elpased);

        build_video(config::output_name + std::string("%d.png"), config::video_name);
        write_resume_file(config::video_name, config::samples_per_pixels, config::max_depth, config::volume_march_step_size, config::light_march_step_size, sec.count());
    
        std::cout << "Disc Tracer Exited !" << "\n";
        return 0;
    }


    if (config::render_mode == RenderMode::IMAGE)
    {

        uint8_t *nano_density = nullptr;
        uint8_t *nano_temperature = nullptr;

        size_t density_size = 0;
        size_t temperature_size = 0;

        Grids grids{};
        if (config::vdb_path != std::string("")) {
            int result = read_grids(config::vdb_path, &nano_density, &density_size, &nano_temperature, &temperature_size);
            if (result != 0) { return -1; }

            grids.density = nano_density;
            grids.density_size = density_size;
            grids.temperature = nano_temperature;
            grids.temperature_size = temperature_size;
        }

        auto start = std::chrono::high_resolution_clock::now();

        int width = 800;
        int height = 600;

        Camera camera({0,0,0}, width, height, 3);

        bool running = true;

        std::vector<unsigned char> image;
        for (int i = 0; i < width * height; i++)
        {
            image.push_back(0);
            image.push_back(0);
            image.push_back(0);
        }

        camera.set_samples_per_pixels(config::samples_per_pixels);
        camera.set_max_depth(config::max_depth);
        camera.render(image, grids);

        writeImage(image, width, height, config::output_image + std::string(".png"));

        const auto elpased = std::chrono::high_resolution_clock::now() - start;
        auto sec = std::chrono::duration_cast<std::chrono::seconds>(elpased);

        write_resume_file(config::output_image, config::samples_per_pixels, config::max_depth, config::volume_march_step_size, config::light_march_step_size, sec.count());

        std::cout << "Disc Tracer Exited !" << "\n";
        return 0;

    }

    

    uint8_t *nano_density = nullptr;
    uint8_t *nano_temperature = nullptr;

    size_t density_size = 0;
    size_t temperature_size = 0;

    int result = read_grids("res/explosion.vdb", &nano_density, &density_size, &nano_temperature, &temperature_size);
    if (result != 0) { return -1; }

    Grids grids{};
    grids.density = nano_density;
    grids.density_size = density_size;
    grids.temperature = nano_temperature;
    grids.temperature_size = temperature_size;


    int width = 800;
    int height = 600;

    Window window;
    Camera camera({0,0,0}, width, height, 3);

    if (!window.initialize(800, 600, width, height))
    {
        return -1;
    }

    bool running = true;

    std::vector<unsigned char> image;
    for (int i = 0; i < width * height; i++)
    {
        image.push_back(0);
        image.push_back(0);
        image.push_back(0);
    }

    window.update(image, width, height);
    window.present();

    camera.set_samples_per_pixels(config::samples_per_pixels);
    camera.set_max_depth(config::max_depth);
    camera.render(image, grids);

    // writeImage(image, width, height, "output/a_explosion.png");
    // return 16;

    float SENSITIVITY = 0.5f;

    float FAST_SAMPLES_PER_PIXELS = 1.0f;
    float FAST_MAX_DEPTH = 3.0f;

    while (running) {
        
        SDL_Event event;
    
        while(window.pollEvent(event)) {
    
            if (event.type == SDL_QUIT || (event.type == SDL_KEYDOWN && event.key.keysym.sym == SDLK_ESCAPE))
            {
                running = false;
            }

            if (event.type == SDL_KEYUP && event.key.keysym.sym == SDLK_SPACE)
            {
                camera.set_samples_per_pixels(config::samples_per_pixels);
                camera.set_max_depth(config::max_depth);
                camera.render(image, grids);
            }

            if (event.type == SDL_KEYDOWN && event.key.keysym.sym == SDLK_UP)
            {
                camera.set_samples_per_pixels(FAST_SAMPLES_PER_PIXELS);
                camera.set_max_depth(FAST_MAX_DEPTH);
                camera.move(-Vec3{0,0,SENSITIVITY});
                camera.render(image, grids);
            }

            if (event.type == SDL_KEYDOWN && event.key.keysym.sym == SDLK_DOWN)
            {
                camera.set_samples_per_pixels(FAST_SAMPLES_PER_PIXELS);
                camera.set_max_depth(FAST_MAX_DEPTH);
                camera.move(Vec3{0,0,SENSITIVITY});
                camera.render(image, grids);
            }

            if (event.type == SDL_KEYDOWN && event.key.keysym.sym == SDLK_LEFT)
            {
                camera.set_samples_per_pixels(FAST_SAMPLES_PER_PIXELS);
                camera.set_max_depth(FAST_MAX_DEPTH);
                camera.move(-Vec3{SENSITIVITY,0,0});
                camera.render(image, grids);
            }

            if (event.type == SDL_KEYDOWN && event.key.keysym.sym == SDLK_RIGHT)
            {
                camera.set_samples_per_pixels(FAST_SAMPLES_PER_PIXELS);
                camera.set_max_depth(FAST_MAX_DEPTH);
                camera.move(Vec3{SENSITIVITY,0,0});
                camera.render(image, grids);
            }

            if (event.type == SDL_KEYDOWN && event.key.keysym.sym == SDLK_w)
            {
                camera.set_samples_per_pixels(FAST_SAMPLES_PER_PIXELS);
                camera.set_max_depth(FAST_MAX_DEPTH);
                camera.move(Vec3{0,SENSITIVITY,0});
                camera.render(image, grids);
            }

            if (event.type == SDL_KEYDOWN && event.key.keysym.sym == SDLK_s)
            {
                camera.set_samples_per_pixels(FAST_SAMPLES_PER_PIXELS);
                camera.set_max_depth(FAST_MAX_DEPTH);
                camera.move(-Vec3{0,SENSITIVITY,0});
                camera.render(image, grids);
            }

    
        }

        window.update(image, width, height);
        window.present();

    }

    
    
    std::cout << "Disc Tracer Exited !" << "\n";

}
