FROM ubuntu:22.04
LABEL maintainer="Antonio Aloisio <gnuton@gnuton.org>"

ENV DEBIAN_FRONTEND noninteractive
ENV TOOLCHAIN_BASE /opt/toolchains
ENV LANG C.UTF-8
ENV TERM xterm-256color


WORKDIR /build

RUN \
    # Install latest packages
    apt-get -y dist-upgrade && \
    dpkg --add-architecture i386 && \
    apt-get update && \
    apt-get -y --no-install-recommends \
      install lib32ncurses-dev dos2unix libtool-bin cmake libproxy-dev     \
      uuid-dev liblzo2-dev autoconf automake bash bison bzip2 diffutils    \
      file flex m4 g++ gawk groff-base libncurses-dev libncurses5-dev      \
      libncurses5 libncursesw5 libtinfo5 libtool libslang2                \
      make patch perl pkg-config shtool subversion tar texinfo zlib1g      \
      zlib1g-dev git gettext libexpat1-dev libssl-dev cvs gperf unzip      \
      python2 libxml-parser-perl gcc-multilib libxml2-dev g++-multilib     \
      gitk mtd-utils libvorbis-dev xutils-dev autogen sed                  \
      build-essential intltool libglib2.0-dev autopoint autoconf-archive   \
      lib32z1-dev lib32stdc++6 xsltproc gtk-doc-tools libelf-dev          \
      libelf1:i386 libelf-dev:i386                                         \
      libltdl-dev openssh-server curl nano lzip patchelf                  \
      automake gosu bc rsync sudo xxd execstack gdisk                      \
      gengetopt bsdmainutils python3 python3-packaging python3-cryptography\
      python3-pyelftools libpopt-dev cpio lzop device-tree-compiler &&     \
    ln -sf python2 /usr/bin/python &&                                      \

    # Clean up env
    apt -y autoremove && \
    apt -y autoclean && \
    rm -Rf /var/cache/apt/archives/* && \

    # Set bash as default shell
    ln -s bash /bin/sh.bash && \
    mv /bin/sh.bash /bin/sh && \

    # Set "docker" as root password
    echo "root:docker" | chpasswd && \

    # Adds docker user
    useradd -m docker && \
    echo "docker:docker" | chpasswd && adduser docker sudo && \
    echo "docker ALL=(ALL:ALL) NOPASSWD: ALL" | sudo tee /etc/sudoers.d/docker 

    # Sets up toolchains. Fetch the current tree and restore GCC 5.3 from the
    # parent commit because upstream removed it while older SDK env scripts
    # still use it.
RUN gosu docker bash -c 'mkdir -p ~/am-toolchains && cd ~/am-toolchains && \
    git init -q && \
    git remote add origin https://github.com/RMerl/am-toolchains.git && \
    git fetch -q --depth 1 origin 534d20bd56e90838e4aeeacfcd9cb80199545ac1 && \
    git checkout -q FETCH_HEAD && \
    git fetch -q --depth 1 origin e1fb53c7d7839172aa1c2f4979fa8c0fa258ac35 && \
    git checkout -q e1fb53c7d7839172aa1c2f4979fa8c0fa258ac35 -- \
      brcm-arm-hnd/crosstools-aarch64-gcc-5.3-linux-4.1-glibc-2.22-binutils-2.25 \
      brcm-arm-hnd/crosstools-arm-gcc-5.3-linux-4.1-glibc-2.22-binutils-2.25 && \
    rm -rf .git'


COPY envs /home/docker/envs
RUN chown docker /home/docker/envs/* && \
    chmod 755    /home/docker/envs/*

RUN echo '[ ! -z "$TERM" -a -r /etc/motd ] && cat /etc/motd' \
    >> /etc/bash.bashrc \
    ; echo "This Docker image would allow you to build AsusWRT firmware." > /etc/motd \
    ; echo "To initialize correctly the env, please run" >> /etc/motd \
    ; echo " 'source /home/docker/envs/[bcm-hnd-802.11ax.sh, bcm-hnd.sh, bcm-sdk.sh, bcm-hnd-ax-4.19.sh, bcm-hnd-ax-4.19be.sh, bcm-hnd-ax-4.19be_soft.sh, bcm-hnd-ax-5.15.sh]'" >> /etc/motd

# Set docker as default
USER docker:docker

CMD ["bash"]
