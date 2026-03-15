fresh_image_cleanup() {
    cat << EOF | sudo chroot "$1"
export HOME=/root
export DEBIAN_FRONTEND=noninteractive
apt clean
rm -vf /var/lib/dbus/machine-id
dd if=/dev/zero of=/bigfile bs=1M || true
rm -vf /bigfile
EOF
    sudo sync $1
}

#
# Clean up after ourselves
#
cleanup() {
    if [ -z "${GALL_MANUAL_CLEANUP}" ]; then
        trap - ERR

        chroot_unmount "${CHROOT_MOUNT}"
        gall_disconnect_device
        sudo rm -rvf "${CHROOT_MOUNT}"
    fi
}

#
# Trap errors so we can exit gracefully
#
error() {
  local parent_lineno="$1"
  local message="$2"
  local code="${3:-1}"

  cleanup

  if [[ -n "$message" ]] ; then
    echo "$0:${parent_lineno}: ${message}"
  else
    echo "$0:${parent_lineno}: Exiting with status ${code}"
  fi
  exit "${code}"
}
trap 'error ${LINENO}' ERR

shrink_image() {
    echo "Shrinking ${1}"
    if [ ! -z "${2}" ]; then
        CMD="-f ${2}"
    fi

    if [ ! -z "${3}" ]; then
        CMD="${CMD} -O $3"
    else
        CMD="${CMD} -O qcow2"
    fi

    qemu-img convert ${CMD} "${1}" "${1}.1"
    mv "${1}.1" "${1}"
    ls -lh "${1}"
}