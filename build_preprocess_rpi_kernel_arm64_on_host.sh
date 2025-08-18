#!/bin/bash

echo "configure build output path"

KERNEL_TOP_PATH="$( cd "$(dirname "$0")" ; pwd -P )"
OUTPUT="$KERNEL_TOP_PATH/out"
echo "$OUTPUT"

KERNEL=kernel8
BUILD_LOG="$KERNEL_TOP_PATH/rpi_preproccess_build_log.txt"

PREPROCESS_FILE=$1
echo "build preprocessed file: $PREPROCESS_FILE"

echo "move kernel source"
cd linux

echo "make defconfig"
# make O=$OUTPUT ARCH=arm64 CROSS_COMPILE=aarch64-linux-gnu- bcm2711_defconfig
# gcc-12
make O=$OUTPUT ARCH=arm64 CROSS_COMPILE=aarch64-linux-gnu- CC=aarch64-linux-gnu-gcc-12 bcm2711_defconfig

# added by chris.choe : to replace local version
sed -i 's/CONFIG_LOCALVERSION=\"-v8\"/CONFIG_LOCALVERSION=\"-v8-l6b58-rpi\"/g' $OUTPUT/.config

#echo "kernel build"
# make $PREPROCESS_FILE O=$OUTPUT ARCH=arm64 CROSS_COMPILE=aarch64-linux-gnu- Image modules dtbs -j10 2>&1 | tee $BUILD_LOG
# gcc-12
make $PREPROCESS_FILE O=$OUTPUT ARCH=arm64 CROSS_COMPILE=aarch64-linux-gnu- CC=aarch64-linux-gnu-gcc-12 Image modules dtbs -j10 2>&1 | tee $BUILD_LOG
