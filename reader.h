#pragma once

#include "external/tinyvdb/src/tinyvdb_io.h"
#include "external/tinyvdb/src/tinyvdb_volume.h"
#include "external/tinyvdb/src/tinyvdb_nanovdb.h"
#include <cstddef>
#include <cstdint>
#include <cstdio>
#include <string>
#include <sys/types.h>
#include <vector>
#include "config.h"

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

    density = &file.grids[config::density_grid_index];
    temperature = &file.grids[config::temperature_grid_index];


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