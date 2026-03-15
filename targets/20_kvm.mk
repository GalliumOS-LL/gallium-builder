GALL_TARGETS+=${GALL_BUILD}/galliumos-${GALL_VERSION}-kvm.qcow2

${GALL_BUILD}/galliumos-${GALL_VERSION}-kvm.qcow2: ${GALL_BUILD}/galliumos-${GALL_VERSION}-virtual.qcow2 ${GALL_REPO}/bin/build-kvm
	@bin/build-kvm
