#pragma once

#include <iostream>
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