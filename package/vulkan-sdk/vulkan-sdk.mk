################################################################################
#
# vulkan-sdk
#
################################################################################
# Version: Commits on Dec 04, 2026
VULKAN_SDK_VERSION = 14a0f437cd0991f7615044b0664d2fc297e95363
VULKAN_SDK_SITE = $(call github,zeux,volk,$(VULKAN_SDK_VERSION))
VULKAN_SDK_LICENSE = MIT
VULKAN_SDK_LICENSE_FILES = LICENSE.md
VULKAN_SDK_INSTALL_STAGING = YES

VULKAN_SDK_DEPENDENCIES = vulkan-headers

VULKAN_SDK_CONF_OPTS += -DVOLK_INSTALL=ON

$(eval $(cmake-package))
