GALL_TARGETS+=${GALL_BUILD}/galliumos-${GALL_VERSION}-virtual.qcow2

${GALL_BUILD}/galliumos-${GALL_VERSION}-virtual.qcow2: ${GALL_BUILD}/galliumos-${GALL_VERSION}-installer.qcow2 ${GALL_REPO}/bin/build-virtual
	@bin/build-virtual

virtual:
	@bin/build-virtual
