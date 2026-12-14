################################################################################
#
# xapp_xcursorgen
#
################################################################################

XAPP_XCURSORGEN_VERSION = 1.0.9
XAPP_XCURSORGEN_SOURCE = xcursorgen-$(XAPP_XCURSORGEN_VERSION).tar.xz
XAPP_XCURSORGEN_SITE = https://xorg.freedesktop.org/archive/individual/app
XAPP_XCURSORGEN_LICENSE = MIT
XAPP_XCURSORGEN_LICENSE_FILES = COPYING
XAPP_XCURSORGEN_DEPENDENCIES = host-pkgconf libpng xlib_libX11 xlib_libXcursor
HOST_XAPP_XCURSORGEN_DEPENDENCIES = host-pkgconf \
	host-libpng host-xlib_libX11 host-xlib_libXcursor

$(eval $(meson-package))
$(eval $(host-meson-package))
