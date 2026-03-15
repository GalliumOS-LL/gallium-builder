GALL_TARGETS+=${GALL_BUILD}/galliumos-${GALL_VERSION}-vbox.qcow2

${GALL_BUILD}/galliumos-${GALL_VERSION}-vbox.qcow2: ${GALL_BUILD}/galliumos-${GALL_VERSION}-virtual.qcow2 ${GALL_REPO}/bin/build-vbox
	@bin/build-vbox

vbox:
	@bin/build-vbox
