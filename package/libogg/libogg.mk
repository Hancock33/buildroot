################################################################################
#
# libogg
#
################################################################################

LIBOGG_VERSION = 1.3.6
LIBOGG_SOURCE = libogg-$(LIBOGG_VERSION).tar.xz
LIBOGG_SITE = http://downloads.xiph.org/releases/ogg
LIBOGG_LICENSE = BSD-3-Clause
LIBOGG_LICENSE_FILES = COPYING

LIBOGG_INSTALL_STAGING = YES
LIBOGG_DEPENDENCIES = host-pkgconf

# batocera - use cmake
# CMake does not install ogg.m4, which provides XIPH_PATH_OGG to
# autoreconfigured packages such as tremor
define LIBOGG_INSTALL_M4
	$(INSTALL) -D -m 0644 $(@D)/ogg.m4 $(STAGING_DIR)/usr/share/aclocal/ogg.m4
endef
LIBOGG_POST_INSTALL_STAGING_HOOKS += LIBOGG_INSTALL_M4

$(eval $(cmake-package))
