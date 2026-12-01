#include <SDL2/SDL_events.h>
#include <SDL2/SDL_keycode.h>
#include <cstdio>
#include <iostream>
#include <SDL2/SDL.h>
#include <vector>
#include "window.hpp"
#include "camera.hpp"
#include "reader.h"


int main()
{

    std::cout << "Disc Tracer 1.0" << "\n";

    // FILE *f = fopen("explosion_density.dtv", "rb");

    // std::vector<float> values;
    // int length = 0;

    // readVolumeHeader(f, values, length);

    // fclose(f);

    // for (int i = 0; i < length; i++) {
    //     printf("%f\n", values[i]);
    // }



    Window window;
    Camera camera({0,0,0}, 800, 600, 3);

    if (!window.initialize())
    {
        return -1;
    }

    bool running = true;

    std::vector<unsigned char> image;
    for (int i = 0; i < 800 * 600; i++)
    {
        image.push_back(0);
        image.push_back(255);
        image.push_back(255);
    }

    camera.render(image);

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
                camera.set_samples_per_pixels(1024);
                camera.set_max_depth(5);
                camera.render(image);
            }

            if (event.type == SDL_KEYDOWN && event.key.keysym.sym == SDLK_UP)
            {
                camera.set_samples_per_pixels(FAST_SAMPLES_PER_PIXELS);
                camera.set_max_depth(FAST_MAX_DEPTH);
                camera.move(-Vec3{0,0,SENSITIVITY});
                camera.render(image);
            }

            if (event.type == SDL_KEYDOWN && event.key.keysym.sym == SDLK_DOWN)
            {
                camera.set_samples_per_pixels(FAST_SAMPLES_PER_PIXELS);
                camera.set_max_depth(FAST_MAX_DEPTH);
                camera.move(Vec3{0,0,SENSITIVITY});
                camera.render(image);
            }

            if (event.type == SDL_KEYDOWN && event.key.keysym.sym == SDLK_LEFT)
            {
                camera.set_samples_per_pixels(FAST_SAMPLES_PER_PIXELS);
                camera.set_max_depth(FAST_MAX_DEPTH);
                camera.move(-Vec3{SENSITIVITY,0,0});
                camera.render(image);
            }

            if (event.type == SDL_KEYDOWN && event.key.keysym.sym == SDLK_RIGHT)
            {
                camera.set_samples_per_pixels(FAST_SAMPLES_PER_PIXELS);
                camera.set_max_depth(FAST_MAX_DEPTH);
                camera.move(Vec3{SENSITIVITY,0,0});
                camera.render(image);
            }

            if (event.type == SDL_KEYDOWN && event.key.keysym.sym == SDLK_w)
            {
                camera.set_samples_per_pixels(FAST_SAMPLES_PER_PIXELS);
                camera.set_max_depth(FAST_MAX_DEPTH);
                camera.move(Vec3{0,SENSITIVITY,0});
                camera.render(image);
            }

            if (event.type == SDL_KEYDOWN && event.key.keysym.sym == SDLK_s)
            {
                camera.set_samples_per_pixels(FAST_SAMPLES_PER_PIXELS);
                camera.set_max_depth(FAST_MAX_DEPTH);
                camera.move(-Vec3{0,SENSITIVITY,0});
                camera.render(image);
            }

    
        }

        window.update(image);
        window.present();

    }

    
    
    std::cout << "Disc Tracer Exited !" << "\n";

}
