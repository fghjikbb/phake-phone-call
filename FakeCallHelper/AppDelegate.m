#import "AppDelegate.h"
#import "FakeCallKitManager.h"

@interface MainViewController : UIViewController
@end

@implementation MainViewController

- (void)viewDidLoad {
    [super viewDidLoad];
    self.view.backgroundColor = [UIColor systemBackgroundColor];

    UILabel *titleLabel = [[UILabel alloc] init];
    titleLabel.text = @"FakeCallHelper（CallKit 測試）";
    titleLabel.font = [UIFont boldSystemFontOfSize:20];
    titleLabel.textAlignment = NSTextAlignmentCenter;

    UILabel *hintLabel = [[UILabel alloc] init];
    hintLabel.text = @"點下方按鈕後可立刻鎖定螢幕，\n3 秒後會彈出原生 CallKit 來電。";
    hintLabel.font = [UIFont systemFontOfSize:14];
    hintLabel.textColor = [UIColor secondaryLabelColor];
    hintLabel.textAlignment = NSTextAlignmentCenter;
    hintLabel.numberOfLines = 0;

    UIButton *btn1 = [UIButton buttonWithType:UIButtonTypeSystem];
    [btn1 setTitle:@"3 秒後來電：Donald Trump" forState:UIControlStateNormal];
    btn1.titleLabel.font = [UIFont boldSystemFontOfSize:17];
    btn1.backgroundColor = [UIColor systemBlueColor];
    [btn1 setTitleColor:[UIColor whiteColor] forState:UIControlStateNormal];
    btn1.layer.cornerRadius = 12;
    [btn1 addTarget:self action:@selector(testTrumpCall) forControlEvents:UIControlEventTouchUpInside];

    UIButton *btn2 = [UIButton buttonWithType:UIButtonTypeSystem];
    [btn2 setTitle:@"3 秒後來電：爸爸" forState:UIControlStateNormal];
    btn2.titleLabel.font = [UIFont boldSystemFontOfSize:17];
    btn2.backgroundColor = [UIColor systemGreenColor];
    [btn2 setTitleColor:[UIColor whiteColor] forState:UIControlStateNormal];
    btn2.layer.cornerRadius = 12;
    [btn2 addTarget:self action:@selector(testDadCall) forControlEvents:UIControlEventTouchUpInside];

    UIStackView *stack = [[UIStackView alloc] initWithArrangedSubviews:@[titleLabel, hintLabel, btn1, btn2]];
    stack.axis = UILayoutConstraintAxisVertical;
    stack.spacing = 16;
    stack.translatesAutoresizingMaskIntoConstraints = NO;
    [self.view addSubview:stack];

    [NSLayoutConstraint activateConstraints:@[
        [stack.centerXAnchor constraintEqualToAnchor:self.view.centerXAnchor],
        [stack.centerYAnchor constraintEqualToAnchor:self.view.centerYAnchor],
        [stack.leadingAnchor constraintEqualToAnchor:self.view.leadingAnchor constant:32],
        [stack.trailingAnchor constraintEqualToAnchor:self.view.trailingAnchor constant:-32],
        [btn1.heightAnchor constraintEqualToConstant:50],
        [btn2.heightAnchor constraintEqualToConstant:50]
    ]];
}

- (void)testTrumpCall {
    dispatch_after(dispatch_time(DISPATCH_TIME_NOW, (int64_t)(3.0 * NSEC_PER_SEC)), dispatch_get_main_queue(), ^{
        [[FakeCallKitManager sharedInstance] triggerIncomingCallWithName:@"Donald Trump"];
    });
}

- (void)testDadCall {
    dispatch_after(dispatch_time(DISPATCH_TIME_NOW, (int64_t)(3.0 * NSEC_PER_SEC)), dispatch_get_main_queue(), ^{
        [[FakeCallKitManager sharedInstance] triggerIncomingCallWithName:@"爸爸"];
    });
}

@end

@implementation AppDelegate

- (BOOL)application:(UIApplication *)application didFinishLaunchingWithOptions:(NSDictionary *)launchOptions {
    [FakeCallKitManager sharedInstance];

    self.window = [[UIWindow alloc] initWithFrame:[UIScreen mainScreen].bounds];
    self.window.rootViewController = [[MainViewController alloc] init];
    [self.window makeKeyAndVisible];
    return YES;
}

- (BOOL)application:(UIApplication *)app openURL:(NSURL *)url options:(NSDictionary<UIApplicationOpenURLOptionsKey,id> *)options {
    if ([url.scheme isEqualToString:@"fakecall"]) {
        NSURLComponents *components = [NSURLComponents componentsWithURL:url resolvingAgainstBaseURL:NO];
        NSString *callerName = @"未知來電";
        for (NSURLQueryItem *item in components.queryItems) {
            if ([item.name isEqualToString:@"name"] && item.value.length > 0) {
                callerName = item.value;
            }
        }
        dispatch_after(dispatch_time(DISPATCH_TIME_NOW, (int64_t)(0.2 * NSEC_PER_SEC)), dispatch_get_main_queue(), ^{
            [[FakeCallKitManager sharedInstance] triggerIncomingCallWithName:callerName];
        });
        return YES;
    }
    return NO;
}

@end
