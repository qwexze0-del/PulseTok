TARGET := iphone:clang:14.5:14.0
INSTALL_TARGET_PROCESSES = TikTok

include $(THEOS)/makefiles/common.mk

TWEAK_NAME = PulseTok

PulseTok_FILES = Tweak.x $(wildcard src/*.m)
PulseTok_FRAMEWORKS = UIKit Foundation CoreGraphics QuartzCore Photos AVFoundation
PulseTok_LIBRARIES = c++
PulseTok_CFLAGS = -fobjc-arc -Isrc -Wno-unused-variable -Wno-deprecated-declarations -Wno-nullability-completeness

include $(THEOS_MAKE_PATH)/tweak.mk
