create_iso() {
    mkdir -pv ${IMAGE_DIR}/{casper,isolinux,install}

    sudo cp -v ${CHROOT_MOUNT}/boot/vmlinuz-**-**-generic ${IMAGE_DIR}/casper/vmlinuz
    sudo cp -v ${CHROOT_MOUNT}/boot/initrd.img-**-**-generic ${IMAGE_DIR}/casper/initrd

    cp -v ${CHROOT_MOUNT}/usr/lib/shim/shimx64.efi.signed.previous ${IMAGE_DIR}/isolinux/bootx64.efi
    cp -v ${CHROOT_MOUNT}/usr/lib/shim/mmx64.efi ${IMAGE_DIR}/isolinux/mmx64.efi
    cp -v ${CHROOT_MOUNT}/usr/lib/grub/x86_64-efi-signed/grubx64.efi.signed ${IMAGE_DIR}/isolinux/grubx64.efi

    touch ${IMAGE_DIR}/galliumos_iso

    cat << EOF | sudo chroot "${CHROOT_MOUNT}"
dpkg-query -W --showformat='\${Package} \${Version}\n' > /filesystem.manifest
EOF

    sudo mv -v ${CHROOT_MOUNT}/filesystem.manifest ${IMAGE_DIR}/casper/filesystem.manifest
    cp -v ${IMAGE_DIR}/casper/filesystem.manifest ${IMAGE_DIR}/casper/filesystem.manifest-desktop
    sed -i -e '/(casper|ubiquity)/d' ${IMAGE_DIR}/casper/filesystem.manifest-desktop

    cat << EOF | tee ${IMAGE_DIR}/isolinux/grub.cfg
search --set=root --file /galliumos_iso

insmod all_video

set default="0"
set timeout=30

menuentry "Launch GalliumOS" {
    linux /casper/vmlinuz boot=casper nopersistent toram quiet splash ---
    initrd /casper/initrd
}

menuentry "Install GalliumOS" {
    linux /casper/vmlinuz boot=casper only-ubiquity quiet splash ---
    initrd /casper/initrd
}

menuentry "Check disc for defects" {
    linux /casper/vmlinuz boot=casper integrity-check quiet splash ---
    initrd /casper/initrd
}

grub_platform
if [ "\$grub_platform" = "efi" ]; then
menuentry 'UEFI Firmware Settings' {
    fwsetup
}
fi
EOF

    (
        cd ${IMAGE_DIR}/isolinux && \
        dd if=/dev/zero of=efiboot.img bs=1M count=10 && \
        mkfs.vfat -F 16 efiboot.img && \
        LC_CTYPE=C mmd -i efiboot.img efi efi/ubuntu efi/boot && \
        LC_CTYPE=C mcopy -i efiboot.img ./bootx64.efi ::efi/boot/bootx64.efi && \
        LC_CTYPE=C mcopy -i efiboot.img ./mmx64.efi ::efi/boot/mmx64.efi && \
        LC_CTYPE=C mcopy -i efiboot.img ./grubx64.efi ::efi/boot/grubx64.efi && \
        LC_CTYPE=C mcopy -i efiboot.img ./grub.cfg ::efi/ubuntu/grub.cfg
    )

    cat << EOF | sudo chroot "${CHROOT_MOUNT}"
grub-mkstandalone \
    --format=i386-pc \
    --output=/core.img \
    --install-modules="linux16 linux normal iso9660 biosdisk memdisk search tar ls" \
    --modules="linux16 linux normal iso9660 biosdisk search" \
    --locales="" \
    --fonts="" \
    "boot/grub/grub.cfg=isolinux/grub.cfg"
EOF
    sudo mv -v ${CHROOT_MOUNT}/core.img ${IMAGE_DIR}/isolinux/core.img
    cat ${CHROOT_MOUNT}/usr/lib/grub/i386-pc/cdboot.img ${IMAGE_DIR}/isolinux/core.img > ${IMAGE_DIR}/isolinux/bios.img
    ( cd ${IMAGE_DIR} && /bin/bash -c "(find . -type f -print0 | sudo xargs -0 md5sum | grep -v -e 'isolinux' > md5sum.txt)" )

    sudo mksquashfs "${CHROOT_MOUNT}" ${IMAGE_DIR}/casper/filesystem.squashfs \
        -noappend -no-duplicates -no-recovery \
        -wildcards \
        -comp xz -b 1M -Xdict-size 100% \
        -e "var/cache/apt/archives/*" \
        -e "root/*" \
        -e "root/.*" \
        -e "tmp/*" \
        -e "tmp/.*" \
        -e "swapfile"
    printf $(sudo du -sx --block-size=1 "${CHROOT_MOUNT}" | cut -f1) | sudo tee ${IMAGE_DIR}/casper/filesystem.size

    ( cd ${IMAGE_DIR} && sudo xorriso \
            -as mkisofs \
            -iso-level 3 \
            -full-iso9660-filenames \
            -J -J -joliet-long \
            -volid "galliumos" \
            -output "${OUTPUT_IMAGE}" \
        -eltorito-boot isolinux/bios.img \
            -no-emul-boot \
            -boot-load-size 4 \
            -boot-info-table \
            --eltorito-catalog boot.catalog \
            --grub2-boot-info \
            --grub2-mbr ${CHROOT_MOUNT}/usr/lib/grub/i386-pc/boot_hybrid.img \
            -partition_offset 16 \
            --mbr-force-bootable \
        -eltorito-alt-boot \
            -no-emul-boot \
            -e isolinux/efiboot.img \
            -append_partition 2 28732ac11ff8d211ba4b00a0c93ec93b isolinux/efiboot.img \
            -appended_part_as_gpt \
            -iso_mbr_part_type a2a0d0ebe5b9334487c068b6b72699c7 \
            -m "isolinux/efiboot.img" \
            -m "isolinux/bios.img" \
            -e '--interval:appended_partition_2:::' \
        -exclude isolinux \
        -graft-points \
            "/EFI/boot/bootx64.efi=isolinux/bootx64.efi" \
            "/EFI/boot/mmx64.efi=isolinux/mmx64.efi" \
            "/EFI/boot/grubx64.efi=isolinux/grubx64.efi" \
            "/EFI/ubuntu/grub.cfg=isolinux/grub.cfg" \
            "/isolinux/bios.img=isolinux/bios.img" \
            "/isolinux/efiboot.img=isolinux/efiboot.img" \
            ".")
}