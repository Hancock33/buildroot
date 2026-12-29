################################################################################
#
# llvm-openmp
#
################################################################################

LLVM_OPENMP_VERSION = $(LLVM_PROJECT_VERSION)
LLVM_OPENMP_SITE = $(LLVM_PROJECT_SITE)
LLVM_OPENMP_SOURCE = $(LLVM_PROJECT_SOURCE)
LLVM_OPENMP_DL_SUBDIR = llvm-project
LLVM_OPENMP_LICENSE = Apache-2.0 with exceptions
LLVM_OPENMP_LICENSE_FILES = LICENSE.TXT
LLVM_OPENMP_CPE_ID_VENDOR = llvm
LLVM_OPENMP_SUBDIR = runtimes
LLVM_OPENMP_SUPPORTS_IN_SOURCE_BUILD = NO

LLVM_OPENMP_DEPENDENCIES = host-python3
LLVM_OPENMP_INSTALL_STAGING = YES

# openmp can only be built through the runtimes directory. LLVM_BINARY_DIR is
# left unset on purpose, so that host-llvm is not used: its settings are not
# the ones of the target.
#
# The aliases would replace the libgomp.so of gcc.
LLVM_OPENMP_CONF_OPTS = \
	-DLLVM_ENABLE_RUNTIMES=openmp \
	-DLLVM_DEFAULT_TARGET_TRIPLE=$(GNU_TARGET_NAME) \
	-DLLVM_ENABLE_PER_TARGET_RUNTIME_DIR=OFF \
	-DLLVM_INCLUDE_DOCS=OFF \
	-DLLVM_INCLUDE_TESTS=OFF \
	-DLIBOMP_INSTALL_ALIASES=OFF \
	-DLIBOMP_OMPD_GDB_SUPPORT=OFF \
	-DOPENMP_ENABLE_OMPT_TOOLS=OFF \
	-DPython3_EXECUTABLE=$(HOST_DIR)/bin/python3

$(eval $(cmake-package))
