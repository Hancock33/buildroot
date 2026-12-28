################################################################################
#
# harfbuzz
#
################################################################################

HARFBUZZ_VERSION = 15.2.0
HARFBUZZ_SITE = https://github.com/harfbuzz/harfbuzz/releases/download/$(HARFBUZZ_VERSION)
HARFBUZZ_SOURCE = harfbuzz-$(HARFBUZZ_VERSION).tar.xz
HARFBUZZ_LICENSE = MIT, ISC (ucdn library)
HARFBUZZ_LICENSE_FILES = COPYING
HARFBUZZ_CPE_ID_VALID = YES
HARFBUZZ_INSTALL_STAGING = YES
HARFBUZZ_CONF_OPTS = \
	-Dchafa=disabled \
	-Dgpu_demo=disabled \
	-Dgdi=disabled \
	-Ddirectwrite=disabled \
	-Dcoretext=disabled \
	-Dtests=disabled \
	-Ddocs=disabled \
	-Dbenchmark=disabled \
	-Dicu_builtin=false \
	-Dexperimental_api=false \
	-Dfuzzer_ldflags=""

# freetype & glib2 support required by host-pango
HOST_HARFBUZZ_DEPENDENCIES = \
	host-cairo \
	host-freetype \
	host-libglib2 \
	host-libpng \
	host-zlib
HOST_HARFBUZZ_CONF_OPTS = \
	-Dchafa=disabled \
	-Dgpu_demo=disabled \
	-Dpng=enabled \
	-Dzlib=enabled \
	-Dglib=enabled \
	-Dgobject=disabled \
	-Dcairo=enabled \
	-Dicu=disabled \
	-Dgraphite=disabled \
	-Dfreetype=enabled \
	-Dgdi=disabled \
	-Ddirectwrite=disabled \
	-Dcoretext=disabled \
	-Dtests=disabled \
	-Dintrospection=disabled \
	-Ddocs=disabled \
	-Dbenchmark=disabled \
	-Dicu_builtin=false \
	-Dexperimental_api=false \
	-Dfuzzer_ldflags=""

ifeq ($(BR2_PACKAGE_CAIRO),y)
HARFBUZZ_DEPENDENCIES += cairo
HARFBUZZ_CONF_OPTS += -Dcairo=enabled
else
HARFBUZZ_CONF_OPTS += -Dcairo=disabled
endif

ifeq ($(BR2_PACKAGE_FREETYPE),y)
HARFBUZZ_DEPENDENCIES += freetype
HARFBUZZ_CONF_OPTS += -Dfreetype=enabled
else
HARFBUZZ_CONF_OPTS += -Dfreetype=disabled
endif

ifeq ($(BR2_PACKAGE_GOBJECT_INTROSPECTION),y)
HARFBUZZ_DEPENDENCIES += gobject-introspection
HARFBUZZ_CONF_OPTS += \
	-Dgobject=enabled \
	-Dintrospection=enabled
else
HARFBUZZ_CONF_OPTS += \
	-Dgobject=disabled \
	-Dintrospection=disabled
endif

ifeq ($(BR2_PACKAGE_GRAPHITE2),y)
HARFBUZZ_DEPENDENCIES += graphite2
HARFBUZZ_CONF_OPTS += -Dgraphite=enabled
else
HARFBUZZ_CONF_OPTS += -Dgraphite=disabled
endif

ifeq ($(BR2_PACKAGE_LIBGLIB2),y)
HARFBUZZ_DEPENDENCIES += libglib2
HARFBUZZ_CONF_OPTS += -Dglib=enabled
else
HARFBUZZ_CONF_OPTS += -Dglib=disabled
endif

ifeq ($(BR2_PACKAGE_ICU),y)
HARFBUZZ_DEPENDENCIES += icu
HARFBUZZ_CONF_OPTS += -Dicu=enabled
else
HARFBUZZ_CONF_OPTS += -Dicu=disabled
endif

ifeq ($(BR2_PACKAGE_LIBPNG),y)
HARFBUZZ_CONF_OPTS += -Dpng=enabled
HARFBUZZ_DEPENDENCIES += libpng
else
HARFBUZZ_CONF_OPTS += -Dpng=disabled
endif

ifeq ($(BR2_PACKAGE_ZLIB),y)
HARFBUZZ_CONF_OPTS += -Dzlib=enabled
HARFBUZZ_DEPENDENCIES += zlib
else
HARFBUZZ_CONF_OPTS += -Dzlib=disabled
endif

ifeq ($(BR2_TOOLCHAIN_HAS_THREADS),)
HARFBUZZ_CXXFLAGS += $(TARGET_CXXFLAGS) -DHB_NO_MT
endif

$(eval $(meson-package))
$(eval $(host-meson-package))
