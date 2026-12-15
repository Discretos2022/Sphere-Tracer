#pragma once

#include <cstdlib>
#include <iostream>
#include <fstream> 
#include <vector>

#define STB_IMAGE_WRITE_IMPLEMENTATION
#include "external/stb_image_write.h"

inline void writeImage(const std::vector<unsigned char> &image, int image_width, int image_height, const std::string &filename)
{
   const int channels = 3; // RGB
   if (stbi_write_png(filename.c_str(), image_width, image_height, channels, image.data(), image_width * channels))
   {
      std::cout << "Image saved successfully to " << filename << std::endl;
   }
   else
   {
      std::cerr << "Failed to save image to " << filename << std::endl;
   }
}

inline void build_video(const std::string path, const std::string &output_name)
{
   std::string script = "ffmpeg -framerate 30 -start_number 0 -i \"" + path + "\" -frames:v 200 -c:v libx264 -pix_fmt yuv420p -crf 10 " + output_name + ".mp4";
   system(script.c_str());
}

inline void write_resume_file(const std::string &output_name, int samples_per_pixels, int max_depth, float march_step, float light_march_step, float total_time)
{

   std::string filename = output_name + "_info.txt";

   std::ofstream file(filename);

   file << "Samples per pixels : " << samples_per_pixels << "\n";
   file << "Max depth          : " << max_depth          << "\n";
   file << "March step         : " << march_step         << "\n";
   file << "Light march step   : " << light_march_step   << "\n";
   file << "Rendering time     : " << total_time         << " SEC\n";

   file.close();
}