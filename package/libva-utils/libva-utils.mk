################################################################################
#
# libva-utils
#
################################################################################

LIBVA_UTILS_VERSION = 2.24.0
LIBVA_UTILS_SITE = $(call github,intel,libva-utils,$(LIBVA_UTILS_VERSION))
LIBVA_UTILS_LICENSE = MIT
LIBVA_UTILS_LICENSE_FILES = COPYING
LIBVA_UTILS_DEPENDENCIES = host-pkgconf libdrm libva
LIBVA_UTILS_CONF_OPTS = -Ddrm=true -Dwin32=false

ifeq ($(BR2_PACKAGE_XORG7),y)
LIBVA_UTILS_CONF_OPTS += -Dx11=true
LIBVA_UTILS_DEPENDENCIES += xlib_libX11
else
LIBVA_UTILS_CONF_OPTS += -Dx11=false
endif

ifeq ($(BR2_PACKAGE_WAYLAND),y)
LIBVA_UTILS_CONF_OPTS += -Dwayland=true
LIBVA_UTILS_DEPENDENCIES += wayland
else
LIBVA_UTILS_CONF_OPTS += -Dwayland=false
endif

$(eval $(meson-package))
