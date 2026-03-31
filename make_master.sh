#/bin/sh

BUILD_WITH_FILE=0

usage()
{
	echo "Usage:	$0: -f -t value [-b value]\n	or $0 -m value -t value [-b value]\n"
}

while getopts "fm:t:b:" arg; do
	case $arg in
		f)
			BUILD_WITH_FILE=1
			;;
		m)
			MEDIA_PATH=$OPTARG
			;;
		t)
			TARGET_IMG=$OPTARG
			;;
		b)
			BOOT_SCR=$OPTARG
			;;
		:)
			print "Option - $s requires an argument." $OPTARG
			exit 1
			;;
		?)
			usage;
			exit 1
			;;
	esac
done

if [ $# -eq 0 ]; then
	usage;
	exit 0
fi

# make_master.sh -m media_path -t target_iamge_path
if [ $BUILD_WITH_FILE -eq 0 ]; then
	if [ -z $MEDIA_PATH ] || [ -z $TARGET_IMG ]; then
		echo "Needs: $0 -m media_path -t target_image_path"
		exit 1
	fi
else # make_master.sh -f -t target_image_path
	if [ -z $TARGET_IMG ]; then
		echo "Needs: $0 -f -t target_image_path"
		exit 1
	fi
fi

ROOT=`pwd`
GPT_SZ=67
BOOTLOADER_SZ=6488

if [ -z $BOOT_SCR ]; then
	BOOT_SCR=${ROOT}/boot_script/boot.scr
fi

MOUNT_DIR=${ROOT}/__mnt
TEMP_DIR=${ROOT}/__temp

mkdir ${TEMP_DIR}
mkdir ${MOUNT_DIR}

if [ $BUILD_WITH_FILE -eq 0 ]; then
	echo "Copy master image from eMMC"
	sudo dd if=${MEDIA_PATH} of=${TARGET_IMG} bs=4M
fi

echo "Ready to insert"
dd if=${TARGET_IMG} of=${TEMP_DIR}/gpt.img bs=512 count=${GPT_SZ}

LOOP_DEV=$(sudo losetup -P -f --show ${TARGET_IMG})

sudo dd if=${LOOP_DEV}p8 of=${TEMP_DIR}/bootloader.img bs=512 count=${BOOTLOADER_SZ}

echo "Insert stuffs"

sudo mount ${LOOP_DEV}p2 ${MOUNT_DIR}

sudo cp ${TEMP_DIR}/bootloader.img ${MOUNT_DIR}
sudo cp ${TEMP_DIR}/gpt.img ${MOUNT_DIR}
sudo cp ${BOOT_SCR} ${MOUNT_DIR}

sync

sudo umount ${MOUNT_DIR}
sudo losetup -d ${LOOP_DEV}

sudo dd if=${TEMP_DIR}/bootloader.img of=${TARGET_IMG} bs=512 seek=1 conv=notrunc

echo "Clear stuffs"

rmdir ${MOUNT_DIR}
sudo rm -rf ${TEMP_DIR}
