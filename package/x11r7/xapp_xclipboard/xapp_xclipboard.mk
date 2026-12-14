################################################################################
#
# xapp_xclipboard
#
################################################################################

XAPP_XCLIPBOARD_VERSION = 1.1.6
XAPP_XCLIPBOARD_SOURCE = xclipboard-$(XAPP_XCLIPBOARD_VERSION).tar.xz
XAPP_XCLIPBOARD_SITE = https://xorg.freedesktop.org/archive/individual/app
XAPP_XCLIPBOARD_LICENSE = MIT
XAPP_XCLIPBOARD_LICENSE_FILES = COPYING
XAPP_XCLIPBOARD_DEPENDENCIES = host-pkgconf xlib_libXaw xlib_libXmu xlib_libXt
XAPP_XCLIPBOARD_CONF_OPTS = -Dappdefaultdir=/usr/share/X11/app-defaults

ifeq ($(BR2_PACKAGE_XLIB_LIBXKBFILE),y)
XAPP_XCLIPBOARD_CONF_OPTS += -Dxkb=enabled
XAPP_XCLIPBOARD_DEPENDENCIES += xlib_libxkbfile
else
XAPP_XCLIPBOARD_CONF_OPTS += -Dxkb=disabled
endif

$(eval $(meson-package))
