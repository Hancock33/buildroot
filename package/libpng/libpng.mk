################################################################################
#
# libpng
#
################################################################################

LIBPNG_VERSION = 1.6.59
LIBPNG_SERIES = 16
LIBPNG_SOURCE = libpng-$(LIBPNG_VERSION).tar.xz
LIBPNG_SITE = https://downloads.sourceforge.net/project/libpng/libpng$(LIBPNG_SERIES)/$(LIBPNG_VERSION)
LIBPNG_LICENSE = Libpng-2.0
LIBPNG_LICENSE_FILES = LICENSE
LIBPNG_CPE_ID_VENDOR = libpng
LIBPNG_INSTALL_STAGING = YES
LIBPNG_DEPENDENCIES = zlib
HOST_LIBPNG_DEPENDENCIES = host-zlib
LIBPNG_CONFIG_SCRIPTS = libpng$(LIBPNG_SERIES)-config libpng-config

# Don't let debug builds rename the library to libpng16d
LIBPNG_CONF_OPTS = \
	-DPNG_DEBUG_POSTFIX="" \
	-DPNG_SHARED=$(if $(BR2_STATIC_LIBS),OFF,ON) \
	-DPNG_STATIC=$(if $(BR2_SHARED_LIBS),OFF,ON) \
	-DPNG_TESTS=OFF \
	-DPNG_TOOLS=OFF

HOST_LIBPNG_CONF_OPTS = \
	-DPNG_SHARED=ON \
	-DPNG_STATIC=OFF \
	-DPNG_TESTS=OFF \
	-DPNG_TOOLS=OFF

ifeq ($(BR2_aarch64),y)
LIBPNG_CONF_OPTS += -DPNG_ARM_NEON=on
else ifeq ($(BR2_ARM_CPU_HAS_NEON):$(BR2_ARM_SOFT_FLOAT),y:)
LIBPNG_CONF_OPTS += \
	-DPNG_ARM_NEON=on \
	-DCMAKE_C_FLAGS="$(TARGET_CFLAGS) -mfpu=neon"
else
LIBPNG_CONF_OPTS += -DPNG_ARM_NEON=off
endif

ifeq ($(BR2_X86_CPU_HAS_SSE2),y)
LIBPNG_CONF_OPTS += -DPNG_INTEL_SSE=on
else
LIBPNG_CONF_OPTS += -DPNG_INTEL_SSE=off
endif

# Unlike autotools, CMake forces these on without checking the CPU
LIBPNG_CONF_OPTS += \
	-DPNG_MIPS_MMI=off \
	-DPNG_MIPS_MSA=off \
	-DPNG_POWERPC_VSX=$(if $(BR2_POWERPC_CPU_HAS_VSX),on,off)

$(eval $(cmake-package))
$(eval $(host-cmake-package))
