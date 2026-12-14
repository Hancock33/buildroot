################################################################################
#
# xapp_xlsclients
#
################################################################################

XAPP_XLSCLIENTS_VERSION = 1.1.6
XAPP_XLSCLIENTS_SOURCE = xlsclients-$(XAPP_XLSCLIENTS_VERSION).tar.xz
XAPP_XLSCLIENTS_SITE = https://xorg.freedesktop.org/archive/individual/app
XAPP_XLSCLIENTS_LICENSE = MIT
XAPP_XLSCLIENTS_LICENSE_FILES = COPYING
XAPP_XLSCLIENTS_DEPENDENCIES = host-pkgconf xlib_libX11 xlib_libXmu libxcb xcb-util

$(eval $(meson-package))
