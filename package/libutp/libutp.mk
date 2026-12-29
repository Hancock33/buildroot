################################################################################
#
# libutp
#
################################################################################

LIBUTP_VERSION = 490874c44a2ecf914404b0a20e043c9755fff47b
LIBUTP_SITE = $(call github,transmission,libutp,$(LIBUTP_VERSION))
LIBUTP_LICENSE = MIT
LIBUTP_LICENSE_FILES = LICENSE
LIBUTP_INSTALL_STAGING = YES
LIBUTP_CONF_OPTS = -DLIBUTP_ENABLE_WERROR=OFF

$(eval $(cmake-package))
