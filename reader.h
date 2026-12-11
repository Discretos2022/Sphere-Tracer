#pragma once

#include "external/tinyvdb/src/tinyvdb_io.h"
#include "external/tinyvdb/src/tinyvdb_volume.h"
#include "external/tinyvdb/src/tinyvdb_nanovdb.h"
#include <arm_neon.h>
#include <cstddef>
#include <cstdint>
#include <cstdio>
#include <string>
#include <sys/types.h>
#include <vector>

inline void readVolumeHeader(FILE *f, std::vector<float> &values, int &length)
{

    float32_t dim_x = 0;
    float32_t dim_y = 0;
    float32_t dim_z = 0;

    ;

    fread(&dim_x, sizeof(float32_t), 1, f);
    fread(&dim_y, sizeof(float32_t), 1, f);
    fread(&dim_z, sizeof(float32_t), 1, f);

    printf("%f\n", dim_x);
    printf("%f\n", dim_y);
    printf("%f\n", dim_z);

    const size_t n = dim_x * dim_y * dim_z;

    values.resize(n);

    fread(values.data(), sizeof(float), n, f);

    length = n;

}

struct Grids
{
    u_int8_t *density;
    size_t density_size;

    u_int8_t *temperature;
    size_t temperature_size;
};

inline int read_grids(const char *path, uint8_t **nano_density, size_t *density_size, uint8_t **nano_temperature, size_t *temperature_size)
{

    *nano_density = nullptr;
    *nano_temperature = nullptr;

    *density_size = 0;
    *temperature_size = 0;


    tvdb_file_t file = {0};
    tvdb_error_t err = {};

    tvdb_status_t st = tvdb_file_open(&file, path, NULL, &err);
    if (st != TVDB_OK) {
        printf("Error : %s\n", err.message);
        return -1;
    }

    st = tvdb_read_all_grids(&file, &err);
    if (st != TVDB_OK) {
        printf("Error : %s\n", err.message);
        return -1;
    }

    for (size_t i = 0; i < tvdb_grid_count(&file); i++) {
        printf("Grid: %s  Type: %s\n", tvdb_grid_name(&file, i), tvdb_grid_type_name(&file, i));
    }

    tvdb_grid_t *density = nullptr;
    tvdb_grid_t *temperature = nullptr;

    density = &file.grids[0];
    temperature = &file.grids[1];


    st = tvdb_grid_to_nanovdb_float(density, nano_density, density_size, &err);
    if (st != TVDB_OK) {
        printf("Error : %s\n", err.message);
        return -1;
    }

    st = tvdb_grid_to_nanovdb_float(temperature, nano_temperature, temperature_size, &err);
    if (st != TVDB_OK) {
        printf("Error : %s\n", err.message);
        return -1;
    }
    
    tvdb_file_close(&file);

    return 0;
}