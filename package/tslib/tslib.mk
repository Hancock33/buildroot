################################################################################
#
# tslib
#
################################################################################

TSLIB_VERSION = 1.24
TSLIB_SITE = https://github.com/libts/tslib/releases/download/$(TSLIB_VERSION)
TSLIB_SOURCE = tslib-$(TSLIB_VERSION).tar.xz
TSLIB_LICENSE = GPL-2.0+ (programs), LGPL-2.1+ (libraries)
TSLIB_LICENSE_FILES = COPYING

TSLIB_INSTALL_STAGING = YES

# Only export the public API, as the autotools build does
TSLIB_CONF_OPTS = \
	-DCMAKE_C_VISIBILITY_PRESET=hidden \
	-Dwith-sdl=OFF

ifeq ($(BR2_TOOLCHAIN_HEADERS_AT_LEAST_3_6),y)
TSLIB_CONF_OPTS += -DENABLE_TOOLS=ON
else
TSLIB_CONF_OPTS += -DENABLE_TOOLS=OFF
endif

# Plugins can't be loaded at runtime, so build the default ones in
ifeq ($(BR2_STATIC_LIBS),y)
TSLIB_CONF_OPTS += \
	-Dstatic-input=ON \
	-Dstatic-touchkit=ON \
	-Dstatic-waveshare=ON \
	-Dstatic-crop=ON \
	-Dstatic-debounce=ON \
	-Dstatic-dejitter=ON \
	-Dstatic-evthres=ON \
	-Dstatic-iir=ON \
	-Dstatic-invert=ON \
	-Dstatic-linear=ON \
	-Dstatic-lowpass=ON \
	-Dstatic-median=ON \
	-Dstatic-pthres=ON \
	-Dstatic-skip=ON \
	-Dstatic-variance=ON
endif

$(eval $(cmake-package))
