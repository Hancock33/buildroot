################################################################################
#
# ncdu
#
################################################################################

NCDU_VERSION = 1.24.1
NCDU_SITE = https://github.com/BratishkaErik/ncdu/releases/download/v$(NCDU_VERSION)
NCDU_SOURCE = ncdu-$(NCDU_VERSION)-src.tar.gz

NCDU_DEPENDENCIES = host-pkgconf ncurses

NCDU_LICENSE = MIT
NCDU_LICENSE_FILES = COPYING

$(eval $(autotools-package))
