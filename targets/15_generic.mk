GALL_TARGETS+=${GALL_BUILD}/galliumos-${GALL_VERSION}-generic.qcow2

${GALL_BUILD}/galliumos-${GALL_VERSION}-generic.qcow2: ${GALL_BUILD}/galliumos-${GALL_VERSION}-installer.qcow2 ${GALL_REPO}/bin/build-generic
	@bin/build-generic

generic:
	@bin/build-generic
