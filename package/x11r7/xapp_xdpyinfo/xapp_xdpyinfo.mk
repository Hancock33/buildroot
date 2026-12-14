################################################################################
#
# xapp_xdpyinfo
#
################################################################################

XAPP_XDPYINFO_VERSION = 1.4.0
XAPP_XDPYINFO_SOURCE = xdpyinfo-$(XAPP_XDPYINFO_VERSION).tar.xz
XAPP_XDPYINFO_SITE = https://xorg.freedesktop.org/archive/individual/app
XAPP_XDPYINFO_LICENSE = MIT
XAPP_XDPYINFO_LICENSE_FILES = COPYING
XAPP_XDPYINFO_CONF_OPTS = -Dxf86misc=disabled # not in BR
XAPP_XDPYINFO_DEPENDENCIES = host-pkgconf xlib_libX11 xlib_libXext xlib_libXtst \
	$(if $(BR2_PACKAGE_XLIB_LIBXI),xlib_libXi) \
	$(if $(BR2_PACKAGE_XLIB_LIBXRENDER),xlib_libXrender) \
	$(if $(BR2_PACKAGE_XLIB_LIBXCOMPOSITE),xlib_libXcomposite) \
	$(if $(BR2_PACKAGE_XLIB_LIBXXF86VM),xlib_libXxf86vm)

ifeq ($(BR2_PACKAGE_XLIB_LIBXXF86DGA),y)
XAPP_XDPYINFO_DEPENDENCIES += xlib_libXxf86dga
XAPP_XDPYINFO_CONF_OPTS += -Ddga=enabled
else
XAPP_XDPYINFO_CONF_OPTS += -Ddga=disabled
endif

ifeq ($(BR2_PACKAGE_XLIB_LIBDMX),y)
XAPP_XDPYINFO_DEPENDENCIES += xlib_libdmx
XAPP_XDPYINFO_CONF_OPTS += -Ddmx=enabled
else
XAPP_XDPYINFO_CONF_OPTS += -Ddmx=disabled
endif

ifeq ($(BR2_PACKAGE_XLIB_LIBXINERAMA),y)
XAPP_XDPYINFO_DEPENDENCIES += xlib_libXinerama
XAPP_XDPYINFO_CONF_OPTS += -Dxinerama=enabled
else
XAPP_XDPYINFO_CONF_OPTS += -Dxinerama=disabled
endif

$(eval $(meson-package))
