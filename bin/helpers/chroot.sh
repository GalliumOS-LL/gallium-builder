#
# Prepare a chroot environment
#
chroot_prepare() {
    mountpoint -q "$1/dev" || sudo mount -v --bind /dev "$1/dev" 1>&2
    mountpoint -q "$1/proc" || sudo mount -v none -t proc "$1/proc" 1>&2
    mountpoint -q "$1/sys" || sudo mount -v none -t sysfs "$1/sys" 1>&2
    mountpoint -q "$1/dev/pts" || sudo mount -v none -t devpts "$1/dev/pts" 1>&2
}

#
# Clean up after ourselves
#
chroot_unmount() {
    while :; do
        MOUNTS=`mount | grep $1 | awk '{ print $3; }'`
        if [ -z "${MOUNTS}" ]; then
            break
        fi

        for F in ${MOUNTS}; do
            sudo umount -v $F 1>&2
        done

        sleep 1
    done
}

chroot_mount_efi() {
    mountpoint -q "${2}" || sudo mount -v "${1}p2" "${2}"
    sudo mkdir -pv "${2}/boot/efi"
    mountpoint -q "${2}/boot/efi" || sudo mount -v "${1}p1" "${2}/boot/efi"
}

chroot_prepare_efi() {
    mkdir -pv "${2}"
    chroot_mount_efi $1 $2
    chroot_prepare $2
}

chroot_apt_update() {
    cat << EOF | sudo chroot "${1}"
set -e
export HOME=/root
export DEBIAN_FRONTEND=noninteractive
update-ca-certificates
apt-get update
EOF
}

chroot_apt_install() {
    cat << EOF | sudo chroot "${1}"
set -e
export HOME=/root
export DEBIAN_FRONTEND=noninteractive
update-ca-certificates
echo 'ttf-mscorefonts-installer msttcorefonts/accepted-mscorefonts-eula select true' | debconf-set-selections
apt-get install --no-install-recommends -y -o Dpkg::Options::="--force-confnew" ${*:2}
EOF
}