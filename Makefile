TARGET := iphone:clang:latest:15.0
ARCHS = arm64
INSTALL_TARGET_PROCESSES = SpringBoard
THEOS_PACKAGE_SCHEME = rootless

include $(THEOS)/makefiles/common.mk

TWEAK_NAME = FakeCallDemo
FakeCallDemo_FILES = Tweak.x
FakeCallDemo_CFLAGS = -fobjc-arc -Wno-deprecated-declarations
FakeCallDemo_FRAMEWORKS = UIKit AudioToolbox

include $(THEOS_MAKE_PATH)/tweak.mk

SUBPROJECTS += FakeCallHelper
include $(THEOS_MAKE_PATH)/aggregate.mk
