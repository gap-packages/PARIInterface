#!/usr/bin/env bash

set -ex

if [ "$#" -ge 1 ]; then
    GAPDIR=$1
    shift
else
    GAPDIR=../..
fi


# Flags meant for the kernel extension, such as `make CFLAGS=...`, would
# replace those chosen by PARI's own build system
unset MAKEFLAGS MFLAGS CFLAGS CPPFLAGS LDFLAGS

TOP=$PWD
cd $GAPDIR
GAPDIR=$PWD
cd $TOP

if [ ! -f "$GAPDIR/sysinfo.gap" ]; then
    echo "ERROR: could not locate GAP in directory $GAPDIR"
    exit 1
fi
. "$GAPDIR/sysinfo.gap"

echo "Found GAP in directory $GAPDIR"
echo "GAParch = $GAParch"

PARI_VERSION=pari-2.17.2
PARI_GIT_URL=https://pari.math.u-bordeaux.fr/git/pari.git
PARI_DOWNLOAD_URL="https://pari.math.u-bordeaux.fr/pub/pari/OLD/2.17/${PARI_VERSION}.tar.gz"
# TODO: verify checksum to ensure download is not broken?
PARI_BUILDDIR=extern
PARI_PREFIX="${PARI_BUILDDIR}/install"

mkdir -p $PARI_BUILDDIR
cd $PARI_BUILDDIR

if [[ ! -e pari ]] ; then 
    if [[ $USE_GIT = yes ]] ; then
        git clone http://pari.math.u-bordeaux.fr/git/pari.git
        git checkout $PARI_VERSION
    else
        wget -N $PARI_DOWNLOAD_URL
        tar xvzf ${PARI_VERSION}.tar.gz > /dev/null
        mv ${PARI_VERSION} pari
    fi
else
    echo "pari directory exists, reusing it"
fi

cd pari
./Configure --prefix=$TOP/$PARI_PREFIX --graphic=none
# install only what the kernel extension needs: no gp, no documentation
OBJDIR=$(config/objdir)
make -C "$OBJDIR" -j4 lib-dyn
make -C "$OBJDIR" install-lib-dyn install-include

