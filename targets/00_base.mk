GALL_TARGETS+=${GALL_BUILD}/galliumos-${GALL_VERSION}-base.qcow2

${GALL_BUILD}/galliumos-${GALL_VERSION}-base.qcow2: ${GALL_REPO}/bin/build-base
	@bin/build-base

base:
	@bin/build-base