################################################################################
#
# libmodplug
#
################################################################################

LIBMODPLUG_VERSION = e1930a2f23607ae1af0ed2362bcc9e49293e2fc7
LIBMODPLUG_SITE = $(call github,Konstanty,libmodplug,$(LIBMODPLUG_VERSION))
LIBMODPLUG_INSTALL_STAGING = YES
LIBMODPLUG_LICENSE = Public Domain
LIBMODPLUG_LICENSE_FILES = COPYING
LIBMODPLUG_CPE_ID_VENDOR = konstanty_bialkowski
# Our version is actually newer than this, but having this allows to
# not have reports about CVEs for versions older than 0.8.9.0.
LIBMODPLUG_CPE_ID_VERSION = 0.8.9.0

$(eval $(cmake-package))
