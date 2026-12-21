################################################################################
#
# adwaita-icon-theme
#
################################################################################

ADWAITA_ICON_THEME_VERSION_MAJOR = 51
ADWAITA_ICON_THEME_VERSION = $(ADWAITA_ICON_THEME_VERSION_MAJOR).0
ADWAITA_ICON_THEME_SITE = https://download.gnome.org/sources/adwaita-icon-theme/$(ADWAITA_ICON_THEME_VERSION_MAJOR)
ADWAITA_ICON_THEME_SOURCE = adwaita-icon-theme-$(ADWAITA_ICON_THEME_VERSION).tar.xz
ADWAITA_ICON_THEME_INSTALL_STAGING = YES
ADWAITA_ICON_THEME_LICENSE = LGPL-3.0 or CC-BY-SA-3.0
ADWAITA_ICON_THEME_LICENSE_FILES = COPYING COPYING_LGPL COPYING_CCBYSA3
 # batocera - add host-librsvg
ADWAITA_ICON_THEME_DEPENDENCIES = host-libgtk3 host-librsvg librsvg hicolor-icon-theme

# batocera - meson skips the icon cache when installing to DESTDIR
define ADWAITA_ICON_THEME_UPDATE_ICON_CACHE
	$(HOST_DIR)/bin/gtk-update-icon-cache -qtf \
		$(TARGET_DIR)/usr/share/icons/Adwaita
endef
ADWAITA_ICON_THEME_POST_INSTALL_TARGET_HOOKS += ADWAITA_ICON_THEME_UPDATE_ICON_CACHE

$(eval $(meson-package))
