#/bin/sh

path=`pwd`
media_path=$1
master_img=$2
boot_scr=$3

gpt_size=67
bootloader_size=6488

if [ -z $1 ]
then
	echo "Need media path"
	exit 1
fi

if [ -z $2 ]
then
	echo "Need master target path"
	exit 1
fi

if [ -z $boot_scr ]
then
	boot_scr=${path}/boot_script/boot.scr
fi

mkdir _temp_

sudo dd if=${media_path} of=${master_img} bs=4M

dd if=${master_img} of=${path}/_temp_/gpt.img bs=512 count=${gpt_size}

loopdev=$(sudo losetup -P -f --show ${master_img})

sudo dd if=${loopdev}p8 of=${path}/_temp_/bootloader.img bs=512 count=${bootloader_size}

sudo mount ${loopdev}p2 /mnt

sudo cp ${path}/_temp_/bootloader.img /mnt/
sudo cp ${path}/_temp_/gpt.img /mnt/
sudo cp ${boot_scr} /mnt/

sync

sudo umount /mnt
sudo losetup -d ${loopdev}

sudo dd if=${path}/_temp_/bootloader.img of=${master_img} bs=512 seek=1 conv=notrunc

echo "clear stuffs"

sudo rm -rf _temp_
