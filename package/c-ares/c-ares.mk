################################################################################
#
# c-ares
#
################################################################################

C_ARES_VERSION = 1.34.9
C_ARES_SITE = https://github.com/c-ares/c-ares/releases/download/v$(C_ARES_VERSION)
C_ARES_INSTALL_STAGING = YES
C_ARES_LICENSE = MIT
C_ARES_LICENSE_FILES = LICENSE.md
C_ARES_CPE_ID_VENDOR = c-ares

C_ARES_CONF_OPTS = \
	-DCARES_BUILD_TESTS=OFF \
	-DCARES_BUILD_TOOLS=OFF \
	-DCARES_RANDOM_FILE=/dev/urandom \
	-DCARES_SYMBOL_HIDING=ON \
	-DCARES_SHARED=$(if $(BR2_STATIC_LIBS),OFF,ON) \
	-DCARES_STATIC=$(if $(BR2_SHARED_LIBS),OFF,ON)
HOST_C_ARES_CONF_OPTS = \
	-DCARES_BUILD_TESTS=OFF \
	-DCARES_BUILD_TOOLS=OFF \
	-DCARES_RANDOM_FILE=/dev/urandom \
	-DCARES_SYMBOL_HIDING=ON

$(eval $(cmake-package))
$(eval $(host-cmake-package))
