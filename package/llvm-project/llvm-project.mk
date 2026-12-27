################################################################################
#
# llvm-project
#
################################################################################

LLVM_PROJECT_VERSION_MAJOR = 23
LLVM_PROJECT_VERSION = $(LLVM_PROJECT_VERSION_MAJOR).1.8
LLVM_PROJECT_SITE = https://github.com/llvm/llvm-project/releases/download/llvmorg-$(LLVM_PROJECT_VERSION)
LLVM_PROJECT_SOURCE = llvm-project-$(LLVM_PROJECT_VERSION).src.tar.xz

# CCACHE_COMPILERCHECK value for host-clang, which has no toolchain wrapper to
# set one. By default ccache uses the mtime, so rebuilding host-clang would
# miss the whole cache. Use the version and the llvm/clang patches instead, and
# the default target, so that a cache can be shared by several targets.
TARGET_CLANG_CCACHE_CHECK := string:clang-$(LLVM_PROJECT_VERSION)-$(GNU_TARGET_NAME)-$(shell \
	cat /dev/null $(sort $(wildcard \
		$(foreach p,llvm clang,\
			package/llvm-project/$(p)/*.patch \
			package/llvm-project/$(p)/$(LLVM_PROJECT_VERSION)/*.patch \
			$(addsuffix /$(p)/*.patch,$(call qstrip,$(BR2_GLOBAL_PATCH_DIR))) \
			$(addsuffix /$(p)/$(LLVM_PROJECT_VERSION)/*.patch,$(call qstrip,$(BR2_GLOBAL_PATCH_DIR)))))) \
	| sha256sum | cut -c -16)

# Flags to build host-llvm and host-clang with the profile collected while
# building host-llvm. A mismatch only means the profile of that function is
# ignored, so don't make it fatal.
LLVM_PROJECT_PGO_USE_FLAGS = \
	-fprofile-use \
	-fprofile-reproducible=parallel-runs \
	-Wno-error=coverage-mismatch

include $(sort $(wildcard package/llvm-project/*/*.mk))
