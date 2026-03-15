
#
# Is GPT partitioned?
#
is_gpt_partitioned() {
    trap - ERR
    IGN=`sudo fdisk -l "$1" | grep "Disklabel type: gpt"`
    RES=$?
    trap 'error ${LINENO}' ERR
    echo $RES
}

single_gpt_partition() {
  echo "Partition $1"

  sed -e 's/\s*\([\+0-9a-zA-Z]*\).*/\1/' << EOF | sudo fdisk "$1" 
  g # GPT partition table
  n # new partition
  1 # partition number 1
    # default - start at beginning of disk
    # default, extend partition to end of disk
  p # print the in-memory partition table
  w # write the partition table
  q # and we're done
EOF
}

#
# Create useful GPT partitions on this device
#
do_gpt_partition() {
  echo "Partition $1"
    sed -e 's/\s*\([\+0-9a-zA-Z]*\).*/\1/' << EOF | sudo fdisk "$1" 
  g # GPT partition table
  n # new partition
  1 # partition number 1
    # default - start at beginning of disk
  +100M # 100 MB boot parttion
  t # Type of partition
  1 # EFI
  n # new partition
  2 # partion number 2
    # default, start immediately after preceding partition
    # default, extend partition to end of disk
  p # print the in-memory partition table
  w # write the partition table
  q # and we're done
EOF
}

#
# Is partition this filesystem?
#
is_partition_fs() {
    sudo file -Ls $2 | grep $1 | awk '{ print $1; }'
}

#
# Prepare a device for EFI booting
#
prepare_efi_device() {
  RES=$(is_gpt_partitioned $1)
  if [ $RES -ne 0 ]; then
    do_gpt_partition $1
  fi

  #
  # Format partitions
  #
  TST=$(is_partition_fs "FAT" ${1}p1)
  if [ -z "${TST}" ]; then
    echo ${TST}
    sudo mkfs.vfat ${1}p1
  fi

  TST=$(is_partition_fs "ext4" ${1}p2)
  if [ -z "${TST}" ]; then
    sudo mkfs.ext4 ${1}p2
  fi  
}

efi_make_bootable() {
  cat << EOF | sudo chroot "$2"
set -e
export HOME=/root

if [ -d /home/gallium ]; then
  deluser --remove-all-files gallium
fi
EOF

  if [ -z "${GALL_NO_USER}" ]; then
    cat << EOF | sudo chroot "$2"
set -e
export HOME=/root
useradd -m -G adm,audio,dialout,video,render,cdrom,sudo,dip,plugdev -s /bin/bash gallium
echo -e "gallium\ngallium" | passwd gallium
echo "gallium ALL=(ALL) NOPASSWD: ALL" > /etc/sudoers.d/gallium
EOF
  fi

  #
  # Configure /etc/fstab
  #
  if [ -z "${GALL_NO_FSTAB}" ]; then
    ROOTUUID=`sudo blkid ${1}p2 -o export | grep '^UUID=' | sed s/UUID=//g`
    EFIUUID=`sudo blkid ${1}p1 -o export | grep '^UUID=' | sed s/UUID=//g`
    echo -e "UUID=${ROOTUUID} / ext4 errors=remount-ro 0 1\nUUID=${EFIUUID} /boot/efi vfat umask=0077 0 1" | sudo tee "${2}/etc/fstab"
  fi

  cat << EOF | sudo chroot "$2"
export DEBIAN_FRONTEND=noninteractive
apt-get install -y $3 grub-efi plymouth-theme-galliumos-logo
sed -i /etc/default/grub -r \
  -e 's/^#?GRUB_DISABLE_OS_PROBER=.*$/GRUB_DISABLE_OS_PROBER=true/'
grep -qxF 'GRUB_DISABLE_OS_PROBER' /etc/default/grub || echo 'GRUB_DISABLE_OS_PROBER=true' >> /etc/default/grub

if [ -z "${GALL_NO_GRUB}" ]; then
  grub-install --efi-directory=/boot/efi 
  update-grub
fi
EOF
}

export HAVE_GPT_HELPERS=1