# Ubuntu Cloud Image - Manual

## ZFS
```bash
sudo zpool create data-pool mirror -f /dev/sda /dev/sdb

sudo zfs create data-pool/vms/
sudo chown :kvm -R /data-pool/vms
sudo chmod g+w -R /data-pool/vms

sudo zfs create data-pool/images
sudo chown :kvm -R /data-pool/images
sudo chmod g+w -R /data-pool/images

```

# KVM Storage Pool
```bash
export IMAGE_FOLDER=/data-pool/images
export IMAGE_NAME=noble-server-cloudimg-amd64.img
export IMAGE_PATH=$IMAGE_FOLDER/$IMAGE_NAME
export IMAGE_POOL=images-pool


export VM_FOLDER=/data-pool/vms
export VM_POOL=vms-pool

virsh pool-list --all
virsh pool-define-as $IMAGE_POOL dir - - - - $IMAGE_FOLDER
virsh pool-list --all
virsh pool-build $IMAGE_POOL
virsh pool-start $IMAGE_POOL
virsh pool-autostart $IMAGE_POOL
virsh pool-list --all
virsh pool-info $IMAGE_POOL


virsh pool-list --all
virsh pool-define-as $VM_POOL dir - - - - $VM_FOLDER
virsh pool-list --all
virsh pool-build $VM_POOL
virsh pool-start $VM_POOL
virsh pool-autostart $VM_POOL
virsh pool-list --all
virsh pool-info $VM_POOL
```

## Base image
Create base
```bash
export IMAGE_URL="https://cloud-images.ubuntu.com/noble/current/noble-server-cloudimg-amd64.img"
export FILE_NAME="${IMAGE_URL##*/}"
export VOLUME_NAME="${FILE_NAME%.*}"
wget -P /tmp $IMAGE_URL

virsh vol-create-as "${IMAGE_POOL}" "${VOLUME_NAME}" 10G --format qcow2
virsh vol-upload --pool "${IMAGE_POOL}" --vol "${VOLUME_NAME}" "/tmp/${FILE_NAME}"

virsh vol-list $IMAGE_POOL
virsh vol-info noble-server-cloudimg-amd64 --pool $IMAGE_POOL
export VOLUME_PATH=`virsh vol-path $VOLUME_NAME $IMAGE_POOL`
``` 


## Cloud init


## Create new instance
### Define instance
```bash
export VM_NAME=ubunt-base
export VM_NETWORK=default
export VM_MEM=4096
export VM_VCPUS=2
export VM_POOL=vms-pool
export VM_OS="ubuntu24.04"  # virt-install --osinfo list | grep ubuntu
``` 

### Clone disk
`virsh vol-clone` can not clone directly vol from different pools.
```bash
export VM_VOL="${VM_NAME}-root"
virsh vol-dumpxml $VOLUME_NAME $IMAGE_POOL > base-volume.xml
sed -i "s|<name>$VOLUME_NAME</name>|<name>$VM_VOL</name>|" base-volume.xml
virsh vol-create-from $VM_POOL base-volume.xml $VOLUME_NAME --inputpool $IMAGE_POOL
```

Create network
```
``` 


Create instance
```bash
sudo apt install libosinfo-bin

virt-install \
    --name "${VM_NAME}" \
    --memory "${VM_MEM}" \
    --vcpus "${VM_VCPUS}" \
    --disk "vol=${VM_POOL}/${VM_VOL},bus=virtio,format=qcow2" \
    --os-variant "${VM_OS}" \
    --network "network=${VM_NETWORK},model=virtio" \
    --virt-type kvm \
    --import \
    --wait \
    --noautoconsole \
    --console "${VM_CONSOLE:-}" \
    --video none \
    --qemu-commandline="-smbios type=1,serial=ds=nocloud;h=${VMNAME}"
``` 

remove commands
```
    #--cloud-init "user-data=${CLOUD_CONFIG_FILE}" \
```