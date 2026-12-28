################################################################################
#
# sdl2
#
################################################################################
# git describe --tags --abbrev=40 origin/release-2.32.x | cut -d '-' -f 2-
SDL2_VERSION = 2.32.0-278-g978a6f7125d5e405b10380542095a5ded5827256
SDL2_SITE = $(call github,libsdl-org,SDL,$(SDL2_VERSION))
SDL2_LICENSE = Zlib
SDL2_LICENSE_FILES = LICENSE.txt
SDL2_CPE_ID_VENDOR = libsdl
SDL2_CPE_ID_PRODUCT = simple_directmedia_layer
SDL2_INSTALL_STAGING = YES
SDL2_CONFIG_SCRIPTS = sdl2-config
SDL2_SUPPORTS_IN_SOURCE_BUILD = NO
SDL2_DEPENDENCIES = host-pkgconf

# Always build the static library, some packages need it.
# Keep the same library name in debug builds.
# batocera - hidapi is disabled
SDL2_CONF_OPTS = \
	-DSDL_CMAKE_DEBUG_POSTFIX= \
	-DSDL_STATIC=ON \
	-DSDL_ARTS=OFF \
	-DSDL_CCACHE=OFF \
	-DSDL_DBUS=OFF \
	-DSDL_DIRECTFB=OFF \
	-DSDL_DUMMYVIDEO=OFF \
	-DSDL_ESD=OFF \
	-DSDL_HIDAPI=OFF \
	-DSDL_HIDAPI_JOYSTICK=OFF \
	-DSDL_HIDAPI_LIBUSB=OFF \
	-DSDL_IBUS=OFF \
	-DSDL_NAS=OFF \
	-DSDL_OFFSCREEN=OFF \
	-DSDL_RPATH=OFF \
	-DSDL_RPI=OFF \
	-DSDL_SNDIO=OFF \
	-DSDL_TESTS=OFF \
	-DSDL_VIRTUAL_JOYSTICK=OFF \
	-DSDL_VIVANTE=OFF

SDL2_CFLAGS = $(TARGET_CFLAGS)

# batocera - Used in screen rotation (SDL and Retroarch)
ifeq ($(BR2_PACKAGE_ROCKCHIP_RGA),y)
SDL2_DEPENDENCIES += rockchip-rga
SDL2_CONF_OPTS += -DCMAKE_C_STANDARD_LIBRARIES=-lrga
endif

# batocera - use Pipewire audio
ifeq ($(BR2_PACKAGE_PIPEWIRE),y)
SDL2_DEPENDENCIES += pipewire
SDL2_CONF_OPTS += -DSDL_PIPEWIRE=ON
else
SDL2_CONF_OPTS += -DSDL_PIPEWIRE=OFF
endif

# batocera - ensure mesa for riscv is built before sdl2
ifeq ($(BR2_PACKAGE_IMG_MESA3D),y)
SDL2_DEPENDENCIES += img-mesa3d
endif

ifeq ($(BR2_ARM_INSTRUCTIONS_THUMB),y)
SDL2_CFLAGS += -marm
endif

# batocera / with patch sdl2_add_video_mali_gles2.patch / mrfixit
# The patch only adds the option to configure, so set the define here.
ifeq ($(BR2_PACKAGE_HAS_LIBMALI),y)
SDL2_CFLAGS += -DSDL_VIDEO_DRIVER_MALI=1
endif

SDL2_CONF_OPTS += -DCMAKE_C_FLAGS="$(SDL2_CFLAGS)"

ifeq ($(BR2_PACKAGE_HAS_UDEV),y)
SDL2_DEPENDENCIES += udev
SDL2_CONF_OPTS += -DSDL_LIBUDEV=ON
else
SDL2_CONF_OPTS += -DSDL_LIBUDEV=OFF
endif

ifeq ($(BR2_X86_CPU_HAS_MMX),y)
SDL2_CONF_OPTS += -DSDL_MMX=ON
else
SDL2_CONF_OPTS += -DSDL_MMX=OFF
endif

ifeq ($(BR2_X86_CPU_HAS_SSE),y)
SDL2_CONF_OPTS += -DSDL_SSE=ON
else
SDL2_CONF_OPTS += -DSDL_SSE=OFF
endif

ifeq ($(BR2_X86_CPU_HAS_SSE2),y)
SDL2_CONF_OPTS += -DSDL_SSE2=ON
else
SDL2_CONF_OPTS += -DSDL_SSE2=OFF
endif

ifeq ($(BR2_X86_CPU_HAS_SSE3),y)
SDL2_CONF_OPTS += -DSDL_SSE3=ON
else
SDL2_CONF_OPTS += -DSDL_SSE3=OFF
endif

ifeq ($(BR2_X86_CPU_HAS_3DNOW),y)
SDL2_CONF_OPTS += -DSDL_3DNOW=ON
else
SDL2_CONF_OPTS += -DSDL_3DNOW=OFF
endif

ifeq ($(BR2_PACKAGE_SDL2_X11),y)
# X11/extensions/shape.h is provided by libXext.
SDL2_DEPENDENCIES += xlib_libX11 xlib_libXext
SDL2_CONF_OPTS += -DSDL_X11=ON -DSDL_X11_XSHAPE=ON

ifeq ($(BR2_PACKAGE_XLIB_LIBXCURSOR),y)
SDL2_DEPENDENCIES += xlib_libXcursor
SDL2_CONF_OPTS += -DSDL_X11_XCURSOR=ON
else
SDL2_CONF_OPTS += -DSDL_X11_XCURSOR=OFF
endif

ifeq ($(BR2_PACKAGE_XLIB_LIBXFIXES),y)
SDL2_DEPENDENCIES += xlib_libXfixes
SDL2_CONF_OPTS += -DSDL_X11_XFIXES=ON
else
SDL2_CONF_OPTS += -DSDL_X11_XFIXES=OFF
endif

ifeq ($(BR2_PACKAGE_XLIB_LIBXI),y)
SDL2_DEPENDENCIES += xlib_libXi
SDL2_CONF_OPTS += -DSDL_X11_XINPUT=ON
else
SDL2_CONF_OPTS += -DSDL_X11_XINPUT=OFF
endif

ifeq ($(BR2_PACKAGE_XLIB_LIBXRANDR),y)
SDL2_DEPENDENCIES += xlib_libXrandr
SDL2_CONF_OPTS += -DSDL_X11_XRANDR=ON
else
SDL2_CONF_OPTS += -DSDL_X11_XRANDR=OFF
endif

ifeq ($(BR2_PACKAGE_XLIB_LIBXSCRNSAVER),y)
SDL2_DEPENDENCIES += xlib_libXScrnSaver
SDL2_CONF_OPTS += -DSDL_X11_XSCRNSAVER=ON
else
SDL2_CONF_OPTS += -DSDL_X11_XSCRNSAVER=OFF
endif

else
SDL2_CONF_OPTS += -DSDL_X11=OFF
endif

ifeq ($(BR2_PACKAGE_SDL2_WAYLAND),y)
SDL2_DEPENDENCIES += libegl libxkbcommon wayland wayland-protocols
SDL2_CONF_OPTS += -DSDL_WAYLAND=ON
else
SDL2_CONF_OPTS += -DSDL_WAYLAND=OFF
endif

ifeq ($(BR2_PACKAGE_SDL2_OPENGL),y)
SDL2_DEPENDENCIES += libgl
SDL2_CONF_OPTS += -DSDL_OPENGL=ON
else
SDL2_CONF_OPTS += -DSDL_OPENGL=OFF
endif

ifeq ($(BR2_PACKAGE_SDL2_OPENGLES),y)
SDL2_DEPENDENCIES += libgles
SDL2_CONF_OPTS += -DSDL_OPENGLES=ON
else
SDL2_CONF_OPTS += -DSDL_OPENGLES=OFF
endif

ifeq ($(BR2_PACKAGE_ALSA_LIB),y)
SDL2_DEPENDENCIES += alsa-lib
SDL2_CONF_OPTS += -DSDL_ALSA=ON
else
SDL2_CONF_OPTS += -DSDL_ALSA=OFF
endif

ifeq ($(BR2_PACKAGE_JACK2),y)
SDL2_DEPENDENCIES += jack2
SDL2_CONF_OPTS += -DSDL_JACK=ON
else
SDL2_CONF_OPTS += -DSDL_JACK=OFF
endif

ifeq ($(BR2_PACKAGE_LIBSAMPLERATE),y)
SDL2_DEPENDENCIES += libsamplerate
SDL2_CONF_OPTS += -DSDL_LIBSAMPLERATE=ON
else
SDL2_CONF_OPTS += -DSDL_LIBSAMPLERATE=OFF
endif

ifeq ($(BR2_PACKAGE_PULSEAUDIO),y)
SDL2_DEPENDENCIES += pulseaudio
SDL2_CONF_OPTS += -DSDL_PULSEAUDIO=ON
else
SDL2_CONF_OPTS += -DSDL_PULSEAUDIO=OFF
endif

ifeq ($(BR2_PACKAGE_SDL2_KMSDRM),y)
# batocera - needed because of 3aca3b603e8e68752f1846ccb54c8d53c22042d7
ifeq ($(BR2_PACKAGE_HAS_LIBGBM),y)
SDL2_DEPENDENCIES += libgbm
endif
ifeq ($(BR2_PACKAGE_HAS_LIBEGL),y)
SDL2_DEPENDENCIES += libegl
endif
SDL2_DEPENDENCIES += libdrm
SDL2_CONF_OPTS += -DSDL_KMSDRM=ON
else
SDL2_CONF_OPTS += -DSDL_KMSDRM=OFF
endif

# batocera - libdecor
ifeq ($(BR2_PACKAGE_LIBDECOR),y)
SDL2_DEPENDENCIES += libdecor
SDL2_CONF_OPTS += -DSDL_WAYLAND_LIBDECOR=ON
else
SDL2_CONF_OPTS += -DSDL_WAYLAND_LIBDECOR=OFF
endif

# batocera - enable/disable Vulkan support
ifeq ($(BR2_PACKAGE_MESA3D_VULKAN_DRIVER)$(BR2_PACKAGE_VULKAN_LOADER),yy)
SDL2_DEPENDENCIES += mesa3d vulkan-loader
SDL2_CONF_OPTS += -DSDL_VULKAN=ON
else
SDL2_CONF_OPTS += -DSDL_VULKAN=OFF
endif

$(eval $(cmake-package))
