GALL_TARGETS+=${GALL_BUILD}/galliumos-${GALL_VERSION}-installer.qcow2

${GALL_BUILD}/galliumos-${GALL_VERSION}-installer.qcow2: ${GALL_BUILD}/galliumos-${GALL_VERSION}-base.qcow2 ${GALL_REPO}/bin/build-installer
	@bin/build-installer

installer:
	@bin/build-installer
