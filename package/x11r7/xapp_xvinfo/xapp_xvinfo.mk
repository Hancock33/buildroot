################################################################################
#
# xapp_xvinfo
#
################################################################################

XAPP_XVINFO_VERSION = 1.1.6
XAPP_XVINFO_SOURCE = xvinfo-$(XAPP_XVINFO_VERSION).tar.xz
XAPP_XVINFO_SITE = https://xorg.freedesktop.org/archive/individual/app
XAPP_XVINFO_LICENSE = MIT
XAPP_XVINFO_LICENSE_FILES = COPYING
XAPP_XVINFO_DEPENDENCIES = host-pkgconf xlib_libX11 xlib_libXv

$(eval $(meson-package))
