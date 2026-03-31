# ODROID-C5 Android master image deploy kit
This project is help to deploy your android master image. becasue of technical issue, the master eMMC image cannot be copied to another eMMC by simply copying it.
So please make the master eMMC image by this project.

* This project enables the operation of deployment images on the ODROID-C5 that are not possible via simple copying alone.
* Through this project, the bootloader is installed during the boot phase and operates normally after the first boot.

## How to make master image
First, prepare the eMMC that has been processed for distribution. Alternatively, an image extracted from that eMMC will suffice.

Next, download this project by git command.
```
$ git clone https://github.com/xinae/deploy_c5
```

If the eMMC is ready, connect it to a PC with Ubuntu installed and execute the command as follows.
```
$ ./make_master.sh -m <emmc_path> -t <target_master_image_path>
```
* ex)
```
$ ./make_master.sh -m /dev/sde -t master.img
```

lternatively, if the extracted file is already prepared, execute the following command.
```
$ ./make_master.sh -f -t <target_master_image_path>
```
* ex)
```
$ ./make_master.sh -f -t master.img
```

We have now created a deployable master image.

You just need to copy the master image to the eMMCs you wish to deploy.

When the ODROID-C5 boots for the first time, the mounted script will automatically install the bootloader and help ensure normal operation.

## Make new boot script file.
This project provides a script that automatically installs the bootloader and necessary components during booting. It can be easily modified if needed.

The script is located at boot_script/update_hidden.cmd, and the following command must be executed to use it.
```
$ mkimage -A arm64 -C none -T script -d boot_script/update_hidden.cmd boot_script/boot.scr
```

If you wish to use a script located in a different position, add the -b <boot.scr_path> option.
