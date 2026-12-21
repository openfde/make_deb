#!/bin/bash

# root 下直接执行命令，非 root 下才真正调用 sudo
function sudo() {
	if [ "$(id -u)" -eq 0 ];then
		"$@"
	else
		command sudo "$@"
	fi
}



sudo rm -rf vendorimg systemimg
sudo rm -rf orig system vendor 
mkdir orig -p
sudo mount system.img orig
systemUsed=`df -m |grep -w orig | awk -F " " '{print $3}'`
actualUsed=`expr $systemUsed + 350`
echo "dd if=/dev/zero of=systemimg bs=1M count=$actualUsed"
dd if=/dev/zero of=systemimg bs=1M count=$actualUsed
sudo mkfs.ext4 systemimg
mkdir system -p 
mkdir vendor -p
echo "mount image"
sudo mount systemimg system
echo "copy system"
sudo cp -a orig/* system/
if [ $? != 0 ];then
	echo "Error: copy system failed"
	exit 1
fi
sudo rm -rf system/system/media/bootanimation.zip
sudo mkdir system/system/product/app/iflytek
sudo cp -a iflytek.apk system/system/product/app/iflytek
if [ $? != 0 ];then
	echo "Error: copy iflytek failed"
	exit 1
fi
sudo mkdir system/system/product/app/viabrowse
sudo cp -a via.apk system/system/product/app/viabrowse/
if [ $? != 0 ];then
	echo "Error: copy yingyongbao failed"
	exit 1
fi
df -h |grep system
sudo umount orig
sudo umount system

echo "make vendorimg"
sudo mount vendor.img orig
vendorSize=`df -m |grep -w orig | awk -F " " '{print $2}'`
if [ $vendorSize -gt 1000 ];then
    vendorUsed=`df -m |grep -w orig | awk -F " " '{print $3}'`
    actualUsed=`expr $vendorUsed + 250`
    dd if=/dev/zero of=vendorimg bs=1M count=$actualUsed
    sudo mkfs.ext4 vendorimg
    sudo mount vendorimg vendor
    sudo cp -a orig/* vendor/
    if [ $? != 0 ];then
        echo "Error: copy vendor failed"
        exit 1
    fi
    sudo umount vendor
fi
sudo umount orig

sudo rm -rf orig system vendor 
if [ "$1" = "-y" ];then
	sudo mkdir           /usr/share/waydroid-extra/images -p
	sudo cp -a systemimg /usr/share/waydroid-extra/images/system.img
    if [ $vendorSize -gt 1000 ];then
	    sudo cp -a vendorimg /usr/share/waydroid-extra/images/vendor.img
    else
	    sudo cp -a vendor.img /usr/share/waydroid-extra/images/vendor.img
    fi
else
	echo "copy images to /usr/share/waydroid-extra/images y/n[n]?"
	read choice
	if [ "$choice" = "y" ];then
		sudo mkdir           /usr/share/waydroid-extra/images -p
		sudo cp -a systemimg /usr/share/waydroid-extra/images/system.img
        if [ $vendorSize -gt 1000 ];then
            sudo cp -a vendorimg /usr/share/waydroid-extra/images/vendor.img
        else
            sudo cp -a vendor.img /usr/share/waydroid-extra/images/vendor.img
        fi
	fi	
fi

