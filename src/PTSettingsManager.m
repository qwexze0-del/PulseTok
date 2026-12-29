#import "PTSettingsManager.h"

static NSString *const kPTDesignStyle = @"pt_design_style";
static NSString *const kPTAccentColor = @"pt_accent_color";
static NSString *const kPTHideAds = @"pt_hide_ads";
static NSString *const kPTHideLive = @"pt_hide_live";
static NSString *const kPTRemoveWatermark = @"pt_remove_watermark";
static NSString *const kPTTransparentComments = @"pt_transparent_comments";
static NSString *const kPTShowProgressBar = @"pt_show_progress_bar";
static NSString *const kPTAutoPlayNext = @"pt_auto_play_next";
static NSString *const kPTHideUIButton = @"pt_hide_ui_button";
static NSString *const kPTRegionEnabled = @"pt_region_enabled";
static NSString *const kPTRegionCode = @"pt_region_code";
static NSString *const kPTSpeedEnabled = @"pt_speed_enabled";
static NSString *const kPTSpeedValue = @"pt_speed_value";
static NSString *const kPTUIOpacity = @"pt_ui_opacity";

@implementation PTSettingsManager

+ (NSUserDefaults *)defaults {
    return [NSUserDefaults standardUserDefaults];
}

+ (PTDesignStyle)designStyle {
    id obj = [[self defaults] objectForKey:kPTDesignStyle];
    if (!obj) return PTDesignStyleLiquidGlass;
    return (PTDesignStyle)[obj integerValue];
}

+ (void)setDesignStyle:(PTDesignStyle)style {
    [[self defaults] setInteger:style forKey:kPTDesignStyle];
    [[self defaults] synchronize];
}

+ (PTAccentColor)accentColorType {
    return (PTAccentColor)[[self defaults] integerForKey:kPTAccentColor];
}

+ (void)setAccentColorType:(PTAccentColor)accent {
    [[self defaults] setInteger:accent forKey:kPTAccentColor];
    [[self defaults] synchronize];
}

+ (UIColor *)accentColor {
    switch ([self accentColorType]) {
        case PTAccentColorPink:
            return [UIColor colorWithRed:1.00 green:0.18 blue:0.33 alpha:1.0];
        case PTAccentColorViolet:
            return [UIColor colorWithRed:0.62 green:0.35 blue:0.98 alpha:1.0];
        case PTAccentColorEmerald:
            return [UIColor colorWithRed:0.16 green:0.80 blue:0.55 alpha:1.0];
        case PTAccentColorCyan:
        default:
            return [UIColor colorWithRed:0.20 green:0.68 blue:0.90 alpha:1.0];
    }
}

+ (BOOL)boolForKey:(NSString *)key defaultValue:(BOOL)defaultValue {
    id obj = [[self defaults] objectForKey:key];
    return obj ? [obj boolValue] : defaultValue;
}

+ (void)setBool:(BOOL)value forKey:(NSString *)key {
    [[self defaults] setBool:value forKey:key];
    [[self defaults] synchronize];
}

+ (BOOL)hideAds { return [self boolForKey:kPTHideAds defaultValue:YES]; }
+ (BOOL)hideLive { return [self boolForKey:kPTHideLive defaultValue:NO]; }
+ (BOOL)removeWatermark { return [self boolForKey:kPTRemoveWatermark defaultValue:YES]; }
+ (BOOL)transparentComments { return [self boolForKey:kPTTransparentComments defaultValue:YES]; }
+ (BOOL)showProgressBar { return [self boolForKey:kPTShowProgressBar defaultValue:YES]; }
+ (BOOL)autoPlayNext { return [self boolForKey:kPTAutoPlayNext defaultValue:NO]; }
+ (BOOL)hideUIButton { return [self boolForKey:kPTHideUIButton defaultValue:YES]; }
+ (BOOL)regionEnabled { return [self boolForKey:kPTRegionEnabled defaultValue:YES]; }

+ (NSString *)selectedRegionCode {
    NSString *code = [[self defaults] stringForKey:kPTRegionCode];
    return code.length ? code : @"US";
}

+ (void)setSelectedRegionCode:(NSString *)code {
    [[self defaults] setObject:(code ?: @"US") forKey:kPTRegionCode];
    [[self defaults] synchronize];
}

+ (BOOL)speedEnabled { return [self boolForKey:kPTSpeedEnabled defaultValue:NO]; }

+ (float)playbackSpeed {
    id obj = [[self defaults] objectForKey:kPTSpeedValue];
    float val = obj ? [obj floatValue] : 1.0f;
    return (val >= 0.25f && val <= 3.0f) ? val : 1.0f;
}

+ (void)setPlaybackSpeed:(float)speed {
    float clamped = MAX(0.25f, MIN(3.0f, speed));
    [[self defaults] setFloat:clamped forKey:kPTSpeedValue];
    [[self defaults] synchronize];
}

+ (CGFloat)uiOpacity {
    id obj = [[self defaults] objectForKey:kPTUIOpacity];
    CGFloat val = obj ? [obj doubleValue] : 1.0;
    return MAX(0.15, MIN(1.0, val));
}

+ (void)setUIOpacity:(CGFloat)opacity {
    CGFloat clamped = MAX(0.15, MIN(1.0, opacity));
    [[self defaults] setDouble:clamped forKey:kPTUIOpacity];
    [[self defaults] synchronize];
}

+ (NSArray<NSString *> *)presetKeys {
    return @[
        kPTDesignStyle, kPTAccentColor, kPTHideAds, kPTHideLive,
        kPTRemoveWatermark, kPTTransparentComments, kPTShowProgressBar,
        kPTAutoPlayNext, kPTHideUIButton, kPTRegionEnabled, kPTRegionCode,
        kPTSpeedEnabled, kPTSpeedValue, kPTUIOpacity
    ];
}

+ (NSString *)exportPresetJSON {
    NSMutableDictionary *dict = [NSMutableDictionary dictionary];
    NSUserDefaults *d = [self defaults];
    for (NSString *key in [self presetKeys]) {
        id val = [d objectForKey:key];
        if (val) dict[key] = val;
    }
    NSError *err = nil;
    NSData *data = [NSJSONSerialization dataWithJSONObject:dict options:NSJSONWritingPrettyPrinted error:&err];
    if (err || !data) return @"{}";
    return [[NSString alloc] initWithData:data encoding:NSUTF8StringEncoding];
}

+ (BOOL)importPresetJSON:(NSString *)json {
    NSData *data = [json dataUsingEncoding:NSUTF8StringEncoding];
    if (!data) return NO;
    NSError *err = nil;
    id obj = [NSJSONSerialization JSONObjectWithData:data options:0 error:&err];
    if (err || ![obj isKindOfClass:[NSDictionary class]]) return NO;

    NSSet *allowed = [NSSet setWithArray:[self presetKeys]];
    NSUserDefaults *d = [self defaults];
    NSDictionary *dict = (NSDictionary *)obj;
    for (NSString *key in dict) {
        if ([allowed containsObject:key]) {
            [d setObject:dict[key] forKey:key];
        }
    }
    [d synchronize];
    return YES;
}

+ (void)resetDefaults {
    NSUserDefaults *d = [self defaults];
    for (NSString *key in [self presetKeys]) {
        [d removeObjectForKey:key];
    }
    [d synchronize];
}

+ (NSUInteger)cleanTemporaryCache {
    NSFileManager *fm = [NSFileManager defaultManager];
    NSString *tmp = NSTemporaryDirectory();
    NSArray<NSString *> *items = [fm contentsOfDirectoryAtPath:tmp error:nil];
    NSUInteger removed = 0;
    for (NSString *name in items) {
        NSString *full = [tmp stringByAppendingPathComponent:name];
        if ([fm removeItemAtPath:full error:nil]) {
            removed++;
        }
    }
    return removed;
}

@end
