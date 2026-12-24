#import <Foundation/Foundation.h>
#import <CallKit/CallKit.h>

@interface FakeCallKitManager : NSObject <CXProviderDelegate>
@property (nonatomic, strong) CXProvider *provider;
@property (nonatomic, strong) NSUUID *currentCallUUID;
+ (instancetype)sharedInstance;
- (void)triggerIncomingCallWithName:(NSString *)callerName;
- (void)endCurrentCall;
@end
