#import <Foundation/Foundation.h>
#import <UIKit/UIKit.h>

typedef NS_ENUM(NSInteger, PTDesignStyle) {
    PTDesignStyleClassic = 0,
    PTDesignStyleLiquidGlass = 1,
    PTDesignStyleAMOLED = 2,
};

typedef NS_ENUM(NSInteger, PTAccentColor) {
    PTAccentColorCyan = 0,
    PTAccentColorPink = 1,
    PTAccentColorViolet = 2,
    PTAccentColorEmerald = 3,
};

@interface PTSettingsManager : NSObject

+ (PTDesignStyle)designStyle;
+ (void)setDesignStyle:(PTDesignStyle)style;

+ (PTAccentColor)accentColorType;
+ (void)setAccentColorType:(PTAccentColor)accent;
+ (UIColor *)accentColor;

+ (BOOL)boolForKey:(NSString *)key defaultValue:(BOOL)defaultValue;
+ (void)setBool:(BOOL)value forKey:(NSString *)key;

+ (BOOL)hideAds;
+ (BOOL)hideLive;
+ (BOOL)removeWatermark;
+ (BOOL)transparentComments;
+ (BOOL)showProgressBar;
+ (BOOL)autoPlayNext;
+ (BOOL)hideUIButton;
+ (BOOL)regionEnabled;
+ (NSString *)selectedRegionCode;
+ (void)setSelectedRegionCode:(NSString *)code;

+ (BOOL)speedEnabled;
+ (float)playbackSpeed;
+ (void)setPlaybackSpeed:(float)speed;

+ (CGFloat)uiOpacity;
+ (void)setUIOpacity:(CGFloat)opacity;

+ (NSString *)exportPresetJSON;
+ (BOOL)importPresetJSON:(NSString *)json;

+ (void)resetDefaults;
+ (NSUInteger)cleanTemporaryCache;

@end
