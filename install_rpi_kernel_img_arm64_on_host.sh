#!/bin/bash

KERNEL_TOP_PATH="$( cd "$(dirname "$0")" ; pwd -P )"
OUTPUT="$KERNEL_TOP_PATH/out"
echo "$OUTPUT"

KERNEL=kernel8
DATE_TIME=`date "+%Y%m%d_%H%M%S"`
# need to set your path
BOOTFS=/media/chris/bootfs
ROOTFS=/media/chris/rootfs

cd linux

#make O=$OUTPUT modules_install
# /media/chris/rootfs
# sudo env PATH=$PATH make -j10 O=$OUTPUT ARCH=arm64 CROSS_COMPILE=aarch64-linux-gnu- INSTALL_MOD_PATH=$ROOTFS modules_install
# gcc-12
sudo env PATH=$PATH make -j10 O=$OUTPUT ARCH=arm64 CROSS_COMPILE=aarch64-linux-gnu- CC=aarch64-linux-gnu-gcc-12 INSTALL_MOD_PATH=$ROOTFS modules_install

# /media/chris/bootfs
#cp $BOOTFS/$KERNEL.img $BOOTFS/$KERNEL-backup.img
# backup the current img file
cp $BOOTFS/$KERNEL.img $BOOTFS/$KERNEL-$DATE_TIME.img
cp $OUTPUT/arch/arm64/boot/Image $BOOTFS/$KERNEL.img

# backup dtb files
mkdir $BOOTFS/dtb_$DATE_TIME
mkdir $BOOTFS/overlays/dtb_$DATE_TIME
cp $BOOTFS/*.dtb $BOOTFS/dtb_$DATE_TIME/
cp $BOOTFS/overlays/*.dtb* $BOOTFS/overlays/dtb_$DATE_TIME/
cp $BOOTFS/overlays/README $BOOTFS/overlays/dtb_$DATE_TIME/

# copy new files
cp $OUTPUT/arch/arm64/boot/dts/broadcom/*.dtb $BOOTFS/
cp $OUTPUT/arch/arm64/boot/dts/overlays/*.dtb* $BOOTFS/overlays/
cp $OUTPUT/arch/arm64/boot/dts/overlays/README $BOOTFS/overlays/
