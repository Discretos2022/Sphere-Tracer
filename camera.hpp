

#include "reader.h"
#include "utils.h"
#include "vec3.h"
#include "tracer.h"
#include <chrono>
#include <cstdio>
#include <string>
#include "config.h"


class Camera
{

    public:

        int width;
        int height;
        int channels;

        double vfov = 35.0;

        Vec3 lookfrom = Vec3(config::lookfrom_x, config::lookfrom_y, config::lookfrom_z);
        Vec3 lookat = Vec3(config::lookat_x, config::lookat_y, config::lookat_z);
        Vec3 vup = Vec3(0, 1, 0);

        Camera(Vec3 center, int width, int height, int channels)
            : camera_center(center), width(width), height(height), channels(channels)
        {
            initialize();
        }


        void render(std::vector<unsigned char> &image, Grids grids)
        {

            auto start = std::chrono::high_resolution_clock::now();

            renderPixels(image.data(), width, height, camera_center.x(), camera_center.y(), camera_center.z(),
                pixel00_loc.x(), pixel00_loc.y(), pixel00_loc.z(), pixel_delta_u.x(), pixel_delta_u.y(), pixel_delta_u.z(),
                pixel_delta_v.x(), pixel_delta_v.y(), pixel_delta_v.z(), samples_per_pixels, max_depth,
                grids.density, grids.density_size, grids.temperature, grids.temperature_size);

            const auto elpased = std::chrono::high_resolution_clock::now() - start;

            auto sec = std::chrono::duration_cast<std::chrono::seconds>(elpased);

            std::cout << "Rendering Time : " << std::to_string(sec.count()) << " sec \n";

        }


        void change_position(Vec3 position)
        {
            lookfrom = position;
            this->initialize();
        }

        void move(Vec3 offset)
        {
            lookfrom += offset;
            lookat += offset;
            this->initialize();
        }

        void set_samples_per_pixels(int samples_per_pixels)
        {
            this->samples_per_pixels = samples_per_pixels;
        }

        void set_max_depth(int max_depth)
        {
            this->max_depth = max_depth;
        }



    private:

        Vec3 camera_center;
        Vec3 pixel00_loc;
        Vec3 pixel_delta_u;
        Vec3 pixel_delta_v;
        Vec3 u, v, w;

        int samples_per_pixels = 1024;
        int max_depth = 5;


        void initialize()
        {
            camera_center = lookfrom;

            // Determine viewport dimensions
            auto focal_length = (lookfrom - lookat).length();
            auto theta = utils::degrees_to_radians(vfov);
            auto h = tan(theta / 2);

            auto viewport_height = 2 * h * focal_length;
            auto viewport_width = viewport_height * (double(width) / height);

            // Compute camera basis vectors
            w = unit_vector(lookfrom - lookat);
            u = unit_vector(cross(vup, w));
            v = cross(w, u);

            // Calculate the vectors across the horizontal and down the vertical viewport edges
            auto viewport_u = viewport_width * u;
            auto viewport_v = viewport_height * -v;

            // Calculate the horizontal and vertical delta vectors from pixel to pixel
            pixel_delta_u = viewport_u / width;
            pixel_delta_v = viewport_v / height;

            // Calculate the location of the upper left pixel
            auto viewport_upper_left = camera_center - (focal_length * w) - viewport_u / 2 - viewport_v / 2;
            pixel00_loc = viewport_upper_left + 0.5 * (pixel_delta_u + pixel_delta_v);
        }




};