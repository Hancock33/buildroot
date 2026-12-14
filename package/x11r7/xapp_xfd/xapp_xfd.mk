################################################################################
#
# xapp_xfd
#
################################################################################

XAPP_XFD_VERSION = 1.1.6
XAPP_XFD_SOURCE = xfd-$(XAPP_XFD_VERSION).tar.xz
XAPP_XFD_SITE = https://xorg.freedesktop.org/archive/individual/app
XAPP_XFD_LICENSE = MIT
XAPP_XFD_LICENSE_FILES = COPYING
XAPP_XFD_DEPENDENCIES = host-pkgconf \
	freetype \
	fontconfig \
	xlib_libXaw \
	xlib_libXft \
	$(TARGET_NLS_DEPENDENCIES)
XAPP_XFD_CONF_OPTS = -Dappdefaultdir=/usr/share/X11/app-defaults

ifeq ($(BR2_PACKAGE_XLIB_LIBXKBFILE),y)
XAPP_XFD_CONF_OPTS += -Dxkb=enabled
XAPP_XFD_DEPENDENCIES += xlib_libxkbfile
else
XAPP_XFD_CONF_OPTS += -Dxkb=disabled
endif

$(eval $(meson-package))
