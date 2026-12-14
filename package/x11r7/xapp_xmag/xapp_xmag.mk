################################################################################
#
# xapp_xmag
#
################################################################################

XAPP_XMAG_VERSION = 1.0.9
XAPP_XMAG_SOURCE = xmag-$(XAPP_XMAG_VERSION).tar.xz
XAPP_XMAG_SITE = https://xorg.freedesktop.org/archive/individual/app
XAPP_XMAG_LICENSE = MIT
XAPP_XMAG_LICENSE_FILES = COPYING
XAPP_XMAG_DEPENDENCIES = host-pkgconf xlib_libXaw
XAPP_XMAG_CONF_OPTS = -Dappdefaultdir=/usr/share/X11/app-defaults

$(eval $(meson-package))
