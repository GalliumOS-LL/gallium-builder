#GALL_TARGETS+=${GALL_BUILD}/galliumos-${GALL_VERSION}-intel-ad.qcow2

${GALL_BUILD}/galliumos-${GALL_VERSION}-intel-ad.qcow2: ${GALL_BUILD}/galliumos-${GALL_VERSION}-generic.qcow2 ${GALL_REPO}/bin/build-intel-ad
	@bin/build-intel-ad

intel-ad:
	@bin/build-intel-ad
