#import "FakeCallKitManager.h"
#import <AVFoundation/AVFoundation.h>

@implementation FakeCallKitManager

+ (instancetype)sharedInstance {
    static FakeCallKitManager *instance = nil;
    static dispatch_once_t onceToken;
    dispatch_once(&onceToken, ^{
        instance = [[FakeCallKitManager alloc] init];
    });
    return instance;
}

- (instancetype)init {
    self = [super init];
    if (self) {
        CXProviderConfiguration *config = [[CXProviderConfiguration alloc] init];
        config.supportsVideo = NO;
        config.maximumCallsPerCallGroup = 1;
        config.maximumCallGroups = 1;
        config.supportedHandleTypes = [NSSet setWithObject:@(CXHandleTypeGeneric)];
        config.includesCallsInRecents = NO;

        self.provider = [[CXProvider alloc] initWithConfiguration:config];
        [self.provider setDelegate:self queue:dispatch_get_main_queue()];
    }
    return self;
}

- (void)triggerIncomingCallWithName:(NSString *)callerName {
    NSString *finalName = (callerName.length > 0) ? callerName : @"未知來電";
    dispatch_async(dispatch_get_main_queue(), ^{
        if (self.currentCallUUID != nil) {
            [self.provider reportCallWithUUID:self.currentCallUUID
                                  endedAtDate:[NSDate date]
                                       reason:CXCallEndedReasonRemoteEnded];
            self.currentCallUUID = nil;
        }

        self.currentCallUUID = [NSUUID UUID];
        CXCallUpdate *update = [[CXCallUpdate alloc] init];
        update.remoteHandle = [[CXHandle alloc] initWithType:CXHandleTypeGeneric value:finalName];
        update.localizedCallerName = finalName;
        update.hasVideo = NO;

        [self.provider reportNewIncomingCallWithUUID:self.currentCallUUID
                                              update:update
                                          completion:^(NSError * _Nullable error) {
            if (error) {
                NSLog(@"[FakeCallHelper] CallKit error: %@", error);
                self.currentCallUUID = nil;
            }
        }];
    });
}

- (void)endCurrentCall {
    dispatch_async(dispatch_get_main_queue(), ^{
        if (self.currentCallUUID) {
            [self.provider reportCallWithUUID:self.currentCallUUID
                                  endedAtDate:[NSDate date]
                                       reason:CXCallEndedReasonRemoteEnded];
            self.currentCallUUID = nil;
        }
    });
}

#pragma mark - CXProviderDelegate

- (void)providerDidReset:(CXProvider *)provider {
    self.currentCallUUID = nil;
}

- (void)provider:(CXProvider *)provider performAnswerCallAction:(CXAnswerCallAction *)action {
    AVAudioSession *session = [AVAudioSession sharedInstance];
    [session setCategory:AVAudioSessionCategoryPlayAndRecord
                    mode:AVAudioSessionModeVoiceChat
                 options:AVAudioSessionCategoryOptionAllowBluetooth
                   error:nil];
    [session setActive:YES error:nil];
    [action fulfill];
}

- (void)provider:(CXProvider *)provider performEndCallAction:(CXEndCallAction *)action {
    self.currentCallUUID = nil;
    [[AVAudioSession sharedInstance] setActive:NO
                                   withOptions:AVAudioSessionSetActiveOptionNotifyOthersOnDeactivation
                                         error:nil];
    [action fulfill];
}

- (void)provider:(CXProvider *)provider performSetMutedCallAction:(CXSetMutedCallAction *)action {
    [action fulfill];
}

@end
