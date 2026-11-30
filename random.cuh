#pragma once

#include <curand_kernel.h>


__global__ void init_random_states(curandState *rand_states, int num_states, unsigned long long seed)
{
   int idx = blockIdx.x * blockDim.x + threadIdx.x;
   if (idx < num_states)
   {
      // Initialize each state with a unique seed based on index
      curand_init(seed + idx, 0, 0, &rand_states[idx]);
   }
}

__device__ float random_float(curandState *state) { return curand_uniform(state); }