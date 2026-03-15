#
# GalliumOS - Image generating Makefile
#

# These are the things most likely to change
GALL_APT_HOST ?= apt.hatestheinternet.com
GALL_APT_DIST ?= gallium
GALL_APT_COMP ?= noble
GALL_APT_RSYNC ?= kransible@swarm-01:/srv/swarm/krapt/repos

# Set non-empty to not make a gallium user
export GALL_NO_USER

# Set non-empty to not generate an fstab
export GALL_NO_FSTAB

# Set non-empty to skip grub install
export GALL_NO_GRUB

# Set non-empty to force new qcow2s
export GALL_FORCE_IMAGE

# Paths to things under the repo
GALL_REPO ?= $(realpath $(dir $(abspath $(firstword $(MAKEFILE_LIST)))))
GALL_BUILD ?= $(GALL_REPO)/build

# Needed for my krapt repo builder
GALL_KRAPT ?= $(dir $(GALL_REPO))krapt
GALL_APT ?= https://${GALL_APT_HOST}
GALL_APT_KEY ?= ${GALL_APT}/${GALL_APT_HOST}.gpg

# This should match the ubuntu release
GALL_VERSION ?= 24.04

DOCKER_RUN ?= docker run --rm \
	-v ${GALL_KRAPT}/repo:/krapt \
	-v ${GALL_REPO}/packages:/packages/${GALL_APT_HOST}/${GALL_APT_DIST}/${GALL_APT_COMP} \
	-e APT_PKG_BASE=/packages \
	-it krapt:dev

export GALL_REPO GALL_BUILD GALL_APT GALL_APT_DIST GALL_APT_COMP GALL_VERSION GALL_APT_KEY GALL_KRAPT 

default: all

TARGET_MKS=$(sort $(wildcard targets/*.mk))
include $(TARGET_MKS)

repo:
	sudo rm -rf ${GALL_KRAPT}/repo/repos/${GALL_APT_HOST}/dists/${GALL_APT_DIST}/${GALL_APT_COMP}
	sudo rm -rf ${GALL_KRAPT}/repo/repos/${GALL_APT_HOST}/pool/${GALL_APT_DIST}/${GALL_APT_COMP}
	${DOCKER_RUN} build-packages
	${DOCKER_RUN} update-apt-repo
	rsync -va --delete ${GALL_KRAPT}/repo/repos/ ${GALL_APT_RSYNC}

${GALL_BUILD}:
	mkdir -pv ${GALL_BUILD}

all: ${GALL_BUILD} $(GALL_TARGETS)

clean:
	rm -rf "${GALL_BUILD}"

dist: clean repo all