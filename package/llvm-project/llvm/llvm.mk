################################################################################
#
# llvm
#
################################################################################

LLVM_VERSION = $(LLVM_PROJECT_VERSION)
LLVM_SITE = $(LLVM_PROJECT_SITE)
LLVM_SOURCE = $(LLVM_PROJECT_SOURCE)
LLVM_DL_SUBDIR = llvm-project
LLVM_LICENSE = Apache-2.0 with exceptions
LLVM_LICENSE_FILES = LICENSE.TXT
LLVM_CPE_ID_VENDOR = llvm
LLVM_SUPPORTS_IN_SOURCE_BUILD = NO
LLVM_SUBDIR = llvm
LLVM_INSTALL_STAGING = YES

HOST_LLVM_DEPENDENCIES = host-binutils host-llvm-cmake host-python3
LLVM_DEPENDENCIES = host-binutils host-llvm host-lld

# Path to cmake modules from host-llvm-cmake
HOST_LLVM_CONF_OPTS += -DCMAKE_MODULE_PATH=$(HOST_DIR)/lib/cmake/llvm -DLLVM_BINUTILS_INCDIR=$(BUILD_DIR)/host-binutils-$(BINUTILS_VERSION)/include
LLVM_CONF_OPTS += -DCMAKE_MODULE_PATH=$(HOST_DIR)/lib/cmake/llvm -DLLVM_BINUTILS_INCDIR=$(BUILD_DIR)/host-binutils-$(BINUTILS_VERSION)/include

# Build with Os
LLVM_CONF_OPTS += -DCMAKE_C_FLAGS="-Os $(subst ",,$(BR2_TARGET_OPTIMIZATION))"
LLVM_CONF_OPTS += -DCMAKE_CXX_FLAGS="-Os $(subst ",,$(BR2_TARGET_OPTIMIZATION))"

# Don't build clang libcxx libcxxabi lldb compiler-rt lld polly as llvm subprojects
# This flag assumes that projects are checked out side-by-side and not nested
HOST_LLVM_CONF_OPTS += -DLLVM_ENABLE_PROJECTS=""
LLVM_CONF_OPTS += -DLLVM_ENABLE_PROJECTS=""

# LLVM_ENABLE_RUNTIMES for runtime components libcxx etc

HOST_LLVM_CONF_OPTS += -DLLVM_ENABLE_RUNTIMES=""
LLVM_CONF_OPTS += -DLLVM_ENABLE_RUNTIMES=""

HOST_LLVM_CONF_OPTS += -DLLVM_CCACHE_BUILD=$(if $(BR2_CCACHE),ON,OFF)
LLVM_CONF_OPTS += -DLLVM_CCACHE_BUILD=$(if $(BR2_CCACHE),ON,OFF)

# This option prevents AddLLVM.cmake from adding $ORIGIN/../lib to
# binaries. Otherwise, llvm-config (host variant installed in STAGING)
# will try to use target's libc.
HOST_LLVM_CONF_OPTS += -DCMAKE_INSTALL_RPATH="$(HOST_DIR)/lib"

# Get target architecture
LLVM_TARGET_ARCH = $(call qstrip,$(BR2_PACKAGE_LLVM_TARGET_ARCH))

# Build backend for target architecture. This include backends like
# AMDGPU. We need to special case RISCV.
ifneq ($(filter riscv%,$(LLVM_TARGET_ARCH)),)
LLVM_TARGETS_TO_BUILD = RISCV
else
LLVM_TARGETS_TO_BUILD = $(LLVM_TARGET_ARCH)
endif
HOST_LLVM_CONF_OPTS += -DLLVM_TARGETS_TO_BUILD="$(subst $(space),;,$(strip $(LLVM_TARGETS_TO_BUILD) $(HOST_LLVM_EXTRA_TARGETS)))"
LLVM_CONF_OPTS += -DLLVM_TARGETS_TO_BUILD="$(subst $(space),;,$(LLVM_TARGETS_TO_BUILD))"

# An AArch64 kernel built with clang includes a 32-bit vDSO
ifeq ($(BR2_aarch64)$(BR2_LINUX_KERNEL_LLVM),yy)
HOST_LLVM_EXTRA_TARGETS = ARM
endif

# LLVM target to use for native code generation. This is required for JIT generation.
# It must be set to LLVM_TARGET_ARCH for host and target, otherwise we get
# "No available targets are compatible for this triple" with llvmpipe when host
# and target architectures are different.
HOST_LLVM_CONF_OPTS += -DLLVM_TARGET_ARCH=$(LLVM_TARGET_ARCH)
LLVM_CONF_OPTS += -DLLVM_TARGET_ARCH=$(LLVM_TARGET_ARCH)

# Build AMDGPU backend
# We need to build AMDGPU backend for both host and target because
# llvm-config --targets built (host variant installed in STAGING) will
# output only $(LLVM_TARGET_ARCH) if not, and mesa3d won't build as
# it thinks AMDGPU backend is not installed on the target.
ifeq ($(BR2_PACKAGE_LLVM_AMDGPU),y)
LLVM_TARGETS_TO_BUILD += AMDGPU
endif

# Build BPF backend
ifeq ($(BR2_PACKAGE_LLVM_BPF),y)
LLVM_TARGETS_TO_BUILD += BPF
endif

# Use native llvm-tblgen from host-llvm (needed for cross-compilation)
LLVM_CONF_OPTS += -DLLVM_TABLEGEN=$(HOST_DIR)/bin/llvm-tblgen

# Reuse the host-llvm tools instead of building a nested native tree
LLVM_CONF_OPTS += -DLLVM_NATIVE_TOOL_DIR=$(HOST_DIR)/bin

# Use native llvm-config from host-llvm (needed for cross-compilation)
LLVM_CONF_OPTS += -DLLVM_CONFIG_PATH=$(HOST_DIR)/bin/llvm-config

# BUILD_SHARED_LIBS has a misleading name. It is in fact an option for
# LLVM developers to build all LLVM libraries as separate shared libraries.
# For normal use of LLVM, it is recommended to build a single
# shared library, which is achieved by BUILD_SHARED_LIBS=OFF and
# LLVM_BUILD_LLVM_DYLIB=ON.
HOST_LLVM_CONF_OPTS += -DBUILD_SHARED_LIBS=OFF
LLVM_CONF_OPTS += -DBUILD_SHARED_LIBS=OFF

# Generate libLLVM.so. This library contains a default set of LLVM components
# that can be overwritten with "LLVM_DYLIB_COMPONENTS". The default contains
# most of LLVM and is defined in "tools/llvm-shlib/CMakelists.txt".
HOST_LLVM_CONF_OPTS += -DLLVM_BUILD_LLVM_DYLIB=ON
LLVM_CONF_OPTS += -DLLVM_BUILD_LLVM_DYLIB=ON

# LLVM_BUILD_LLVM_DYLIB to ON. We need to enable this option for the
# host as llvm-config for the host will be used in STAGING_DIR by packages
# linking against libLLVM and if this option is not selected, then llvm-config
# does not work properly. For example, it assumes that LLVM is built statically
# and cannot find libLLVM.so.
HOST_LLVM_CONF_OPTS += -DLLVM_LINK_LLVM_DYLIB=ON
LLVM_CONF_OPTS += -DLLVM_LINK_LLVM_DYLIB=ON

LLVM_CONF_OPTS += -DCMAKE_CROSSCOMPILING=1

# Disabled for the host since no host-libedit.
# Fall back to "Simple fgets-based implementation" of llvm line editor.
HOST_LLVM_CONF_OPTS += -DLLVM_ENABLE_LIBEDIT=OFF
LLVM_CONF_OPTS += -DLLVM_ENABLE_LIBEDIT=OFF

# We want to install llvm libraries and modules.
HOST_LLVM_CONF_OPTS += -DLLVM_INSTALL_TOOLCHAIN_ONLY=OFF
LLVM_CONF_OPTS += -DLLVM_INSTALL_TOOLCHAIN_ONLY=OFF

# We build from a release archive without vcs files.
HOST_LLVM_CONF_OPTS += -DLLVM_APPEND_VC_REV=OFF
LLVM_CONF_OPTS += -DLLVM_APPEND_VC_REV=OFF

# No backtrace package in Buildroot.
# https://documentation.backtrace.io
HOST_LLVM_CONF_OPTS += -DLLVM_ENABLE_BACKTRACES=OFF
LLVM_CONF_OPTS += -DLLVM_ENABLE_BACKTRACES=OFF

# Enable signal handlers overrides support.
HOST_LLVM_CONF_OPTS += -DENABLE_CRASH_OVERRIDES=ON
LLVM_CONF_OPTS += -DENABLE_CRASH_OVERRIDES=ON

# Disable ffi for now.
HOST_LLVM_CONF_OPTS += -DLLVM_ENABLE_FFI=OFF
LLVM_CONF_OPTS += -DLLVM_ENABLE_FFI=OFF

# Enable thread support
HOST_LLVM_CONF_OPTS += -DLLVM_ENABLE_THREADS=ON
LLVM_CONF_OPTS += -DLLVM_ENABLE_THREADS=ON

# Enable optional host-zlib support for LLVM Machine Code (llvm-mc) to add
# compression/uncompression capabilities.
# Not needed on the target.
HOST_LLVM_CONF_OPTS += -DLLVM_ENABLE_ZLIB=ON
HOST_LLVM_DEPENDENCIES += host-zlib
LLVM_CONF_OPTS += -DLLVM_ENABLE_ZLIB=OFF

# libxml2 can be disabled as it is used for LLVM Windows builds where COFF
# files include manifest info
HOST_LLVM_CONF_OPTS += -DLLVM_ENABLE_LIBXML2=OFF
LLVM_CONF_OPTS += -DLLVM_ENABLE_LIBXML2=OFF

# Disable optional Z3Prover since there is no such package in Buildroot.
HOST_LLVM_CONF_OPTS += -DLLVM_ENABLE_Z3_SOLVER=OFF
LLVM_CONF_OPTS += -DLLVM_ENABLE_Z3_SOLVER=OFF

# We don't use llvm for static only build, so enable PIC
HOST_LLVM_CONF_OPTS += -DLLVM_ENABLE_PIC=ON
LLVM_CONF_OPTS += -DLLVM_ENABLE_PIC=ON

# Default is Debug build, which requires considerably more disk space and
# build time. Release build is selected for host and target because the linker
# can run out of memory in Debug mode.
HOST_LLVM_CONF_OPTS += -DCMAKE_BUILD_TYPE=Release
LLVM_CONF_OPTS += -DCMAKE_BUILD_TYPE=Release

# Disabled, requires sys/ndir.h header
# Disable debug in module
HOST_LLVM_CONF_OPTS += \
	-DLLVM_ENABLE_MODULES=OFF \
	-DLLVM_ENABLE_MODULE_DEBUGGING=OFF
LLVM_CONF_OPTS += \
	-DLLVM_ENABLE_MODULES=OFF \
	-DLLVM_ENABLE_MODULE_DEBUGGING=OFF

# Don't change the standard library to libc++.
HOST_LLVM_CONF_OPTS += -DLLVM_ENABLE_LIBCXX=OFF
LLVM_CONF_OPTS += -DLLVM_ENABLE_LIBCXX=OFF

# Don't use lld as a linker.
HOST_LLVM_CONF_OPTS += -DLLVM_ENABLE_LLD=OFF
LLVM_CONF_OPTS += -DLLVM_ENABLE_LLD=OFF

# Generate code for the target. LLVM selects a target by looking at the
# toolchain tuple
HOST_LLVM_CONF_OPTS += -DLLVM_DEFAULT_TARGET_TRIPLE=$(GNU_TARGET_NAME)
LLVM_CONF_OPTS += -DLLVM_DEFAULT_TARGET_TRIPLE=$(GNU_TARGET_NAME)

# LLVM_HOST_TRIPLE has a misleading name, it is in fact the triple of the
# system where llvm is going to run on. We need to specify triple for native
# code generation on the target.
# This solves "No available targets are compatible for this triple" with llvmpipe
LLVM_CONF_OPTS += -DLLVM_HOST_TRIPLE=$(GNU_TARGET_NAME)

# Building the Go and OCaml bindings is yet unsupported.
HOST_LLVM_CONF_OPTS += \
	-DLLVM_ENABLE_BINDINGS=OFF

# The host build is already Release, so a separate optimized tablegen
# build would only duplicate work.
HOST_LLVM_CONF_OPTS += -DLLVM_OPTIMIZED_TABLEGEN=OFF

# Keep llvm utility binaries for the host. llvm-tblgen is built anyway as
# CMakeLists.txt has add_subdirectory(utils/TableGen) unconditionally.
HOST_LLVM_CONF_OPTS += \
	-DLLVM_BUILD_UTILS=ON \
	-DLLVM_INCLUDE_UTILS=ON \
	-DLLVM_INSTALL_UTILS=ON
LLVM_CONF_OPTS += \
	-DLLVM_BUILD_UTILS=OFF \
	-DLLVM_INCLUDE_UTILS=OFF \
	-DLLVM_INSTALL_UTILS=OFF

HOST_LLVM_CONF_OPTS += \
	-DLLVM_INCLUDE_TOOLS=ON \
	-DLLVM_BUILD_TOOLS=ON

# We need to activate LLVM_INCLUDE_TOOLS, otherwise it does not generate
# libLLVM.so
LLVM_CONF_OPTS += \
	-DLLVM_INCLUDE_TOOLS=ON \
	-DLLVM_BUILD_TOOLS=OFF

ifeq ($(BR2_PACKAGE_LLVM_RTTI),y)
HOST_LLVM_CONF_OPTS += -DLLVM_ENABLE_RTTI=ON
LLVM_CONF_OPTS += -DLLVM_ENABLE_RTTI=ON
else
HOST_LLVM_CONF_OPTS += -DLLVM_ENABLE_RTTI=OFF
LLVM_CONF_OPTS += -DLLVM_ENABLE_RTTI=OFF
endif

HOST_LLVM_CONF_OPTS += -DLLVM_ENABLE_DUMP=OFF
ifeq ($(BR2_PACKAGE_LLVM_DUMP),y)
LLVM_CONF_OPTS += -DLLVM_ENABLE_DUMP=ON
else
LLVM_CONF_OPTS += -DLLVM_ENABLE_DUMP=OFF
endif

# Compiler-rt not in the source tree.
# llvm runtime libraries are not in the source tree.
# Polly is not in the source tree.
HOST_LLVM_CONF_OPTS += \
	-DLLVM_BUILD_EXTERNAL_COMPILER_RT=OFF \
	-DLLVM_BUILD_RUNTIME=OFF \
	-DLLVM_INCLUDE_RUNTIMES=OFF
LLVM_CONF_OPTS += \
	-DLLVM_BUILD_EXTERNAL_COMPILER_RT=OFF \
	-DLLVM_BUILD_RUNTIME=OFF \
	-DLLVM_INCLUDE_RUNTIMES=OFF

HOST_LLVM_CONF_OPTS += \
	-DLLVM_ENABLE_WARNINGS=ON \
	-DLLVM_ENABLE_PEDANTIC=OFF \
	-DLLVM_ENABLE_WERROR=OFF
LLVM_CONF_OPTS += \
	-DLLVM_ENABLE_WARNINGS=ON \
	-DLLVM_ENABLE_PEDANTIC=OFF \
	-DLLVM_ENABLE_WERROR=OFF

HOST_LLVM_CONF_OPTS += \
	-DLLVM_BUILD_EXAMPLES=OFF \
	-DLLVM_BUILD_DOCS=OFF \
	-DLLVM_BUILD_TESTS=OFF \
	-DLLVM_ENABLE_DOXYGEN=OFF \
	-DLLVM_ENABLE_OCAMLDOC=OFF \
	-DLLVM_ENABLE_SPHINX=OFF \
	-DLLVM_INCLUDE_EXAMPLES=OFF \
	-DLLVM_INCLUDE_DOCS=OFF \
	-DLLVM_INCLUDE_TESTS=OFF \
	-DLLVM_INCLUDE_BENCHMARKS=OFF
LLVM_CONF_OPTS += \
	-DLLVM_BUILD_EXAMPLES=OFF \
	-DLLVM_BUILD_DOCS=OFF \
	-DLLVM_BUILD_TESTS=OFF \
	-DLLVM_ENABLE_DOXYGEN=OFF \
	-DLLVM_ENABLE_OCAMLDOC=OFF \
	-DLLVM_ENABLE_SPHINX=OFF \
	-DLLVM_INCLUDE_EXAMPLES=OFF \
	-DLLVM_INCLUDE_DOCS=OFF \
	-DLLVM_INCLUDE_TESTS=OFF \
	-DLLVM_INCLUDE_BENCHMARKS=OFF

# Copy llvm-config (host variant) to STAGING_DIR
# llvm-config (host variant) returns include and lib directories
# for the host if it's installed in host/bin:
# output/host/bin/llvm-config --includedir
# output/host/include
# When installed in STAGING_DIR, llvm-config returns include and lib
# directories from STAGING_DIR.
# output/staging/usr/bin/llvm-config --includedir
# output/staging/usr/include
define HOST_LLVM_COPY_LLVM_CONFIG_TO_STAGING_DIR
	$(INSTALL) -D -m 0755 $(HOST_DIR)/bin/llvm-config \
		$(STAGING_DIR)/usr/bin/llvm-config
endef
HOST_LLVM_POST_INSTALL_HOOKS = HOST_LLVM_COPY_LLVM_CONFIG_TO_STAGING_DIR

# By default llvm-tblgen is built and installed on the target but it is
# not necessary. Also erase LLVMHello.so from /usr/lib
# opt-viewer is not necessary either, remove that too
define LLVM_DELETE_LLVM_TBLGEN_TARGET
	rm -rf $(TARGET_DIR)/usr/share/opt-viewer
	rm -f $(TARGET_DIR)/usr/bin/llvm-tblgen $(TARGET_DIR)/usr/lib/LLVMHello.so
endef
LLVM_POST_INSTALL_TARGET_HOOKS = LLVM_DELETE_LLVM_TBLGEN_TARGET

ifeq ($(BR2_PACKAGE_HOST_CLANG_PGO),y)
# The training workload is built for the build machine, using its own
# headers. Don't use the target toolchain: host-llvm doesn't depend on it, so
# it may not be built yet.
HOST_LLVM_PGO_BACKEND = $(if $(filter aarch64,$(HOSTARCH)),AArch64,X86)

HOST_LLVM_CONF_OPTS += \
	-DCMAKE_C_FLAGS="$(HOST_CFLAGS) $(LLVM_PROJECT_PGO_USE_FLAGS)" \
	-DCMAKE_CXX_FLAGS="$(HOST_CXXFLAGS) $(LLVM_PROJECT_PGO_USE_FLAGS)"

# The profile data is not reliably part of the ccache hash.
HOST_LLVM_BUILD_ENV += CCACHE_DISABLE=1

# HOST_LDFLAGS adds $(HOST_DIR)/lib to the rpath, where a previous build may
# have installed the same libraries: look for the instrumented ones first.
HOST_LLVM_PGO_LDFLAGS = -Wl,-rpath,$(@D)/build-pgo/lib $(HOST_LDFLAGS)

# Clang spends most of its time in libLLVM, so llvm and clang have to be
# trained together: build both, instrumented, from the llvm-project tree.
define HOST_LLVM_PGO_BUILD_INSTRUMENTED
	@$(call MESSAGE,"Building instrumented llvm and clang")
	rm -rf $(@D)/build-pgo
	mkdir -p $(@D)/build-pgo
	cd $(@D)/build-pgo && \
	PATH=$(BR_PATH) \
	$(BR2_CMAKE) $(HOST_LLVM_SRCDIR) \
		-G$(HOST_LLVM_GENERATOR) \
		-DCMAKE_MAKE_PROGRAM="$(HOST_LLVM_GENERATOR_PROGRAM)" \
		-DCMAKE_FIND_ROOT_PATH="$(HOST_DIR)" \
		-DCMAKE_INSTALL_PREFIX="$(HOST_DIR)" \
		-DCMAKE_EXE_LINKER_FLAGS="$(HOST_LLVM_PGO_LDFLAGS)" \
		-DCMAKE_SHARED_LINKER_FLAGS="$(HOST_LLVM_PGO_LDFLAGS)" \
		-DCMAKE_C_COMPILER="$(CMAKE_HOST_C_COMPILER)" \
		-DCMAKE_CXX_COMPILER="$(CMAKE_HOST_CXX_COMPILER)" \
		$(CMAKE_COMMON_OPTS) \
		$(HOST_LLVM_CONF_OPTS) \
		-DCMAKE_C_FLAGS="$(HOST_CFLAGS) -fprofile-generate" \
		-DCMAKE_CXX_FLAGS="$(HOST_CXXFLAGS) -fprofile-generate" \
		-DLLVM_CCACHE_BUILD=OFF \
		-DLLVM_ENABLE_PROJECTS=clang \
		-DLLVM_TARGETS_TO_BUILD="$(subst $(space),;,$(sort $(LLVM_TARGETS_TO_BUILD) $(HOST_LLVM_EXTRA_TARGETS) $(HOST_LLVM_PGO_BACKEND)))" \
		-DCLANG_BUILD_EXAMPLES=OFF \
		-DCLANG_INCLUDE_DOCS=OFF \
		-DCLANG_INCLUDE_TESTS=OFF
	$(HOST_MAKE_ENV) $(HOST_LLVM_BUILD_ENV) $(BR2_CMAKE) \
		--build $(@D)/build-pgo -j$(PARALLEL_JOBS) \
		--target clang clang-resource-headers
endef

# Forget what was recorded when running tablegen during the build, then
# build some of the llvm sources. A few files need additional include paths
# and don't build: that is fine as long as most of them do.
define HOST_LLVM_PGO_RUN_TRAINING
	@$(call MESSAGE,"Training instrumented clang")
	find $(@D)/build-pgo -name '*.gcda' -delete
	mkdir -p $(@D)/build-pgo/train
	$(Q)cd $(@D)/llvm/lib && \
	gccdir=$$($(HOSTCC_NOCCACHE) -print-search-dirs | sed -n 's/^install: //p') && \
	flags="--target=$$($(HOSTCC_NOCCACHE) -dumpmachine)" && \
	flags="$$flags --gcc-install-dir=$$(realpath $$gccdir)" && \
	flags="$$flags -w -fPIC -D_GNU_SOURCE -I$(@D)/llvm/include" && \
	flags="$$flags -I$(@D)/build-pgo/include" && \
	export flags && \
	ls Support/*.cpp IR/*.cpp Support/reg*.c Support/BLAKE3/blake3*.c \
		> $(@D)/build-pgo/train/files.list && \
	xargs -P $(PARALLEL_JOBS) -n 1 sh -c ' \
		out=$(@D)/build-pgo/train/$$(echo $$1 | tr / _); \
		case $$1 in \
		*.c) opts="-Os -O2 -O3"; std= ;; \
		*) opts=-O2; std="-std=c++17 -fno-exceptions -fno-rtti" ;; \
		esac; \
		for opt in $$opts; do \
			$(@D)/build-pgo/bin/clang $$flags $$std $$opt \
				-c $$1 -o $$out.o 2>$$out.log || :; \
		done' sh < $(@D)/build-pgo/train/files.list && \
	total=$$(wc -l < $(@D)/build-pgo/train/files.list) && \
	built=$$(find $(@D)/build-pgo/train -name '*.o' | wc -l) && \
	echo "clang training: $$built of $$total files built" && \
	if [ $$((built * 2)) -lt $$total ]; then \
		echo "ERROR: clang training failed, see $(@D)/build-pgo/train/*.log" >&2; \
		exit 1; \
	fi
endef

# gcc looks for the .gcda files next to the object files, so copy them to
# the same relative location in the real build directory. The ones of clang
# are kept for host-clang, which is built standalone and thus does not have
# the tools/clang/ prefix.
#
# Only the backend of the build machine was trained. Leave out the profile of
# the other ones, or gcc would consider them as never executed and optimize
# them for size.
define HOST_LLVM_PGO_SAVE_PROFILE
	$(Q)cd $(@D)/build-pgo && \
	find . -name '*.gcda' ! -path './tools/clang/*' \
		\( ! -path './lib/Target/*' \
		-o -path './lib/Target/$(HOST_LLVM_PGO_BACKEND)/*' \) > llvm.list && \
	(cd tools/clang && find . -name '*.gcda') > clang.list && \
	if [ ! -s llvm.list ] || [ ! -s clang.list ]; then \
		echo "ERROR: no clang profile collected, is HOSTCC really gcc?" >&2; \
		exit 1; \
	fi && \
	tar cf llvm.tar -T llvm.list && \
	tar xf llvm.tar -C $(HOST_LLVM_BUILDDIR) && \
	tar cf $(@D)/pgo-clang.tar -C tools/clang -T $(@D)/build-pgo/clang.list
	rm -rf $(@D)/build-pgo
endef

# Done at the configure step so that restarting a failed build does not
# repeat the training.
HOST_LLVM_POST_CONFIGURE_HOOKS += \
	HOST_LLVM_PGO_BUILD_INSTRUMENTED \
	HOST_LLVM_PGO_RUN_TRAINING \
	HOST_LLVM_PGO_SAVE_PROFILE
endif # BR2_PACKAGE_HOST_CLANG_PGO

$(eval $(cmake-package))
$(eval $(host-cmake-package))
