################################################################################
#
# spirv-headers
#
################################################################################
# Version: Commits on Dec 09, 2026
SPIRV_HEADERS_VERSION = 7944ae8122329d77f6618b5984bd95335828eb1a
SPIRV_HEADERS_SITE = $(call github,KhronosGroup,SPIRV-Headers,$(SPIRV_HEADERS_VERSION))
SPIRV_HEADERS_LICENSE = MIT
SPIRV_HEADERS_LICENSE_FILES = LICENSE

SPIRV_HEADERS_INSTALL_STAGING = YES
SPIRV_HEADERS_INSTALL_TARGET = NO

$(eval $(cmake-package))
$(eval $(host-cmake-package))
