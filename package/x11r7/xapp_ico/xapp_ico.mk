################################################################################
#
# xapp_ico
#
################################################################################

XAPP_ICO_VERSION = 1.0.7
XAPP_ICO_SOURCE = ico-$(XAPP_ICO_VERSION).tar.xz
XAPP_ICO_SITE = https://xorg.freedesktop.org/archive/individual/app
XAPP_ICO_LICENSE = MIT
XAPP_ICO_LICENSE_FILES = COPYING
XAPP_ICO_DEPENDENCIES = host-pkgconf xlib_libX11

$(eval $(meson-package))
