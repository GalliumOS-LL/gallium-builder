GALL_TARGETS+=${GALL_BUILD}/galliumos-${GALL_VERSION}-intel-cb.qcow2

${GALL_BUILD}/galliumos-${GALL_VERSION}-intel-cb.qcow2: ${GALL_BUILD}/galliumos-${GALL_VERSION}-generic.qcow2 ${GALL_REPO}/bin/build-intel-cb
	@bin/build-intel-cb

intel-cb:
	@bin/build-intel-cb
