
seq:
	nvcc main.cpp tracer.cu \
		-I./external/tinyvdb/include \
		-L./external/tinyvdb/build \
		-o DiscTracer \
		-lSDL2 \
        -ltinyvdb \
		-ltinyvdb_nanovdb