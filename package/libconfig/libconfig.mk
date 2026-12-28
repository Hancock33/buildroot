################################################################################
#
# libconfig
#
################################################################################

LIBCONFIG_VERSION = 1.8.3
LIBCONFIG_SITE = https://hyperrealm.github.io/libconfig/dist
LIBCONFIG_LICENSE = LGPL-2.1+
LIBCONFIG_LICENSE_FILES = COPYING.LIB
LIBCONFIG_INSTALL_STAGING = YES
LIBCONFIG_CONF_OPTS = \
	-DBUILD_EXAMPLES=OFF \
	-DBUILD_FUZZERS=OFF \
	-DBUILD_TESTS=OFF

ifeq ($(BR2_INSTALL_LIBSTDCPP),y)
LIBCONFIG_CONF_OPTS += -DBUILD_CXX=ON
else
LIBCONFIG_CONF_OPTS += -DBUILD_CXX=OFF
endif

$(eval $(cmake-package))
