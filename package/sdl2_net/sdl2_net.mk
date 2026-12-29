################################################################################
#
# sdl2_net
#
################################################################################

SDL2_NET_VERSION = 2.4.0
SDL2_NET_SOURCE = SDL2_net-$(SDL2_NET_VERSION).tar.gz
SDL2_NET_SITE = https://www.libsdl.org/projects/SDL_net/release
SDL2_NET_LICENSE = Zlib
SDL2_NET_LICENSE_FILES = LICENSE.txt
SDL2_NET_INSTALL_STAGING = YES
SDL2_NET_SUPPORTS_IN_SOURCE_BUILD = NO
SDL2_NET_DEPENDENCIES = sdl2
# Keep the same library name in debug builds
SDL2_NET_CONF_OPTS = \
	-DSDL2NET_DEBUG_POSTFIX= \
	-DSDL2NET_SAMPLES=OFF

$(eval $(cmake-package))
