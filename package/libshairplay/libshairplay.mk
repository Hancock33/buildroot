################################################################################
#
# libshairplay
#
################################################################################

LIBSHAIRPLAY_VERSION = 096b61ad14c90169f438e690d096e3fcf87e504e
LIBSHAIRPLAY_SITE = $(call github,juhovh,shairplay,$(LIBSHAIRPLAY_VERSION))
LIBSHAIRPLAY_INSTALL_STAGING = YES
LIBSHAIRPLAY_AUTORECONF = YES
LIBSHAIRPLAY_LICENSE = MIT, BSD-3-Clause, LGPL-2.1+, Zlib (ed25519)
LIBSHAIRPLAY_LICENSE_FILES = LICENSE src/lib/ed25519/license.txt
LIBSHAIRPLAY_DEPENDENCIES = host-pkgconf avahi $(if $(BR2_PACKAGE_LIBAO),libao)

$(eval $(autotools-package))
