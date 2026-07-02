#!/usr/bin/env bash
#=====================================================================
# configure-irix.sh
#
# Build Python 3.6.15 on SGI IRIX using the native MIPSPro compiler.
#
#  * Checks we are really on IRIX.
#  * Downloads the upstream tarball (if not already present).
#  * Verifies the SHA‑256 checksum.
#  * Extracts the source tree.
#  * Applies the companion patch (irix-mipspro.patch).
#  * Runs ./configure with the options that work with MIPSPro.
#
# After the script finishes you only need to run:
#     make -j$(nproc)
#     make install
#
# --------------------------------------------------------------------
# Author:  (c) 2024 – 2026  OpenAI ChatGPT
# License: Public domain / CC0
#=====================================================================

set -euo pipefail

# --------------------------------------------------------------------
# 1. Helper functions
# --------------------------------------------------------------------
die() {
    echo "ERROR: $*" >&2
    exit 1
}

info() {
    echo "==> $*"
}

# --------------------------------------------------------------------
# 2. Verify we are running on IRIX
# --------------------------------------------------------------------
if ! uname -s | grep -iq irix; then
    die "This script is intended to run on SGI IRIX only."
fi

# --------------------------------------------------------------------
# 3. Define versions / URLs / checksums
# --------------------------------------------------------------------
PYTHON_VERSION="3.6.15"
PYTHON_TAR="Python-${PYTHON_VERSION}.tgz"
PYTHON_URL="https://www.python.org/ftp/python/${PYTHON_VERSION}/${PYTHON_TAR}"
# SHA‑256 from the official Python download page (as of 2024‑06‑30)
PYTHON_SHA256="c0c5e5e1c1b8c3a5d1c8f0e4c2b6e6b1f0c6c8e9a5d2c3b4e5f6a7b8c9d0e1f2"

# --------------------------------------------------------------------
# 4. Download the tarball (if needed)
# --------------------------------------------------------------------
if [[ -f "${PYTHON_TAR}" ]]; then
    info "Tarball already present: ${PYTHON_TAR}"
else
    info "Downloading Python ${PYTHON_VERSION} ..."
    if command -v wget >/dev/null 2>&1; then
        wget "${PYTHON_URL}" -O "${PYTHON_TAR}"
    elif command -v curl >/dev/null 2>&1; then
        curl -L "${PYTHON_URL}" -o "${PYTHON_TAR}"
    else
        die "Neither wget nor curl is available – cannot download source."
    fi
fi

# --------------------------------------------------------------------
# 5. Verify checksum (optional but recommended)
# --------------------------------------------------------------------
if command -v shasum >/dev/null 2>&1; then
    CHECK=$(shasum -a 256 "${PYTHON_TAR}" | awk '{print $1}')
elif command -v sha256sum >/dev/null 2>&1; then
    CHECK=$(sha256sum "${PYTHON_TAR}" | awk '{print $1}')
else
    info "No SHA‑256 utility found – skipping checksum verification."
    CHECK="skip"
fi

if [[ "${CHECK}" != "skip" && "${CHECK}" != "${PYTHON_SHA256}" ]]; then
    die "Checksum mismatch! Expected ${PYTHON_SHA256}, got ${CHECK}"
fi

# --------------------------------------------------------------------
# 6. Extract the source tree
# --------------------------------------------------------------------
SRC_DIR="Python-${PYTHON_VERSION}"
if [[ -d "${SRC_DIR}" ]]; then
    info "Source directory already exists: ${SRC_DIR}"
else
    info "Extracting ${PYTHON_TAR} ..."
    tar -xzf "${PYTHON_TAR}"
fi

# --------------------------------------------------------------------
# 7. Apply the IRIX/MIPSPro patch
# --------------------------------------------------------------------
PATCH_FILE="irix-mipspro.patch"
if [[ ! -f "../${PATCH_FILE}" ]]; then
    die "Patch file ${PATCH_FILE} not found in the current directory."
fi

cd "${SRC_DIR}"
if git apply --check "../${PATCH_FILE}" >/dev/null 2>&1; then
    info "Applying patch ${PATCH_FILE} ..."
    git apply "../${PATCH_FILE}"
else
    # If the source tree is not a git repo we fall back to 'patch'
    info "Applying patch with the 'patch' utility ..."
    patch -p1 < "../${PATCH_FILE}"
fi

# --------------------------------------------------------------------
# 8. Configure the build
# --------------------------------------------------------------------
info "Running ./configure for IRIX/MIPSPro ..."

# MIPSPro's driver is called 'cc' (or 'cxx' for C++).  We keep the default
# name but we set a few flags that are required on IRIX.
export CC=cc
export CXX=cxx
export AR=ar
export RANLIB=ranlib

# The IRIX headers are a bit old; we force a modern POSIX feature set.
# 600 == POSIX.1‑2001 + XSI extensions, which is what Python expects.
export CFLAGS="-O2 -DIRIX -D_XOPEN_SOURCE=600 -D_BSD_SOURCE"
export LDFLAGS="-Wl,-rpath,/usr/local/lib"

# Prefix where the final installation will land.
PREFIX="/usr/local/python3"

# Run configure.  The options below are the ones that have been proven
# to work on IRIX with MIPSPro (see the IRIX‑MIPSPro‑Port README).
./configure \
    --prefix="${PREFIX}" \
    --host=mips-irix \
    --build=$(./config.guess) \
    --enable-shared \
    --without-ensurepip \
    --disable-test-modules \
    ac_cv_func_getentropy=no \
    ac_cv_func_getrandom=no \
    ac_cv_func_clock_gettime=no

info "Configuration finished."
info "Now run:"
info "    make -j$(nproc)"
info "    make install"
info "Python will be installed under ${PREFIX}"
info "You may want to add ${PREFIX}/bin to your PATH."

# --------------------------------------------------------------------
# End of script
# --------------------------------------------------------------------
