################################################################################
#
# dht
#
################################################################################

DHT_VERSION = 0.28
DHT_SITE = $(call github,transmission,dht,dht-$(DHT_VERSION))
DHT_LICENSE = MIT
DHT_LICENSE_FILES = LICENCE
DHT_INSTALL_STAGING = YES

$(eval $(cmake-package))
