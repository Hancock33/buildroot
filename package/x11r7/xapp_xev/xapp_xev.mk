################################################################################
#
# xapp_xev
#
################################################################################

XAPP_XEV_VERSION = 1.2.7
XAPP_XEV_SOURCE = xev-$(XAPP_XEV_VERSION).tar.xz
XAPP_XEV_SITE = https://xorg.freedesktop.org/archive/individual/app
XAPP_XEV_LICENSE = MIT
XAPP_XEV_LICENSE_FILES = COPYING
XAPP_XEV_DEPENDENCIES = host-pkgconf xlib_libX11 xlib_libXrandr

$(eval $(meson-package))
