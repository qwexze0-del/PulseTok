#import "PTGlassTheme.h"
#import <objc/message.h>

@implementation PTGlassTheme

+ (UIVisualEffect *)glassBackdropEffect {
    if (UIAccessibilityIsReduceTransparencyEnabled()) {
        return nil;
    }
    // Dynamic bridge to iOS 26+ native Liquid Glass (UIGlassEffect)
    Class glassClass = NSClassFromString(@"UIGlassEffect");
    if (glassClass && [glassClass respondsToSelector:@selector(effectWithStyle:)]) {
        UIVisualEffect *(*msgSend)(id, SEL, NSInteger) = (UIVisualEffect *(*)(id, SEL, NSInteger))objc_msgSend;
        UIVisualEffect *effect = msgSend(glassClass, @selector(effectWithStyle:), 0);
        if (effect) {
            return effect;
        }
    }
    return [UIBlurEffect effectWithStyle:UIBlurEffectStyleSystemUltraThinMaterial];
}

+ (CAGradientLayer *)createAmbientGradientForBounds:(CGRect)bounds accent:(UIColor *)accent {
    CAGradientLayer *layer = [CAGradientLayer layer];
    layer.frame = bounds;
    CGFloat r = 0.2, g = 0.68, b = 0.9, a = 1.0;
    [accent getRed:&r green:&g blue:&b alpha:&a];
    layer.colors = @[
        (__bridge id)[UIColor colorWithRed:r * 0.28 green:g * 0.28 blue:b * 0.35 alpha:1.0].CGColor,
        (__bridge id)[UIColor colorWithRed:0.03 green:0.05 blue:0.11 alpha:1.0].CGColor,
        (__bridge id)[UIColor colorWithRed:0.09 green:0.04 blue:0.17 alpha:1.0].CGColor
    ];
    layer.startPoint = CGPointMake(0.0, 0.0);
    layer.endPoint = CGPointMake(1.0, 1.0);
    return layer;
}

+ (void)applyGlassChromeToView:(UIView *)view cornerRadius:(CGFloat)radius {
    view.layer.cornerRadius = radius;
    view.layer.masksToBounds = YES;
    if ([PTSettingsManager designStyle] == PTDesignStyleLiquidGlass && !UIAccessibilityIsReduceTransparencyEnabled()) {
        view.layer.borderWidth = 0.75;
        view.layer.borderColor = [[UIColor whiteColor] colorWithAlphaComponent:0.28].CGColor;
        view.backgroundColor = [[UIColor whiteColor] colorWithAlphaComponent:0.10];
    } else if ([PTSettingsManager designStyle] == PTDesignStyleAMOLED) {
        view.layer.borderWidth = 0.75;
        view.layer.borderColor = [UIColor colorWithWhite:0.20 alpha:1.0].CGColor;
        view.backgroundColor = [[UIColor blackColor] colorWithAlphaComponent:0.86];
    } else {
        view.layer.borderWidth = 0.5;
        view.layer.borderColor = [[UIColor blackColor] colorWithAlphaComponent:0.12].CGColor;
        view.backgroundColor = [[UIColor systemBackgroundColor] colorWithAlphaComponent:0.90];
    }
}

+ (void)applyThemeToNavigationBar:(UINavigationBar *)navBar {
    if (!navBar) return;
    PTDesignStyle style = [PTSettingsManager designStyle];
    UIColor *accent = [PTSettingsManager accentColor];
    UINavigationBarAppearance *app = [[UINavigationBarAppearance alloc] init];

    if (style == PTDesignStyleLiquidGlass && !UIAccessibilityIsReduceTransparencyEnabled()) {
        [app configureWithTransparentBackground];
        app.backgroundEffect = [UIBlurEffect effectWithStyle:UIBlurEffectStyleSystemUltraThinMaterialDark];
        app.titleTextAttributes = @{NSForegroundColorAttributeName: [UIColor whiteColor]};
        navBar.tintColor = accent;
    } else if (style == PTDesignStyleAMOLED) {
        [app configureWithOpaqueBackground];
        app.backgroundColor = [UIColor blackColor];
        app.titleTextAttributes = @{NSForegroundColorAttributeName: [UIColor whiteColor]};
        navBar.tintColor = accent;
    } else {
        [app configureWithDefaultBackground];
        navBar.tintColor = accent;
    }
    navBar.standardAppearance = app;
    navBar.scrollEdgeAppearance = app;
}

+ (void)styleCell:(UITableViewCell *)cell {
    PTDesignStyle style = [PTSettingsManager designStyle];
    BOOL reduce = UIAccessibilityIsReduceTransparencyEnabled();

    cell.layer.borderWidth = 0.0;
    cell.layer.borderColor = nil;

    if (style == PTDesignStyleLiquidGlass && !reduce) {
        cell.backgroundColor = [[UIColor whiteColor] colorWithAlphaComponent:0.10];
        cell.textLabel.textColor = [UIColor whiteColor];
        cell.detailTextLabel.textColor = [[UIColor whiteColor] colorWithAlphaComponent:0.68];
        cell.layer.borderWidth = 0.5;
        cell.layer.borderColor = [[UIColor whiteColor] colorWithAlphaComponent:0.22].CGColor;
        UIView *sel = [[UIView alloc] init];
        sel.backgroundColor = [[UIColor whiteColor] colorWithAlphaComponent:0.18];
        cell.selectedBackgroundView = sel;
    } else if (style == PTDesignStyleAMOLED) {
        cell.backgroundColor = [UIColor colorWithRed:0.06 green:0.06 blue:0.07 alpha:1.0];
        cell.textLabel.textColor = [UIColor whiteColor];
        cell.detailTextLabel.textColor = [UIColor colorWithWhite:0.62 alpha:1.0];
        cell.layer.borderWidth = 0.5;
        cell.layer.borderColor = [UIColor colorWithWhite:0.16 alpha:1.0].CGColor;
        cell.selectedBackgroundView = nil;
    } else {
        cell.backgroundColor = [UIColor secondarySystemGroupedBackgroundColor];
        cell.textLabel.textColor = [UIColor labelColor];
        cell.detailTextLabel.textColor = [UIColor secondaryLabelColor];
        cell.selectedBackgroundView = nil;
    }
}

@end
