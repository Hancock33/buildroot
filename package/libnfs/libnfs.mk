################################################################################
#
# libnfs
#
################################################################################

LIBNFS_VERSION = 8.1.0
LIBNFS_SITE = $(call github,sahlberg,libnfs,libnfs-$(LIBNFS_VERSION))
LIBNFS_INSTALL_STAGING = YES
LIBNFS_LICENSE = LGPL-2.1+ (library), BSD-2-Clause (protocol, .x files), GPL-3.0+ (examples)
LIBNFS_LICENSE_FILES = COPYING LICENCE-BSD.txt LICENCE-LGPL-2.1.txt LICENCE-GPL-3.txt
LIBNFS_DEPENDENCIES = host-pkgconf
# The default INSTALL_CMAKE_DIR is absolute, which makes the installed CMake
# config point to /usr instead of staging. Keep the :STRING type, as cmake
# would otherwise turn the relative path into an absolute one.
LIBNFS_CONF_OPTS = \
	-DENABLE_DOCUMENTATION=OFF \
	-DENABLE_EXAMPLES=OFF \
	-DENABLE_NFS4_2=ON \
	-DENABLE_TESTS=OFF \
	-DENABLE_UTILS=ON \
	-DINSTALL_CMAKE_DIR:STRING=lib/cmake/libnfs

# AUTO, as RPC-with-TLS also needs kTLS support in the kernel headers
ifeq ($(BR2_PACKAGE_GNUTLS),y)
LIBNFS_CONF_OPTS += -DENABLE_TLS=AUTO
LIBNFS_DEPENDENCIES += gnutls
else
LIBNFS_CONF_OPTS += -DENABLE_TLS=OFF
endif

ifeq ($(BR2_PACKAGE_LIBKRB5),y)
LIBNFS_CONF_OPTS += -DENABLE_KRB5=ON
LIBNFS_DEPENDENCIES += libkrb5
else
LIBNFS_CONF_OPTS += -DENABLE_KRB5=OFF
endif

ifeq ($(BR2_PACKAGE_LIBTIRPC),y)
LIBNFS_DEPENDENCIES += libtirpc
endif

ifeq ($(BR2_PACKAGE_RDMA_CORE),y)
LIBNFS_CONF_OPTS += -DENABLE_RDMA=ON
LIBNFS_DEPENDENCIES += rdma-core
else
LIBNFS_CONF_OPTS += -DENABLE_RDMA=OFF
endif

ifeq ($(BR2_TOOLCHAIN_HAS_THREADS),y)
LIBNFS_CONF_OPTS += -DENABLE_MULTITHREADING=ON
else
LIBNFS_CONF_OPTS += -DENABLE_MULTITHREADING=OFF
endif

$(eval $(cmake-package))
