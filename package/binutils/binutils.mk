################################################################################
#
# binutils
#
################################################################################

# Version is set when using buildroot toolchain.
# If not, we do like other packages
BINUTILS_VERSION = $(call qstrip,$(BR2_BINUTILS_VERSION))
ifeq ($(BINUTILS_VERSION),)
BINUTILS_VERSION = 2.46.1
endif # BINUTILS_VERSION

BINUTILS_SITE ?= $(BR2_GNU_MIRROR)/binutils
BINUTILS_SOURCE ?= binutils-$(BINUTILS_VERSION).tar.xz

ifeq ($(BR2_BINUTILS_VERSION_GIT),y)
    # git describe --abbrev=40 origin/binutils-2_47-branch | cut -d '-' -f 2-
    BINUTILS_VERSION = 2_47-155-gaa16e44147a120784b660b9654c68e990ebd22e5
    BINUTILS_SITE = https://github.com/RTEMS/sourceware-mirror-binutils-gdb.git
    BINUTILS_SITE_METHOD = git
    BINUTILS_SOURCE = binutils-$(BINUTILS_VERSION).tar.gz
    BINUTILS_FROM_GIT = y
    # The generated git tarball is not reproducible, so has no hash entry
    BR_NO_CHECK_HASH_FOR += $(BINUTILS_SOURCE)
endif

BINUTILS_EXTRA_CONFIG_OPTIONS = $(call qstrip,$(BR2_BINUTILS_EXTRA_CONFIG_OPTIONS))
BINUTILS_INSTALL_STAGING = YES
BINUTILS_DEPENDENCIES = zlib $(TARGET_NLS_DEPENDENCIES)
HOST_BINUTILS_DEPENDENCIES = host-zlib
BINUTILS_MAKE_OPTS = LIBS=$(TARGET_NLS_LIBS)
BINUTILS_LICENSE = GPL-3.0+, GPL-2.0+, LGPL-2.1+
BINUTILS_LICENSE_FILES = COPYING COPYING3 COPYING.LIB
BINUTILS_CPE_ID_VENDOR = gnu

ifeq ($(BINUTILS_FROM_GIT),y)
BINUTILS_DEPENDENCIES += host-flex host-bison
HOST_BINUTILS_DEPENDENCIES += host-flex host-bison

# There is no patch directory matching the git version, so apply the
# patches of the release the git snapshot is based on.
BINUTILS_GIT_PATCH_DIR = $(BINUTILS_PKGDIR)/2.47
define BINUTILS_APPLY_GIT_PATCHES
	$(APPLY_PATCHES) $(@D) $(BINUTILS_GIT_PATCH_DIR) \*.patch
endef
BINUTILS_POST_PATCH_HOOKS += BINUTILS_APPLY_GIT_PATCHES
HOST_BINUTILS_POST_PATCH_HOOKS += BINUTILS_APPLY_GIT_PATCHES
endif

# When binutils sources are fetched from the binutils-gdb repository,
# they also contain the gdb sources, but gdb shouldn't be built, so we
# disable it.
BINUTILS_DISABLE_GDB_CONF_OPTS = \
	--disable-sim \
	--disable-gdb \
	--disable-gdbserver

# We need to specify host & target to avoid breaking ARM EABI
#
# --with-system-readline to never build readline, as binutils doesn't
# need it (only gdb does). For binutils release tarballs, readline
# is not shipped, but when we get it from git, it is present and
# gets built which can cause build issues, so force skipping
# it. Note: the configure script will not check for readline as it
# doesn't need it.
BINUTILS_CONF_OPTS = \
	--disable-multilib \
	--disable-werror \
	--host=$(GNU_TARGET_NAME) \
	--target=$(GNU_TARGET_NAME) \
	--enable-install-libiberty \
	--enable-build-warnings=no \
	--with-system-zlib \
	--without-debuginfod \
	--disable-gprofng \
	--enable-deterministic-archives \
	$(BINUTILS_DISABLE_GDB_CONF_OPTS) \
	$(BINUTILS_EXTRA_CONFIG_OPTIONS) \
	--without-zstd \
	--with-system-readline \
	--enable-default-hash-style=gnu

ifeq ($(BR2_STATIC_LIBS),y)
BINUTILS_CONF_OPTS += --disable-plugins
endif

# Don't build documentation. It takes up extra space / build time,
# and sometimes needs specific makeinfo versions to work
BINUTILS_CONF_ENV += MAKEINFO=true
BINUTILS_MAKE_OPTS += MAKEINFO=true
BINUTILS_INSTALL_TARGET_OPTS = DESTDIR=$(TARGET_DIR) MAKEINFO=true install
HOST_BINUTILS_CONF_ENV += MAKEINFO=true
HOST_BINUTILS_MAKE_OPTS += MAKEINFO=true
HOST_BINUTILS_INSTALL_OPTS += MAKEINFO=true install

# Workaround a build issue with -Os for ARM Cortex-M cpus.
# (Binutils 2.25.1 and 2.26.1)
# https://sourceware.org/bugzilla/show_bug.cgi?id=20552
ifeq ($(BR2_ARM_CPU_ARMV7M)$(BR2_OPTIMIZE_S),yy)
BINUTILS_CONF_ENV += CFLAGS="$(TARGET_CFLAGS) -O2"
endif

# "host" binutils should actually be "cross"
# We just keep the convention of "host utility" for now
#
# --with-system-readline to never build readline, as binutils doesn't
# need it (only gdb does). For binutils release tarballs, readline
# is not shipped, but when we get it from git, it is present and
# gets built which can cause build issues, so force skipping
# it. Note: the configure script will not check for readline as it
# doesn't need it.
HOST_BINUTILS_CONF_OPTS = \
	--disable-multilib \
	--disable-werror \
	--target=$(GNU_TARGET_NAME) \
	--disable-shared \
	--enable-static \
	--with-system-zlib \
	--with-sysroot=$(STAGING_DIR) \
	--enable-poison-system-directories \
	--without-debuginfod \
	--enable-plugins \
	--enable-lto \
	--enable-deterministic-archives \
	$(BINUTILS_DISABLE_GDB_CONF_OPTS) \
	$(BINUTILS_EXTRA_CONFIG_OPTIONS) \
	--without-zstd \
	--with-system-readline \
	--enable-default-hash-style=gnu

# batocera: the arm backend treats a missing .note.GNU-stack as an executable
# stack (aarch64 does not) and glibc >= 2.41 refuses to dlopen such objects
ifeq ($(BR2_arm),y)
HOST_BINUTILS_CONF_OPTS += --enable-default-execstack=no
endif

ifeq ($(BR2_BINUTILS_GPROFNG),y)
HOST_BINUTILS_DEPENDENCIES += host-bison
HOST_BINUTILS_CONF_OPTS += --enable-gprofng
else
HOST_BINUTILS_CONF_OPTS += --disable-gprofng
endif

# Build the tools themselves with LTO. This is unrelated to --enable-lto
# above, which is about handling LTO objects. Use fat objects, as libbfd and
# libiberty are static libraries, also used by host-elf2flt.
ifeq ($(BR2_PACKAGE_HOST_BINUTILS_LTO),y)
HOST_BINUTILS_LTO_FLAGS = -flto=auto -ffat-lto-objects
HOST_BINUTILS_CONF_ENV += \
	CFLAGS="$(HOST_CFLAGS) $(HOST_BINUTILS_LTO_FLAGS)" \
	CXXFLAGS="$(HOST_CXXFLAGS) $(HOST_BINUTILS_LTO_FLAGS)"
endif

# binutils run configure script of subdirs at make time, so ensure
# our TARGET_CONFIGURE_ARGS are taken into consideration for those
BINUTILS_MAKE_ENV = $(TARGET_CONFIGURE_ARGS)

# We just want libbfd, libiberty and libopcodes,
# not the full-blown binutils in staging
define BINUTILS_INSTALL_STAGING_CMDS
	$(TARGET_MAKE_ENV) $(MAKE) -C $(@D)/bfd DESTDIR=$(STAGING_DIR) install
	$(TARGET_MAKE_ENV) $(MAKE) -C $(@D)/opcodes DESTDIR=$(STAGING_DIR) install
	$(TARGET_MAKE_ENV) $(MAKE) -C $(@D)/libiberty DESTDIR=$(STAGING_DIR) install
	$(TARGET_MAKE_ENV) $(MAKE) -C $(@D)/libsframe DESTDIR=$(STAGING_DIR) install
endef

# If we don't want full binutils on target
ifneq ($(BR2_PACKAGE_BINUTILS_TARGET),y)
# libiberty is static-only, so it is only installed to staging, above.
define BINUTILS_INSTALL_TARGET_CMDS
	$(TARGET_MAKE_ENV) $(MAKE) -C $(@D)/bfd DESTDIR=$(TARGET_DIR) install
	$(TARGET_MAKE_ENV) $(MAKE) -C $(@D)/opcodes DESTDIR=$(TARGET_DIR) install
	$(TARGET_MAKE_ENV) $(MAKE) -C $(@D)/libsframe DESTDIR=$(TARGET_DIR) install
endef
endif

ifneq ($(ARCH_XTENSA_OVERLAY_FILE),)
define BINUTILS_XTENSA_OVERLAY_EXTRACT
	$(call arch-xtensa-overlay-extract,$(@D),binutils)
endef
BINUTILS_POST_EXTRACT_HOOKS += BINUTILS_XTENSA_OVERLAY_EXTRACT
BINUTILS_EXTRA_DOWNLOADS += $(ARCH_XTENSA_OVERLAY_URL)
HOST_BINUTILS_POST_EXTRACT_HOOKS += BINUTILS_XTENSA_OVERLAY_EXTRACT
HOST_BINUTILS_EXTRA_DOWNLOADS += $(ARCH_XTENSA_OVERLAY_URL)
endif

# Hardlinks between binaries in different directories cause a problem
# with rpath fixup, so we de-hardlink those binaries, and replace them
# with copies instead.
BINUTILS_TOOLS = ar as ld ld.bfd nm objcopy objdump ranlib readelf strip
define HOST_BINUTILS_FIXUP_HARDLINKS
	$(foreach tool,$(BINUTILS_TOOLS),\
		rm -f $(HOST_DIR)/$(GNU_TARGET_NAME)/bin/$(tool) && \
		cp -a $(HOST_DIR)/bin/$(GNU_TARGET_NAME)-$(tool) \
			$(HOST_DIR)/$(GNU_TARGET_NAME)/bin/$(tool)
	)
endef
HOST_BINUTILS_POST_INSTALL_HOOKS += HOST_BINUTILS_FIXUP_HARDLINKS

# batocera: also provide cross tools (e.g. strings) in the sysroot's /usr/bin
BINUTILS_SYSROOT_TOOLS = strings
define HOST_BINUTILS_INSTALL_SYSROOT_TOOLS
	mkdir -p $(HOST_DIR)/$(GNU_TARGET_NAME)/sysroot/usr/bin
	$(foreach tool,$(BINUTILS_SYSROOT_TOOLS),\
		rm -f $(HOST_DIR)/$(GNU_TARGET_NAME)/sysroot/usr/bin/$(tool) && \
		cp -a $(HOST_DIR)/bin/$(GNU_TARGET_NAME)-$(tool) \
			$(HOST_DIR)/$(GNU_TARGET_NAME)/sysroot/usr/bin/$(tool)
	)
endef
HOST_BINUTILS_POST_INSTALL_HOOKS += HOST_BINUTILS_INSTALL_SYSROOT_TOOLS

# llvm uses headers from the build directory of host-binutils
ifeq ($(BR2_PACKAGE_LLVM),y)
HOST_BINUTILS_SDK_STAMPS = NO
endif

$(eval $(autotools-package))
$(eval $(host-autotools-package))
