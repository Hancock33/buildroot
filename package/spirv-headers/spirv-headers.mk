################################################################################
#
# spirv-headers
#
################################################################################
# Version: Commits on Dec 04, 2026
SPIRV_HEADERS_VERSION = fb7d5ab23313c09950e95d55d88366a2ce6f40c6
SPIRV_HEADERS_SITE = $(call github,KhronosGroup,SPIRV-Headers,$(SPIRV_HEADERS_VERSION))
SPIRV_HEADERS_LICENSE = MIT
SPIRV_HEADERS_LICENSE_FILES = LICENSE

SPIRV_HEADERS_INSTALL_STAGING = YES
SPIRV_HEADERS_INSTALL_TARGET = NO

$(eval $(cmake-package))
$(eval $(host-cmake-package))
