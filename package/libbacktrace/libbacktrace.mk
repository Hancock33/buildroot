################################################################################
#
# libbacktrace
#
################################################################################

LIBBACKTRACE_VERSION = 0b9b49cf4a2c9229fc052d6716e1528b2f23e91a
LIBBACKTRACE_SITE = $(call github,ianlancetaylor,libbacktrace,$(LIBBACKTRACE_VERSION))
LIBBACKTRACE_LICENSE = BSD-3C-like
LIBBACKTRACE_LICENSE_FILES = LICENSE
LIBBACKTRACE_INSTALL_STAGING = YES

$(eval $(autotools-package))
