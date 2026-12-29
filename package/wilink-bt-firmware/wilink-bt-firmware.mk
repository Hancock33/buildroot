################################################################################
#
# wilink-bt-firmware
#
################################################################################

WILINK_BT_FIRMWARE_VERSION = 3aa1d75f3c2ae77f6e4d36194e3d281b899ab149
WILINK_BT_FIRMWARE_SITE = https://git.ti.com/git/ti-bt/service-packs.git
WILINK_BT_FIRMWARE_SITE_METHOD = git
WILINK_BT_FIRMWARE_LICENSE = PROPRIETARY
WILINK_BT_FIRMWARE_LICENSE_FILES = LICENSE

define WILINK_BT_FIRMWARE_INSTALL_TARGET_CMDS
	mkdir -p $(TARGET_DIR)/lib/firmware/ti-connectivity
	cp $(@D)/initscripts/TIInit_*.bts $(TARGET_DIR)/lib/firmware/ti-connectivity
endef

$(eval $(generic-package))
