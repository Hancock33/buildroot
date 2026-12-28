################################################################################
#
# pcre2
#
################################################################################

PCRE2_VERSION = 10.50
PCRE2_SITE = https://github.com/PCRE2Project/pcre2/releases/download/pcre2-$(PCRE2_VERSION)
PCRE2_SOURCE = pcre2-$(PCRE2_VERSION).tar.bz2
PCRE2_LICENSE = BSD-3-Clause
PCRE2_LICENSE_FILES = LICENCE.md
PCRE2_CPE_ID_VENDOR = pcre
PCRE2_INSTALL_STAGING = YES
PCRE2_CONFIG_SCRIPTS = pcre2-config

PCRE2_CONF_OPTS = \
	-Dpcre2_build_pcre2_8=true \
	-Dpcre2_build_pcre2_16=$(if $(BR2_PACKAGE_PCRE2_16),true,false) \
	-Dpcre2_build_pcre2_32=$(if $(BR2_PACKAGE_PCRE2_32),true,false) \
	-Dpcre2_build_tests=false \
	-Dpcre2_support_libbz2=disabled \
	-Dpcre2_support_libreadline=disabled \
	-Dpcre2_support_libz=disabled

ifeq ($(BR2_PACKAGE_PCRE2_JIT),y)
PCRE2_CONF_OPTS += -Dpcre2_support_jit=enabled
PCRE2_LICENSE += BSD-2-Clause
PCRE2_LICENSE_FILES += deps/sljit/LICENSE
else
PCRE2_CONF_OPTS += -Dpcre2_support_jit=disabled
endif

# disable fork usage if not available
ifeq ($(BR2_USE_MMU),)
PCRE2_CONF_OPTS += -Dpcre2grep_support_callout=false
endif

# 16-bit is needed for qt6base
HOST_PCRE2_CONF_OPTS = \
	-Dpcre2_build_pcre2_8=true \
	-Dpcre2_build_pcre2_16=true \
	-Dpcre2_build_pcre2_32=false \
	-Dpcre2_build_tests=false \
	-Dpcre2_support_jit=disabled \
	-Dpcre2_support_libbz2=disabled \
	-Dpcre2_support_libreadline=disabled \
	-Dpcre2_support_libz=disabled

$(eval $(meson-package))
$(eval $(host-meson-package))
