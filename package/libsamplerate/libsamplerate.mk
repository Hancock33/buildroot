################################################################################
#
# libsamplerate
#
################################################################################

LIBSAMPLERATE_VERSION = 0.2.2
LIBSAMPLERATE_SOURCE = libsamplerate-$(LIBSAMPLERATE_VERSION).tar.xz
LIBSAMPLERATE_SITE = https://github.com/libsndfile/libsamplerate/releases/download/$(LIBSAMPLERATE_VERSION)
LIBSAMPLERATE_INSTALL_STAGING = YES
# alsa, fftw and sndfile are only used for examples and tests so it
# doesn't make sense to support them as optional dependencies
LIBSAMPLERATE_CONF_OPTS = \
	-DBUILD_TESTING=OFF \
	-DLIBSAMPLERATE_EXAMPLES=OFF
LIBSAMPLERATE_LICENSE = BSD-2-Clause
LIBSAMPLERATE_LICENSE_FILES = COPYING
LIBSAMPLERATE_CPE_ID_VALID = YES

$(eval $(cmake-package))
