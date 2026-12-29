################################################################################
#
# stb
#
################################################################################
# Version: Commits on Dec 11, 2026
STB_VERSION = 21866938dc8288aec83f31bb02e655a0d3847cd7
STB_SITE = $(call github,nothings,stb,$(STB_VERSION))
STB_LICENSE = Public Domain or MIT
STB_LICENSE_FILES = LICENSE
STB_INSTALL_STAGING = YES
STB_INSTALL_TARGET = NO

define STB_INSTALL_STAGING_CMDS
	mkdir -p $(STAGING_DIR)/usr/include/stb
	$(INSTALL) -m 0644 $(@D)/*.h $(STAGING_DIR)/usr/include/stb
	$(INSTALL) -D -m 0644 $(STB_PKGDIR)/stb.pc \
		$(STAGING_DIR)/usr/lib/pkgconfig/stb.pc
endef

$(eval $(generic-package))
