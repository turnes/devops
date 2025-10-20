#!/bin/bash

# ZSH
export IMAGE_FOLDER=/data-pool/images
export IMAGE_NAME=noble-server-cloudimg-amd64.img
export IMAGE_PATH=$IMAGE_FOLDER/$IMAGE_NAME
export IMAGE_POOL=images-pool

# Image
export VM_FOLDER=/data-pool/vms
export VM_POOL=vms-pool
export IMAGE_URL="https://cloud-images.ubuntu.com/noble/current/noble-server-cloudimg-amd64.img"
export FILE_NAME="${IMAGE_URL##*/}"
export VOLUME_NAME="${FILE_NAME%.*}"
export VOLUME_PATH=`virsh vol-path $VOLUME_NAME $IMAGE_POOL`


# VM
export VM_NAME=ubuntu-base
export VM_NETWORK=default
export VM_MEM=4096
export VM_VCPUS=2
export VM_POOL=vms-pool
export VM_VOL="$VM_NAME-root"
export VM_OS="ubuntu24.04" #virt-install --osinfo list | grep ubuntu
export VM_CONSOLE="pty,target_type=virtio"

