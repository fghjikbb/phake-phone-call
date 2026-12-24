#import <UIKit/UIKit.h>
#import <AudioToolbox/AudioToolbox.h>
#import <objc/runtime.h>

@interface LSApplicationWorkspace : NSObject
+ (instancetype)defaultWorkspace;
- (BOOL)openSensitiveURL:(NSURL *)url withOptions:(NSDictionary *)options;
- (BOOL)openURL:(NSURL *)url withOptions:(NSDictionary *)options;
@end

static NSInteger gVolUpCount = 0;
static NSInteger gVolDownCount = 0;
static NSTimeInterval gLastVolUpTime = 0;
static NSTimeInterval gLastVolDownTime = 0;
static NSTimeInterval gLastRawEventTime = 0;
static const NSTimeInterval kTapIntervalLimit = 1.2;
static const NSTimeInterval kDuplicateEventThreshold = 0.08;
static const NSInteger kRequiredTaps = 10;

static void triggerFakeCall(NSString *name) {
    NSString *encoded = [name stringByAddingPercentEncodingWithAllowedCharacters:[NSCharacterSet URLQueryAllowedCharacterSet]];
    NSString *urlString = [NSString stringWithFormat:@"fakecall://call?name=%@", encoded ?: @""];
    NSURL *url = [NSURL URLWithString:urlString];
    if (!url) return;

    dispatch_async(dispatch_get_main_queue(), ^{
        Class workspaceClass = %c(LSApplicationWorkspace);
        if (workspaceClass && [workspaceClass respondsToSelector:@selector(defaultWorkspace)]) {
            LSApplicationWorkspace *workspace = [workspaceClass defaultWorkspace];
            if ([workspace respondsToSelector:@selector(openSensitiveURL:withOptions:)]) {
                [workspace openSensitiveURL:url withOptions:nil];
                return;
            }
            if ([workspace respondsToSelector:@selector(openURL:withOptions:)]) {
                [workspace openURL:url withOptions:nil];
                return;
            }
        }
        [[UIApplication sharedApplication] openURL:url options:@{} completionHandler:nil];
    });
}

static void handleVolumePress(BOOL isUp) {
    NSTimeInterval now = [[NSProcessInfo processInfo] systemUptime];

    // 避免同一顆按鍵被兩個 Hook 重複計算
    if (now - gLastRawEventTime < kDuplicateEventThreshold) {
        return;
    }
    gLastRawEventTime = now;

    // 短震動回饋，方便確認 Hook 已生效（測試正常後可刪除此行）
    AudioServicesPlaySystemSound(1519);

    if (isUp) {
        gVolDownCount = 0;
        if (now - gLastVolUpTime <= kTapIntervalLimit) {
            gVolUpCount += 1;
        } else {
            gVolUpCount = 1;
        }
        gLastVolUpTime = now;

        if (gVolUpCount >= kRequiredTaps) {
            gVolUpCount = 0;
            triggerFakeCall(@"Donald Trump");
        }
    } else {
        gVolUpCount = 0;
        if (now - gLastVolDownTime <= kTapIntervalLimit) {
            gVolDownCount += 1;
        } else {
            gVolDownCount = 1;
        }
        gLastVolDownTime = now;

        if (gVolDownCount >= kRequiredTaps) {
            gVolDownCount = 0;
            triggerFakeCall(@"爸爸");
        }
    }
}

%hook SBVolumeHardwareButtonActions

- (void)volumeIncreasePressDown {
    %orig;
    handleVolumePress(YES);
}

- (void)volumeDecreasePressDown {
    %orig;
    handleVolumePress(NO);
}

%end

%hook SBVolumeControl

- (void)increaseVolume {
    %orig;
    handleVolumePress(YES);
}

- (void)decreaseVolume {
    %orig;
    handleVolumePress(NO);
}

%end
