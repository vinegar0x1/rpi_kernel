# Build linux kernel for RPi

Initial setup
-----

> ### References ###
* [[Linux] 커널 빌드 & 설치 (with 라즈베리파이 4)](https://www.how2flow.net/posts/kernel-build/)
* [Raspberry pi official site](https://www.raspberrypi.com/documentation/computers/linux_kernel.html#building)
* [RPi kernel github](https://github.com/raspberrypi/linux)
* [Download pre-built images](https://downloads.raspberrypi.org/)
* install packages
``` zsh
sudo apt install bc bison flex libssl-dev make libc6-dev libncurses5-dev
sudo apt install crossbuild-essential-arm64
sudo apt install gcc-12-aarch64-linux-gnu g++-12-aarch64-linux-gnu
```
* download linux kernel for RPi
``` zsh
git clone --depth=1 --branch rpi-6.12.y https://github.com/raspberrypi/linux
```
*****

Build scripts
-----

> ### check and write some useful build scripts ###
* 디버깅을 통해 배우는 리눅스 커널의 구조와 원리 : 저자가 제공하는 스크립트를 입맛에 맞게 수정함.
* build_rpi_kernel_arm64_on_host.sh : added gcc12 option
``` bash
#!/bin/bash

echo "configure build output path"

KERNEL_TOP_PATH="$( cd "$(dirname "$0")" ; pwd -P )"
OUTPUT="$KERNEL_TOP_PATH/out"
echo "$OUTPUT"

KERNEL=kernel8
BUILD_LOG="$KERNEL_TOP_PATH/rpi_build_log.txt"

echo "move kernel source"
cd linux

echo "make defconfig"
#make O=$OUTPUT ARCH=arm64 CROSS_COMPILE=aarch64-linux-gnu- bcm2711_defconfig
make O=$OUTPUT ARCH=arm64 CROSS_COMPILE=aarch64-linux-gnu- CC=aarch64-linux-gnu-gcc-12 bcm2711_defconfig

# added by chris.choe : to replace local version
sed -i 's/CONFIG_LOCALVERSION=\"-v8\"/CONFIG_LOCALVERSION=\"-v8-l6b58-rpi\"/g' $OUTPUT/.config

#echo "kernel build"
#make O=$OUTPUT ARCH=arm64 CROSS_COMPILE=aarch64-linux-gnu- Image modules dtbs -j10 2>&1 | tee $BUILD_LOG
make O=$OUTPUT ARCH=arm64 CROSS_COMPILE=aarch64-linux-gnu- CC=aarch64-linux-gnu-gcc-12 Image modules dtbs -j10 2>&1 | tee $BUILD_LOG
```

* install_rpi_kernel_img_arm64_on_host.sh
``` bash
#!/bin/bash

KERNEL_TOP_PATH="$( cd "$(dirname "$0")" ; pwd -P )"
OUTPUT="$KERNEL_TOP_PATH/out"
echo "$OUTPUT"

KERNEL=kernel8
DATE_TIME=`date "+%Y%m%d_%H%M%S"`
BOOTFS=/media/chris/bootfs
ROOTFS=/media/chris/rootfs

cd linux

#make O=$OUTPUT modules_install
# /media/chris/rootfs
# sudo env PATH=$PATH make -j10 O=$OUTPUT ARCH=arm64 CROSS_COMPILE=aarch64-linux-gnu- INSTALL_MOD_PATH=$ROOTFS modules_install
sudo env PATH=$PATH make -j10 O=$OUTPUT ARCH=arm64 CROSS_COMPILE=aarch64-linux-gnu- CC=aarch64-linux-gnu-gcc-12 INSTALL_MOD_PATH=$ROOTFS modules_install

# /media/chris/bootfs
#cp $BOOTFS/$KERNEL.img $BOOTFS/$KERNEL-backup.img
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
```

* 전체 전처리 파일 추출
  * '-save-temps=obj \' 라인을 추가 해야 함.
``` make
diff --git a/Makefile b/Makefile
index 3da5790..0414cb2 100644
--- a/Makefile
+++ b/Makefile
@@ -419,6 +419,7 @@ KBUILD_CFLAGS   := -Wall -Wundef -Wstrict-prototypes -Wno-trigraphs \
           -fno-strict-aliasing -fno-common -fshort-wchar \
            -Werror-implicit-function-declaration \
           -Wno-format-security \
+          -save-temps=obj \
            -std=gnu89
KBUILD_CPPFLAGS := -D__KERNEL__
KBUILD_AFLAGS_KERNEL :=
```

* 특정 전처리 파일 추출
  * 실행 방법 : ./build_preprocess_rpi_kernel_arm64_on_host.sh kernel/sched/core.i
``` bash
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
make O=$OUTPUT ARCH=arm64 CROSS_COMPILE=aarch64-linux-gnu- CC=aarch64-linux-gnu-gcc-12 bcm2711_defconfig

# added by chris.choe : to replace local version
sed -i 's/CONFIG_LOCALVERSION=\"-v8\"/CONFIG_LOCALVERSION=\"-v8-l6b58-rpi\"/g' $OUTPUT/.config

#echo "kernel build"
# make $PREPROCESS_FILE O=$OUTPUT ARCH=arm64 CROSS_COMPILE=aarch64-linux-gnu- Image modules dtbs -j10 2>&1 | tee $BUILD_LOG
make $PREPROCESS_FILE O=$OUTPUT ARCH=arm64 CROSS_COMPILE=aarch64-linux-gnu- CC=aarch64-linux-gnu-gcc-12 Image modules dtbs -j10 2>&1 | tee $BUILD_LOG
```
*****
