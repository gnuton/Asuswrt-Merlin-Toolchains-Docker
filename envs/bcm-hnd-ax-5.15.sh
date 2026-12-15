#!/bin/bash
sudo ln -sf ~/am-toolchains/brcm-arm-hnd /opt/toolchains

export TOOLCHAIN_BASE=/opt/toolchains
export PATH=$PATH:/opt/toolchains/crosstools-aarch64-gcc-13.2-linux-5.15-glibc-2.38-binutils-2.41/usr/bin
export PATH=$PATH:/opt/toolchains/crosstools-arm-gcc-13.2-linux-5.15-glibc-2.38-binutils-2.41/usr/bin
export PATH=$PATH:/opt/toolchains/crosstools-arm_hf-gcc-13.2-linux-5.15-glibc-2.38-binutils-2.41/usr/bin
