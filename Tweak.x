#import <UIKit/UIKit.h>
#import <AVFoundation/AVFoundation.h>
#import "PTSettingsManager.h"
#import "PTGlassTheme.h"
#import "PTSettingsViewController.h"

@interface AWEAwemePlayInteractionViewController : UIViewController
@end

@interface AWECommentContainerViewController : UIViewController
@end

static UIButton *pt_floatingButton = nil;
static BOOL pt_uiHidden = NO;

static UIViewController *pt_topViewController(void) {
    UIWindow *win = nil;
    for (UIScene *scene in [UIApplication sharedApplication].connectedScenes) {
        if (scene.activationState == UISceneActivationStateForegroundActive && [scene isKindOfClass:[UIWindowScene class]]) {
            for (UIWindow *w in ((UIWindowScene *)scene).windows) {
                if (w.isKeyWindow) { win = w; break; }
            }
        }
        if (win) break;
    }
    if (!win) return nil;
    UIViewController *vc = win.rootViewController;
    while (vc.presentedViewController) vc = vc.presentedViewController;
    return vc;
}

static void pt_openSettings(void) {
    UIViewController *top = pt_topViewController();
    if (!top || [top isKindOfClass:[PTSettingsViewController class]]) return;
    PTSettingsViewController *settingsVC = [[PTSettingsViewController alloc] init];
    UINavigationController *nav = [[UINavigationController alloc] initWithRootViewController:settingsVC];
    nav.modalPresentationStyle = UIModalPresentationPageSheet;
    [top presentViewController:nav animated:YES completion:nil];
}

%hook UIWindow

- (void)makeKeyAndVisible {
    %orig;
    if (!pt_floatingButton && [self isKindOfClass:[UIWindow class]]) {
        dispatch_async(dispatch_get_main_queue(), ^{
            if (pt_floatingButton) return;
            UIButton *btn = [UIButton buttonWithType:UIButtonTypeSystem];
            btn.frame = CGRectMake(self.bounds.size.width - 58, 120, 44, 44);
            btn.autoresizingMask = UIViewAutoresizingFlexibleLeftMargin | UIViewAutoresizingFlexibleBottomMargin;
            [btn setImage:[UIImage systemImageNamed:@"sparkles"] forState:UIControlStateNormal];
            btn.tintColor = [PTSettingsManager accentColor];
            [PTGlassTheme applyGlassChromeToView:btn cornerRadius:22];

            [btn addAction:[UIAction actionWithHandler:^(__kindof UIAction * _Nonnull action) {
                pt_openSettings();
            }] forControlEvents:UIControlEventTouchUpInside];

            UIPanGestureRecognizer *pan = [[UIPanGestureRecognizer alloc] initWithTarget:self action:@selector(pt_dragFloatingButton:)];
            [btn addGestureRecognizer:pan];

            [self addSubview:btn];
            pt_floatingButton = btn;
        });
    }
}

%new
- (void)pt_dragFloatingButton:(UIPanGestureRecognizer *)pan {
    UIView *v = pan.view;
    if (!v) return;
    CGPoint t = [pan translationInView:self];
    v.center = CGPointMake(
        MAX(28, MIN(self.bounds.size.width - 28, v.center.x + t.x)),
        MAX(64, MIN(self.bounds.size.height - 64, v.center.y + t.y))
    );
    [pan setTranslation:CGPointZero inView:self];
}

- (void)motionEnded:(UIEventSubtype)motion withEvent:(UIEvent *)event {
    %orig;
    if (motion == UIEventSubtypeMotionShake) {
        pt_openSettings();
    }
}

%end

// Visual-only UI tweaks — official TikTok servers & requests remain untouched
%hook AWEAwemePlayInteractionViewController

- (void)viewDidAppear:(BOOL)animated {
    %orig;
    if (self.view) {
        self.view.alpha = pt_uiHidden ? 0.0 : [PTSettingsManager uiOpacity];
    }
}

%end

%hook AWECommentContainerViewController

- (void)viewDidLoad {
    %orig;
    if ([PTSettingsManager transparentComments] && self.view) {
        self.view.backgroundColor = [UIColor clearColor];
    }
}

%end

%hook AWEAwemeModel

- (BOOL)isAds {
    return [PTSettingsManager hideAds] ? NO : %orig;
}

%end

%hook AVPlayer

- (void)play {
    %orig;
    if ([PTSettingsManager speedEnabled]) {
        self.rate = [PTSettingsManager playbackSpeed];
    }
}

%end

%ctor {
    [[NSNotificationCenter defaultCenter] addObserverForName:@"PulseTokVisualUpdate"
                                                    object:nil
                                                     queue:[NSOperationQueue mainQueue]
                                                usingBlock:^(NSNotification *note) {
        if (pt_floatingButton) {
            pt_floatingButton.tintColor = [PTSettingsManager accentColor];
            [PTGlassTheme applyGlassChromeToView:pt_floatingButton cornerRadius:22];
        }
    }];
}
