################################################################################
#
# clang-wrapper
#
################################################################################

# Installs $(GNU_TARGET_NAME)-clang, -clang++ and -clang-cpp, which call
# host-clang through the Buildroot toolchain wrapper. They are used to build
# the target packages when BR2_TARGET_COMPILER_CLANG is enabled.

CLANG_WRAPPER_LICENSE = GPL-2.0

HOST_CLANG_WRAPPER_DEPENDENCIES = host-clang

# The internal gcc is configured with the default architecture options, clang
# has to be told about them.
HOST_CLANG_WRAPPER_COMMON_ARGS = \
	-DBR_CLANG_PREFIX='"$(GNU_TARGET_NAME)-"' \
	$(if $(GCC_TARGET_ARCH),-DBR_ARCH='"$(GCC_TARGET_ARCH)"') \
	$(if $(GCC_TARGET_CPU),-DBR_CPU='"$(GCC_TARGET_CPU)"') \
	$(if $(GCC_TARGET_FPU),-DBR_FPU='"$(GCC_TARGET_FPU)"') \
	$(if $(GCC_TARGET_FLOAT_ABI),-DBR_FLOAT_ABI='"$(GCC_TARGET_FLOAT_ABI)"') \
	$(if $(GCC_TARGET_MODE),-DBR_MODE='"$(GCC_TARGET_MODE)"')

# clang only knows the aarch64 lp64 ABI as the default one, not by its name
ifeq ($(BR2_aarch64),)
HOST_CLANG_WRAPPER_COMMON_ARGS += \
	$(if $(GCC_TARGET_ABI),-DBR_ABI='"$(GCC_TARGET_ABI)"')
endif

HOST_CLANG_WRAPPER_TOOLCHAIN_WRAPPER_ARGS = $(HOST_CLANG_WRAPPER_COMMON_ARGS)

# The options added by the wrapper are not visible to ccache when it is called
# before the wrapper (cmake packages), so make them part of the compiler check.
ifeq ($(BR2_TARGET_COMPILER_CLANG)$(BR2_CCACHE),yy)
TARGET_CLANG_WRAPPER_CCACHE_CHECK := $(TARGET_CLANG_CCACHE_CHECK)-$(shell \
	printf '%s\n' $(subst $(BASE_DIR),@BASE_DIR@,\
		$(TOOLCHAIN_WRAPPER_ARGS) $(HOST_CLANG_WRAPPER_COMMON_ARGS)) \
	| cat - toolchain/toolchain-wrapper.c | sha256sum | cut -c -16)
HOST_CLANG_WRAPPER_TOOLCHAIN_WRAPPER_ARGS += \
	-DBR_CCACHE_HASH='"$(patsubst string:%,%,$(TARGET_CLANG_WRAPPER_CCACHE_CHECK))"'
endif

define HOST_CLANG_WRAPPER_BUILD_CMDS
	$(TOOLCHAIN_WRAPPER_BUILD)
endef

# ccache detects the type of compiler from the name of the real file, so it
# must contain "clang".
# cmake only looks for the tools with the same prefix as the compiler: it needs
# clang-scan-deps for C++20 modules, llvm-ar and llvm-ranlib for LTO.
define HOST_CLANG_WRAPPER_INSTALL_CMDS
	$(INSTALL) -D -m 0755 $(@D)/toolchain-wrapper \
		$(HOST_DIR)/bin/toolchain-wrapper-clang
	$(foreach t,clang clang++ clang-cpp,\
		ln -snf toolchain-wrapper-clang \
			$(HOST_DIR)/bin/$(GNU_TARGET_NAME)-$(t)$(sep))
	$(foreach t,clang-scan-deps llvm-ar llvm-ranlib,\
		ln -snf $(t) $(HOST_DIR)/bin/$(GNU_TARGET_NAME)-$(t)$(sep))
endef

$(eval $(host-generic-package))
