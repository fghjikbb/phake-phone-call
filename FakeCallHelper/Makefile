TARGET := iphone:clang:latest:15.0
ARCHS = arm64
THEOS_PACKAGE_SCHEME = rootless

include $(THEOS)/makefiles/common.mk

APPLICATION_NAME = FakeCallHelper
FakeCallHelper_FILES = main.m AppDelegate.m FakeCallKitManager.m
FakeCallHelper_FRAMEWORKS = UIKit CallKit AVFoundation
FakeCallHelper_CFLAGS = -fobjc-arc -Wno-deprecated-declarations
FakeCallHelper_CODESIGN_FLAGS = -Sentitlements.plist

include $(THEOS_MAKE_PATH)/application.mk
