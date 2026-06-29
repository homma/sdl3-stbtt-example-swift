#!/bin/sh -x

ROOT_DIR=$(dirname $0)/..

cd ${ROOT_DIR}

if [ ! -e stb ]; then
	git clone --depth 1 https://github.com/nothings/stb.git
fi

SDL3_INC="-Xcc -I$(brew --prefix sdl3)/include/"
SDL3_LIB="-Xlinker -L$(brew --prefix sdl3)/lib"
SDL3_OPT="${SDL3_INC} ${SDL3_LIB}"

STBTT_INC="-Xcc -I."
STBTT_OPT=${STBTT_INC}

swift build -c release ${SDL3_OPT} ${STBTT_OPT}
