################################################################################
#
# sdl2_ttf
#
################################################################################

SDL2_TTF_VERSION = 2.24.0
SDL2_TTF_SOURCE = SDL2_ttf-$(SDL2_TTF_VERSION).tar.gz
SDL2_TTF_SITE = https://www.libsdl.org/projects/SDL_ttf/release
SDL2_TTF_LICENSE = Zlib
SDL2_TTF_LICENSE_FILES = LICENSE.txt
SDL2_TTF_INSTALL_STAGING = YES
SDL2_TTF_DEPENDENCIES = sdl2 freetype host-pkgconf
SDL2_TTF_SUPPORTS_IN_SOURCE_BUILD = NO
# Keep the same library name in debug builds
SDL2_TTF_CONF_OPTS = \
	-DSDL2TTF_DEBUG_POSTFIX= \
	-DSDL2TTF_SAMPLES=OFF \
	-DSDL2TTF_VENDORED=OFF

ifeq ($(BR2_PACKAGE_HARFBUZZ),y)
SDL2_TTF_DEPENDENCIES += harfbuzz
SDL2_TTF_CONF_OPTS += -DSDL2TTF_HARFBUZZ=ON
else
SDL2_TTF_CONF_OPTS += -DSDL2TTF_HARFBUZZ=OFF
endif

$(eval $(cmake-package))
