################################################################################
#
# xdriver_xf86-input-vmmouse
#
################################################################################

XDRIVER_XF86_INPUT_VMMOUSE_VERSION = 13.2.1
XDRIVER_XF86_INPUT_VMMOUSE_SOURCE = xf86-input-vmmouse-$(XDRIVER_XF86_INPUT_VMMOUSE_VERSION).tar.xz
XDRIVER_XF86_INPUT_VMMOUSE_SITE = https://xorg.freedesktop.org/archive/individual/driver
XDRIVER_XF86_INPUT_VMMOUSE_LICENSE = MIT
XDRIVER_XF86_INPUT_VMMOUSE_LICENSE_FILES = COPYING
XDRIVER_XF86_INPUT_VMMOUSE_DEPENDENCIES = xserver_xorg-server xorgproto host-pkgconf

ifeq ($(BR2_PACKAGE_HAS_UDEV),y)
XDRIVER_XF86_INPUT_VMMOUSE_CONF_OPTS += -Dlibudev=enabled
XDRIVER_XF86_INPUT_VMMOUSE_DEPENDENCIES += udev
else
XDRIVER_XF86_INPUT_VMMOUSE_CONF_OPTS += -Dlibudev=disabled
endif

$(eval $(meson-package))
