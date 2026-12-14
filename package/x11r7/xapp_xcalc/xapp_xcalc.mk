################################################################################
#
# xapp_xcalc
#
################################################################################

XAPP_XCALC_VERSION = 1.1.3
XAPP_XCALC_SOURCE = xcalc-$(XAPP_XCALC_VERSION).tar.xz
XAPP_XCALC_SITE = https://xorg.freedesktop.org/releases/individual/app
XAPP_XCALC_LICENSE = MIT
XAPP_XCALC_LICENSE_FILES = COPYING
XAPP_XCALC_DEPENDENCIES = host-pkgconf xlib_libXaw
XAPP_XCALC_CONF_OPTS = -Dappdefaultdir=/usr/share/X11/app-defaults

$(eval $(meson-package))
