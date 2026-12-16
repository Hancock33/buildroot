################################################################################
#
# python-qrcode
#
################################################################################

PYTHON_QRCODE_VERSION = 8.3
PYTHON_QRCODE_SOURCE = qrcode-$(PYTHON_QRCODE_VERSION).tar.gz
PYTHON_QRCODE_SITE = https://files.pythonhosted.org/packages/8a/0b/99b0ad7bdc0584671d8ba3f3d2a5ef44b330b848e6ef68b67cdef32ef3b8
PYTHON_QRCODE_SETUP_TYPE = poetry
PYTHON_QRCODE_LICENSE = BSD-3-Clause
PYTHON_QRCODE_LICENSE_FILES = LICENSE

$(eval $(python-package))
