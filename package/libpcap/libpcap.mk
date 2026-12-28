################################################################################
#
# libpcap
#
################################################################################

LIBPCAP_VERSION = 1.11.1
LIBPCAP_SITE = https://www.tcpdump.org/release
LIBPCAP_LICENSE = BSD-3-Clause
LIBPCAP_LICENSE_FILES = LICENSE
LIBPCAP_CPE_ID_VENDOR = tcpdump
LIBPCAP_INSTALL_STAGING = YES
LIBPCAP_DEPENDENCIES = host-flex host-bison host-pkgconf
HOST_LIBPCAP_DEPENDENCIES = host-flex host-bison host-pkgconf

LIBPCAP_CFLAGS = $(TARGET_CFLAGS)
# The static library may be linked into shared objects, so build it as PIC.
# Disable dbus to break recursive dependencies
LIBPCAP_CONF_OPTS = \
	-DCMAKE_POSITION_INDEPENDENT_CODE=ON \
	-DDISABLE_DAG=ON \
	-DDISABLE_DBUS=ON \
	-DDISABLE_NETMAP=ON \
	-DDISABLE_SNF=ON \
	-DENABLE_REMOTE=OFF \
	-DPCAP_TYPE=linux \
	-DYYDEBUG=OFF
HOST_LIBPCAP_CONF_OPTS = \
	-DBUILD_WITH_LIBNL=OFF \
	-DDISABLE_BLUETOOTH=ON \
	-DDISABLE_DAG=ON \
	-DDISABLE_DBUS=ON \
	-DDISABLE_NETMAP=ON \
	-DDISABLE_RDMA=ON \
	-DDISABLE_SNF=ON \
	-DENABLE_REMOTE=OFF \
	-DPCAP_TYPE=linux \
	-DYYDEBUG=OFF
LIBPCAP_CONFIG_SCRIPTS = pcap-config

ifeq ($(BR2_PACKAGE_BLUEZ5_UTILS_HEADERS),y)
LIBPCAP_DEPENDENCIES += bluez5_utils-headers
LIBPCAP_CONF_OPTS += -DDISABLE_BLUETOOTH=OFF
else
LIBPCAP_CONF_OPTS += -DDISABLE_BLUETOOTH=ON
endif

ifeq ($(BR2_PACKAGE_LIBNL),y)
LIBPCAP_DEPENDENCIES += libnl
LIBPCAP_CONF_OPTS += -DBUILD_WITH_LIBNL=ON
else
LIBPCAP_CONF_OPTS += -DBUILD_WITH_LIBNL=OFF
endif

ifeq ($(BR2_PACKAGE_RDMA_CORE),y)
LIBPCAP_DEPENDENCIES += rdma-core
LIBPCAP_CONF_OPTS += -DDISABLE_RDMA=OFF
else
LIBPCAP_CONF_OPTS += -DDISABLE_RDMA=ON
endif

ifeq ($(BR2_TOOLCHAIN_HAS_GCC_BUG_104028),y)
LIBPCAP_CFLAGS += -O2
endif

LIBPCAP_CONF_OPTS += -DCMAKE_C_FLAGS="$(LIBPCAP_CFLAGS)"

$(eval $(cmake-package))
$(eval $(host-cmake-package))
