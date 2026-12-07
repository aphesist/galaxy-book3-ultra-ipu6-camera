#!/bin/bash
# Compiles PipeWire 1.6.11's libcamera plugin with restart-after-renegotiation.patch applied
# (src/ already has it). Only writes into ./build; installing is install.sh.
set -e
cd "$(dirname "$0")"
INC="$(pkg-config --cflags libspa-0.2 libcamera)"
mkdir -p build; : > build/config.h
gcc -O2 -fPIC -Ibuild $INC -c src/libcamera.c -o build/libcamera.o
for f in libcamera-manager libcamera-device libcamera-source; do
    g++ -O2 -fPIC -std=c++20 -Ibuild $INC -c "src/$f.cpp" -o "build/$f.o"
done
g++ -shared build/*.o -o build/libspa-libcamera.so $(pkg-config --libs libcamera) -lpthread
echo "built: $PWD/build/libspa-libcamera.so"
