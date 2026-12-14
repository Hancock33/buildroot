################################################################################
#
# xapp_xlsatoms
#
################################################################################

XAPP_XLSATOMS_VERSION = 1.1.5
XAPP_XLSATOMS_SOURCE = xlsatoms-$(XAPP_XLSATOMS_VERSION).tar.xz
XAPP_XLSATOMS_SITE = https://xorg.freedesktop.org/archive/individual/app
XAPP_XLSATOMS_LICENSE = MIT
XAPP_XLSATOMS_LICENSE_FILES = COPYING
XAPP_XLSATOMS_DEPENDENCIES = host-pkgconf xlib_libX11 xlib_libXmu

$(eval $(meson-package))
