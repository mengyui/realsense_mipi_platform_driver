#! /usr/bin/env bash

# usage: copy-from-source-tree.sh path-to-patched-src

# check the args
if [ "$#" -ne 1 ]; then
    echo "Usage: $0 path-to-patched-src"
    exit 1
fi

ROOT_DIR=$(dirname $(dirname $(realpath $0)))
SRC_DIR=$(realpath $1)
TARGET_DIR="${ROOT_DIR}/src"

echo "Copying files from $SRC_DIR to $TARGET_DIR"

cp ${SRC_DIR}/nvidia-oot/include/media/max9295.h ${TARGET_DIR}/rs_max9295.h
cp ${SRC_DIR}/nvidia-oot/drivers/media/i2c/max9295.c ${TARGET_DIR}/rs_max9295.c

cp ${SRC_DIR}/nvidia-oot/include/media/max96717.h ${TARGET_DIR}/rs_max96717.h
cp ${SRC_DIR}/nvidia-oot/drivers/media/i2c/max96717.c ${TARGET_DIR}/rs_max96717.c

cp ${SRC_DIR}/nvidia-oot/include/media/max9296.h ${TARGET_DIR}/rs_max9296.h
cp ${SRC_DIR}/nvidia-oot/drivers/media/i2c/max9296.c ${TARGET_DIR}/rs_max9296.c

cp ${SRC_DIR}/nvidia-oot/include/media/max96712.h ${TARGET_DIR}/rs_max96712.h
cp ${SRC_DIR}/nvidia-oot/drivers/media/i2c/max96712.c ${TARGET_DIR}/rs_max96712.c

cp ${SRC_DIR}/nvidia-oot/include/media/max96724.h ${TARGET_DIR}/rs_max96724.h
cp ${SRC_DIR}/nvidia-oot/drivers/media/i2c/max96724.c ${TARGET_DIR}/rs_max96724.c

cp ${SRC_DIR}/nvidia-oot/drivers/media/i2c/d4xx.h ${TARGET_DIR}/
cp ${SRC_DIR}/nvidia-oot/drivers/media/i2c/d4xx_desc.c ${TARGET_DIR}/
cp ${SRC_DIR}/nvidia-oot/drivers/media/i2c/d4xx_desc.h ${TARGET_DIR}/
cp ${SRC_DIR}/nvidia-oot/drivers/media/i2c/d4xx_main.c ${TARGET_DIR}/

find ${TARGET_DIR} -type f \( -name '*.c' -o -name '*.h' \) -exec sed -i '' -E 's|<media/(max9[0-9]+\.h)>|"rs_\1"|g' {} +

pushd ${SRC_DIR}/nvidia-oot/
git add drivers/media/i2c/max9295.c
git add drivers/media/i2c/max9296.c
git add drivers/media/i2c/max96712.c
git add drivers/media/i2c/max96717.c
git add drivers/media/i2c/max96724.c
git add include/media/max9295.h
git add include/media/max9296.h
git add include/media/max96712.h
git add include/media/max96717.h
git add include/media/max96724.h
git add drivers/media/i2c/d4xx.h
git add drivers/media/i2c/d4xx_desc.c
git add drivers/media/i2c/d4xx_desc.h
git add drivers/media/i2c/d4xx_main.c

git add include/media/gmsl-link.h
git add drivers/media/i2c/Makefile

git diff >${ROOT_DIR}/patches/nvidia-oot.patch

git restore --staged .
popd

if [ -d "${SRC_DIR}/kernel/kernel-noble-src" ]; then
    pushd ${SRC_DIR}/kernel/kernel-noble-src
    git add arch/arm64/boot/dts/nvidia/Makefile
    git diff >${ROOT_DIR}/patches/kernel-noble.patch
    git restore --staged .
    popd
fi
if [ -d "${SRC_DIR}/kernel/kernel-jammy-src" ]; then
    pushd ${SRC_DIR}/kernel/kernel-jammy-src
    git diff >${ROOT_DIR}/patches/kernel-jammy.patch
    popd
fi
echo "Done"
