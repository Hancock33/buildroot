################################################################################
#
# xapp_xwininfo
#
################################################################################

XAPP_XWININFO_VERSION = 1.1.7
XAPP_XWININFO_SOURCE = xwininfo-$(XAPP_XWININFO_VERSION).tar.xz
XAPP_XWININFO_SITE = https://xorg.freedesktop.org/archive/individual/app
XAPP_XWININFO_LICENSE = MIT
XAPP_XWININFO_LICENSE_FILES = COPYING
XAPP_XWININFO_DEPENDENCIES = host-pkgconf xlib_libX11 xlib_libXmu
XAPP_XWININFO_CONF_OPTS = -Dxcb-errors=disabled -Dxcb-icccm=disabled

$(eval $(meson-package))
