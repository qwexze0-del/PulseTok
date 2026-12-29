#import <UIKit/UIKit.h>
#import "PTSettingsManager.h"

@interface PTGlassTheme : NSObject

+ (UIVisualEffect *)glassBackdropEffect;
+ (CAGradientLayer *)createAmbientGradientForBounds:(CGRect)bounds accent:(UIColor *)accent;
+ (void)applyGlassChromeToView:(UIView *)view cornerRadius:(CGFloat)radius;
+ (void)applyThemeToNavigationBar:(UINavigationBar *)navBar;
+ (void)styleCell:(UITableViewCell *)cell;

@end
