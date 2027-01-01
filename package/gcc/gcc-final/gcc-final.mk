################################################################################
#
# gcc-final
#
################################################################################

GCC_FINAL_VERSION = $(GCC_VERSION)
GCC_FINAL_SITE = $(GCC_SITE)
GCC_FINAL_SOURCE = $(GCC_SOURCE)
GCC_FINAL_LICENSE = GPL-3.0-with-GCC-exception
GCC_FINAL_LICENSE_FILES = COPYING.RUNTIME
HOST_GCC_FINAL_LICENSE = $(HOST_GCC_LICENSE)
HOST_GCC_FINAL_LICENSE_FILES = $(HOST_GCC_LICENSE_FILES)

GCC_FINAL_CPE_ID_VENDOR = gnu
GCC_FINAL_CPE_ID_PRODUCT = gcc

GCC_FINAL_DEPENDENCIES = host-gcc-final
GCC_FINAL_ADD_TOOLCHAIN_DEPENDENCY = NO
GCC_FINAL_INSTALL_STAGING = YES

GCC_FINAL_DL_SUBDIR = gcc
HOST_GCC_FINAL_DL_SUBDIR = gcc

HOST_GCC_FINAL_DEPENDENCIES = \
	$(HOST_GCC_COMMON_DEPENDENCIES) \
	host-zlib \
	libxcrypt \
	$(BR_LIBC)

HOST_GCC_FINAL_EXCLUDES = $(HOST_GCC_EXCLUDES)

ifneq ($(ARCH_XTENSA_OVERLAY_FILE),)
HOST_GCC_FINAL_POST_EXTRACT_HOOKS += HOST_GCC_XTENSA_OVERLAY_EXTRACT
HOST_GCC_FINAL_EXTRA_DOWNLOADS += $(ARCH_XTENSA_OVERLAY_URL)
endif

HOST_GCC_FINAL_POST_PATCH_HOOKS += HOST_GCC_APPLY_PATCHES

# gcc doesn't support in-tree build, so we create a 'build'
# subdirectory in the gcc sources, and build from there.
HOST_GCC_FINAL_SUBDIR = build

HOST_GCC_FINAL_PRE_CONFIGURE_HOOKS += HOST_GCC_CONFIGURE_SYMLINK

# We want to always build the static variants of all the gcc libraries,
# of which libstdc++, libgomp, libmudflap...
# To do so, we can not just pass --enable-static to override the generic
# --disable-static flag, otherwise gcc fails to build some of those
# libraries, see;
#   http://lists.busybox.net/pipermail/buildroot/2013-October/080412.html
#
# So we must completely override the generic commands and provide our own.
#
# $(1): build directory, relative to $(@D)
# $(2): additional flags to build the compiler itself
# $(3): additional flags to link the compiler itself
define HOST_GCC_FINAL_CONFIGURE_BUILD
	(cd $(@D)/$(1) && rm -rf config.cache; \
		$(HOST_CONFIGURE_OPTS) \
		CFLAGS="$(HOST_CFLAGS) $(2)" \
		CXXFLAGS="$(HOST_CXXFLAGS) $(2)" \
		LDFLAGS="$(HOST_LDFLAGS) $(3)" \
		$(HOST_GCC_FINAL_CONF_ENV) \
		./configure \
		--prefix="$(HOST_DIR)" \
		--sysconfdir="$(HOST_DIR)/etc" \
		--enable-static \
		$(QUIET) $(HOST_GCC_FINAL_CONF_OPTS) \
	)
endef

define HOST_GCC_FINAL_CONFIGURE_CMDS
	$(call HOST_GCC_FINAL_CONFIGURE_BUILD,$(HOST_GCC_FINAL_SUBDIR),$(HOST_GCC_FINAL_OPT_FLAGS))
endef

# 'make profiledbootstrap' only works for native compilers, so do the
# equivalent by hand: build an instrumented compiler in build-pgo, train
# it, then build the real compiler using the collected profile.
ifeq ($(BR2_PACKAGE_HOST_GCC_PGO),y)
# Same flags as gcc's own STAGEfeedback_CFLAGS. A mismatch only means the
# profile of that function is ignored, so don't make it fatal.
HOST_GCC_FINAL_OPT_FLAGS += \
	-fprofile-use \
	-fprofile-reproducible=parallel-runs \
	-Wno-error=coverage-mismatch

# The profile data is not reliably part of the ccache hash.
HOST_GCC_FINAL_MAKE_ENV += CCACHE_DISABLE=1

# Building the target libraries (libgcc, libstdc++...) is the main training
# workload. As most of them are C++, also build some C code: the zlib copy
# bundled with gcc. It has K&R prototypes, hence -std=gnu11.
#
# gcc looks for the .gcda files next to the object files, so copy them to
# the same relative location in the real build directory. Leave out those
# from configure tests, they would not match the tests of the real build.
#
# This is done at the configure step so that restarting a failed build does
# not repeat the training.
#
# -fprofile-generate is also needed in LDFLAGS to get libgcov: not everything
# is linked with CXXFLAGS, e.g. g++-mapper-server is not.
define HOST_GCC_FINAL_PGO_TRAIN
	@$(call MESSAGE,"Building instrumented compiler and collecting profile")
	rm -rf $(@D)/build-pgo
	mkdir -p $(@D)/build-pgo
	ln -sf ../configure $(@D)/build-pgo/configure
	$(call HOST_GCC_FINAL_CONFIGURE_BUILD,build-pgo,-fprofile-generate,-fprofile-generate)
	$(HOST_MAKE_ENV) $(HOST_GCC_FINAL_MAKE_ENV) $(HOST_GCC_FINAL_MAKE) \
		$(HOST_GCC_FINAL_MAKE_OPTS) -C $(@D)/build-pgo
	$(Q)for opt in -Os -O2 -O3; do \
		for f in adler32 compress crc32 deflate infback inffast \
			inflate inftrees trees uncompr; do \
			$(HOST_MAKE_ENV) $(@D)/build-pgo/gcc/xgcc \
				-B$(@D)/build-pgo/gcc/ \
				$(GCC_COMMON_TARGET_CFLAGS) -std=gnu11 $$opt \
				-c $(@D)/zlib/$$f.c \
				-o $(@D)/build-pgo/pgo-train.o || exit 1; \
		done; \
	done
	$(Q)cd $(@D)/build-pgo && \
		find . -name '*.gcda' ! -name 'conftest*' > pgo-files.list && \
		if ! grep -q '/toplev\.gcda$$' pgo-files.list; then \
			echo "ERROR: no gcc profile collected, is HOSTCC really gcc?" >&2; \
			exit 1; \
		fi && \
		tar cf pgo-files.tar -T pgo-files.list && \
		tar xf pgo-files.tar -C $(@D)/$(HOST_GCC_FINAL_SUBDIR)
	rm -rf $(@D)/build-pgo
endef
HOST_GCC_FINAL_POST_CONFIGURE_HOOKS += HOST_GCC_FINAL_PGO_TRAIN
endif # BR2_PACKAGE_HOST_GCC_PGO

# Use fat objects so that the archives work without the gcc-ar and gcc-ranlib
# wrappers. With PGO, the instrumented compiler is not built with LTO: the
# profile is applied before the LTO bytecode is written, so it matches anyway.
ifeq ($(BR2_PACKAGE_HOST_GCC_LTO),y)
HOST_GCC_FINAL_OPT_FLAGS += -flto=auto -ffat-lto-objects
endif

# Languages supported by the cross-compiler
GCC_FINAL_CROSS_LANGUAGES-y = c
GCC_FINAL_CROSS_LANGUAGES-$(BR2_INSTALL_LIBSTDCPP) += c++
GCC_FINAL_CROSS_LANGUAGES-$(BR2_TOOLCHAIN_BUILDROOT_DLANG) += d
GCC_FINAL_CROSS_LANGUAGES-$(BR2_TOOLCHAIN_BUILDROOT_FORTRAN) += fortran
GCC_FINAL_CROSS_LANGUAGES = $(subst $(space),$(comma),$(GCC_FINAL_CROSS_LANGUAGES-y))

HOST_GCC_FINAL_CONF_OPTS = \
	$(HOST_GCC_COMMON_CONF_OPTS) \
	--enable-languages=$(GCC_FINAL_CROSS_LANGUAGES) \
	--with-build-time-tools=$(HOST_DIR)/$(GNU_TARGET_NAME)/bin \
	--with-system-zlib \
	--disable-libstdcxx-pch \
	--disable-libcc1 \
	--disable-libvtv

# The kernel wants to use the -m4-nofpu option to make sure that it
# doesn't use floating point operations.
ifeq ($(BR2_sh4)$(BR2_sh4eb),y)
HOST_GCC_FINAL_CONF_OPTS += "--with-multilib-list=m4,m4-nofpu"
HOST_GCC_FINAL_GCC_LIB_DIR = $(HOST_DIR)/$(GNU_TARGET_NAME)/lib/!m4*
else ifeq ($(BR2_sh4a)$(BR2_sh4aeb),y)
HOST_GCC_FINAL_CONF_OPTS += "--with-multilib-list=m4a,m4a-nofpu"
HOST_GCC_FINAL_GCC_LIB_DIR = $(HOST_DIR)/$(GNU_TARGET_NAME)/lib/!m4*
else
HOST_GCC_FINAL_GCC_LIB_DIR = $(HOST_DIR)/$(GNU_TARGET_NAME)/lib*
endif

# Disable shared libs like libstdc++ if we do static since it confuses linking
ifeq ($(BR2_STATIC_LIBS),y)
HOST_GCC_FINAL_CONF_OPTS += --disable-shared
else
HOST_GCC_FINAL_CONF_OPTS += --enable-shared
endif

ifeq ($(BR2_GCC_ENABLE_OPENMP),y)
HOST_GCC_FINAL_CONF_OPTS += --enable-libgomp
else
HOST_GCC_FINAL_CONF_OPTS += --disable-libgomp
endif

# libbacktrace in GCC 14 does not support FDPIC; fixed upstream in
# GCC 15 by c6803cdaba7 ("libbacktrace: support FDPIC").
ifeq ($(BR2_BINFMT_FDPIC):$(BR2_TOOLCHAIN_GCC_AT_LEAST_15),y:)
HOST_GCC_FINAL_CONF_OPTS += --disable-libstdcxx-backtrace
endif

# End with user-provided options, so that they can override previously
# defined options.
HOST_GCC_FINAL_CONF_OPTS += \
	$(call qstrip,$(BR2_EXTRA_GCC_CONFIG_OPTIONS))

HOST_GCC_FINAL_CONF_ENV = \
	$(HOST_GCC_COMMON_CONF_ENV)

HOST_GCC_FINAL_MAKE_OPTS += $(HOST_GCC_COMMON_MAKE_OPTS)

# Only the compilers proper (cc1, cc1plus, lto1...) are linked with GMPLIBS.
# Don't use LDFLAGS, as jemalloc must not end up in the LTO plugin, which is
# loaded by ld. Don't use --with-stage1-libs either, as gcc then no longer
# links with libstdc++ by itself.
ifeq ($(BR2_HOST_COMPILER_JEMALLOC),y)
HOST_GCC_FINAL_DEPENDENCIES += host-jemalloc
HOST_GCC_FINAL_MAKE_OPTS += \
	HOST_GMPLIBS="-L$(HOST_DIR)/lib -lmpc -lmpfr -lgmp $(HOST_JEMALLOC_COMPILER_LIBS)"
endif

# Make sure we have 'cc'
define HOST_GCC_FINAL_CREATE_CC_SYMLINKS
	if [ ! -e $(HOST_DIR)/bin/$(GNU_TARGET_NAME)-cc ]; then \
		ln -f $(HOST_DIR)/bin/$(GNU_TARGET_NAME)-gcc \
			$(HOST_DIR)/bin/$(GNU_TARGET_NAME)-cc; \
	fi
endef

HOST_GCC_FINAL_POST_INSTALL_HOOKS += HOST_GCC_FINAL_CREATE_CC_SYMLINKS

HOST_GCC_FINAL_TOOLCHAIN_WRAPPER_ARGS += $(HOST_GCC_COMMON_TOOLCHAIN_WRAPPER_ARGS)
HOST_GCC_FINAL_POST_BUILD_HOOKS += TOOLCHAIN_WRAPPER_BUILD
HOST_GCC_FINAL_POST_INSTALL_HOOKS += TOOLCHAIN_WRAPPER_INSTALL
# Note: this must be done after CREATE_CC_SYMLINKS, otherwise the
# -cc symlink to the wrapper is not created.
HOST_GCC_FINAL_POST_INSTALL_HOOKS += HOST_GCC_INSTALL_WRAPPER_AND_SIMPLE_SYMLINKS

GCC_FINAL_LIBS =

ifeq ($(BR2_TOOLCHAIN_HAS_LIBATOMIC),y)
GCC_FINAL_LIBS += libatomic
endif

ifeq ($(BR2_STATIC_LIBS),)
GCC_FINAL_LIBS += libgcc_s
endif

ifeq ($(BR2_INSTALL_LIBSTDCPP),y)
GCC_FINAL_USR_LIBS += libstdc++
endif

ifeq ($(BR2_TOOLCHAIN_BUILDROOT_DLANG),y)
GCC_FINAL_USR_LIBS += libgdruntime libgphobos
endif

ifeq ($(BR2_TOOLCHAIN_BUILDROOT_FORTRAN),y)
GCC_FINAL_USR_LIBS += libgfortran
endif

ifeq ($(BR2_TOOLCHAIN_HAS_LIBQUADMATH),y)
GCC_FINAL_USR_LIBS += libquadmath
endif

ifeq ($(BR2_GCC_ENABLE_OPENMP),y)
GCC_FINAL_USR_LIBS += libgomp
endif

GCC_FINAL_USR_LIBS += $(call qstrip,$(BR2_TOOLCHAIN_EXTRA_LIBS))

define GCC_FINAL_INSTALL_STAGING_CMDS
	$(foreach lib,$(GCC_FINAL_LIBS), \
		cp -dpf $(HOST_GCC_FINAL_GCC_LIB_DIR)/$(lib)* \
			$(STAGING_DIR)/lib/
	)
	$(foreach lib,$(GCC_FINAL_USR_LIBS), \
		cp -dpf $(HOST_GCC_FINAL_GCC_LIB_DIR)/$(lib)* \
			$(STAGING_DIR)/usr/lib/
	)
endef

ifeq ($(BR2_STATIC_LIBS),)
define GCC_FINAL_INSTALL_TARGET_CMDS
	mkdir -p $(TARGET_DIR)/lib $(TARGET_DIR)/usr/lib
	$(foreach lib,$(GCC_FINAL_LIBS), \
		cp -dpf $(HOST_GCC_FINAL_GCC_LIB_DIR)/$(lib).so* \
			$(TARGET_DIR)/lib/
	)
	$(foreach lib,$(GCC_FINAL_USR_LIBS), \
		cp -dpf $(HOST_GCC_FINAL_GCC_LIB_DIR)/$(lib).so* \
			$(TARGET_DIR)/usr/lib/
	)
endef
endif

# coldfire is not working without removing these object files from libgcc.a
ifeq ($(BR2_m68k_cf),y)
define GCC_FINAL_M68K_LIBGCC_FIXUP
	find $(STAGING_DIR) -name libgcc.a -print | \
		while read t; do $(GNU_TARGET_NAME)-ar dv "$t" _ctors.o; done
endef
GCC_FINAL_POST_INSTALL_STAGING_HOOKS += HOST_GCC_FINAL_M68K_LIBGCC_FIXUP
endif

$(eval $(generic-package))
$(eval $(host-autotools-package))
