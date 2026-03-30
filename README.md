# ODROID-C5 Android master image deploy kit
This project is help to deploy your android master image. becasue of technical issue, the master eMMC image cannot be copied to another eMMC by simply copying it.
So please make the master eMMC image by this project.

* You can make your own master image to deploy it by the master image making scriptor, make_master.sh.
* This project contains bootscript for uploading bootloader and master image making scriptor files.

## How to make master image
1. Insert your target image media (eMMC) to your ubuntu pc. and check it's sysfs node. (ex. /dev/sde)

2. Download this project by git command.
```
$ git clone https://github.com/xinae/deploy_c5
```

3. Exeucte master image making scriptor.
```
$ ./make_master.sh ${emmc_sysfs_path} ${target_master_image_path} (optional, ${boot_scr_path})
```

4. Now you get the new master image file to deploy it on the ${target_master_image_path}. please install it by your cammands, like 'dd' commands or the etcher.
* ex
```
$ sudo dd if=${target_master_image_path} of={target_media_path} bs=512
```

## Make new boot script file.
This project provide the boot script file to set the bootloader and default settings. you can easily modify it.

The default boot script file is boot_script/update_hidden.cmd file. and here is a command to use it on the boot sequence.
```
$ mkimage -A arm64 -C none -T script -d boot_script/update_hidden.cmd boot_script/boot.scr
```
