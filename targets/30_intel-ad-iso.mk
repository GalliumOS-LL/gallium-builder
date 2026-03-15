#GALL_TARGETS+=${GALL_BUILD}/galliumos-${GALL_VERSION}-intel-ad.iso

${GALL_BUILD}/galliumos-${GALL_VERSION}-intel-ad.iso: ${GALL_BUILD}/galliumos-${GALL_VERSION}-intel-ad.qcow2 ${GALL_REPO}/bin/intel-ad-iso
	@bin/intel-ad-iso

run-intel-ad-iso:
	@qemu-system-x86_64 -bios /usr/share/ovmf/OVMF.fd \
		-enable-kvm -smp 4 -m 4G \
		-vga none -device qxl-vga,xres=1366,yres=768 \
		-device intel-hda -device hda-duplex \
		-cdrom ${GALL_BUILD}/galliumos-${GALL_VERSION}-intel-ad.iso \
		-device virtio-net,netdev=vmnic -netdev user,id=vmnic