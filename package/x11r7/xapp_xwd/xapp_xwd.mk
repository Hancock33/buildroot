################################################################################
#
# xapp_xwd
#
################################################################################

XAPP_XWD_VERSION = 1.0.10
XAPP_XWD_SOURCE = xwd-$(XAPP_XWD_VERSION).tar.xz
XAPP_XWD_SITE = https://xorg.freedesktop.org/archive/individual/app
XAPP_XWD_LICENSE = MIT
XAPP_XWD_LICENSE_FILES = COPYING
XAPP_XWD_DEPENDENCIES = host-pkgconf xlib_libX11 xlib_libXmu xlib_libxkbfile
XAPP_XWD_CONF_OPTS = -Dxkb=enabled

$(eval $(meson-package))
