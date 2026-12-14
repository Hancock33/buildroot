################################################################################
#
# xapp_xstdcmap
#
################################################################################

XAPP_XSTDCMAP_VERSION = 1.0.6
XAPP_XSTDCMAP_SOURCE = xstdcmap-$(XAPP_XSTDCMAP_VERSION).tar.xz
XAPP_XSTDCMAP_SITE = https://xorg.freedesktop.org/archive/individual/app
XAPP_XSTDCMAP_LICENSE = MIT
XAPP_XSTDCMAP_LICENSE_FILES = COPYING
XAPP_XSTDCMAP_DEPENDENCIES = host-pkgconf xlib_libX11 xlib_libXmu

$(eval $(meson-package))
