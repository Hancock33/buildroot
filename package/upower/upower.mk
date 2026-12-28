################################################################################
#
# upower
#
################################################################################

UPOWER_VERSION = 1.91.6
UPOWER_SOURCE = upower-v$(UPOWER_VERSION).tar.bz2
UPOWER_SITE = https://gitlab.freedesktop.org/upower/upower/-/archive/v$(UPOWER_VERSION)
UPOWER_LICENSE = GPL-2.0+
UPOWER_LICENSE_FILES = COPYING

# libupower-glib.so
UPOWER_INSTALL_STAGING = YES

UPOWER_DEPENDENCIES = \
	$(TARGET_NLS_DEPENDENCIES) \
	host-pkgconf \
	libgudev \
	udev

UPOWER_CONF_OPTS = \
	-Dgtk-doc=false \
	-Didevice=disabled \
	-Dinstalled_tests=false \
	-Dman=false \
	-Dsystemdsystemunitdir=/usr/lib/systemd/system \
	-Dudevhwdbdir=/lib/udev/hwdb.d \
	-Dudevrulesdir=/lib/udev/rules.d

ifeq ($(BR2_PACKAGE_GOBJECT_INTROSPECTION),y)
UPOWER_CONF_OPTS += -Dintrospection=enabled
UPOWER_DEPENDENCIES += gobject-introspection
else
UPOWER_CONF_OPTS += -Dintrospection=disabled
endif

ifeq ($(BR2_PACKAGE_POLKIT),y)
UPOWER_CONF_OPTS += -Dpolkit=enabled
UPOWER_DEPENDENCIES += polkit
else
UPOWER_CONF_OPTS += -Dpolkit=disabled
endif

$(eval $(meson-package))
