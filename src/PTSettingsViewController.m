#import "PTSettingsViewController.h"
#import "PTSettingsManager.h"
#import "PTGlassTheme.h"

@interface PTSettingsViewController ()
@property (nonatomic, strong) UITableView *tableView;
@property (nonatomic, strong) UIVisualEffectView *backdropView;
@property (nonatomic, strong) CAGradientLayer *ambientGradient;
@end

@implementation PTSettingsViewController

- (void)viewDidLoad {
    [super viewDidLoad];
    self.title = @"PulseTok";

    self.navigationItem.rightBarButtonItem = [[UIBarButtonItem alloc]
        initWithBarButtonSystemItem:UIBarButtonSystemItemDone
                             target:self
                             action:@selector(closeSettings)];

    self.ambientGradient = [PTGlassTheme createAmbientGradientForBounds:self.view.bounds
                                                                 accent:[PTSettingsManager accentColor]];
    [self.view.layer insertSublayer:self.ambientGradient atIndex:0];

    self.backdropView = [[UIVisualEffectView alloc] initWithEffect:[PTGlassTheme glassBackdropEffect]];
    self.backdropView.frame = self.view.bounds;
    self.backdropView.autoresizingMask = UIViewAutoresizingFlexibleWidth | UIViewAutoresizingFlexibleHeight;
    [self.view addSubview:self.backdropView];

    self.tableView = [[UITableView alloc] initWithFrame:CGRectZero style:UITableViewStyleInsetGrouped];
    self.tableView.translatesAutoresizingMaskIntoConstraints = NO;
    self.tableView.dataSource = self;
    self.tableView.delegate = self;
    self.tableView.keyboardDismissMode = UIScrollViewKeyboardDismissModeOnDrag;
    [self.view addSubview:self.tableView];

    [NSLayoutConstraint activateConstraints:@[
        [self.tableView.leadingAnchor constraintEqualToAnchor:self.view.leadingAnchor],
        [self.tableView.trailingAnchor constraintEqualToAnchor:self.view.trailingAnchor],
        [self.tableView.topAnchor constraintEqualToAnchor:self.view.safeAreaLayoutGuide.topAnchor],
        [self.tableView.bottomAnchor constraintEqualToAnchor:self.view.safeAreaLayoutGuide.bottomAnchor]
    ]];

    [self applyThemeAnimated:NO];
}

- (void)viewDidLayoutSubviews {
    [super viewDidLayoutSubviews];
    self.ambientGradient.frame = self.view.bounds;
}

- (void)closeSettings {
    [self dismissViewControllerAnimated:YES completion:nil];
}

- (void)applyThemeAnimated:(BOOL)animated {
    PTDesignStyle style = [PTSettingsManager designStyle];
    BOOL reduce = UIAccessibilityIsReduceTransparencyEnabled();

    void (^work)(void) = ^{
        if (style == PTDesignStyleLiquidGlass && !reduce) {
            self.overrideUserInterfaceStyle = UIUserInterfaceStyleDark;
            self.view.backgroundColor = [UIColor colorWithRed:0.03 green:0.05 blue:0.10 alpha:1.0];
            [self.ambientGradient removeFromSuperlayer];
            self.ambientGradient = [PTGlassTheme createAmbientGradientForBounds:self.view.bounds
                                                                         accent:[PTSettingsManager accentColor]];
            [self.view.layer insertSublayer:self.ambientGradient atIndex:0];
            self.ambientGradient.hidden = NO;
            self.backdropView.hidden = NO;
            self.backdropView.effect = [PTGlassTheme glassBackdropEffect];
            self.tableView.backgroundColor = [UIColor clearColor];
            self.tableView.separatorColor = [[UIColor whiteColor] colorWithAlphaComponent:0.14];
        } else if (style == PTDesignStyleAMOLED) {
            self.overrideUserInterfaceStyle = UIUserInterfaceStyleDark;
            self.view.backgroundColor = [UIColor blackColor];
            self.ambientGradient.hidden = YES;
            self.backdropView.hidden = YES;
            self.tableView.backgroundColor = [UIColor blackColor];
            self.tableView.separatorColor = [UIColor colorWithWhite:0.18 alpha:1.0];
        } else {
            self.overrideUserInterfaceStyle = UIUserInterfaceStyleUnspecified;
            self.view.backgroundColor = [UIColor systemGroupedBackgroundColor];
            self.ambientGradient.hidden = YES;
            self.backdropView.hidden = YES;
            self.tableView.backgroundColor = [UIColor systemGroupedBackgroundColor];
            self.tableView.separatorColor = [UIColor separatorColor];
        }
        [PTGlassTheme applyThemeToNavigationBar:self.navigationController.navigationBar];
        [self.tableView reloadData];
    };

    if (animated) {
        [UIView transitionWithView:self.view
                          duration:0.25
                           options:UIViewAnimationOptionTransitionCrossDissolve | UIViewAnimationOptionAllowUserInteraction
                        animations:work
                        completion:nil];
    } else {
        work();
    }
}

#pragma mark - TableView DataSource

- (NSInteger)numberOfSectionsInTableView:(UITableView *)tableView {
    return 4;
}

- (NSString *)tableView:(UITableView *)tableView titleForHeaderInSection:(NSInteger)section {
    switch (section) {
        case 0: return @"Дизайн и тема";
        case 1: return @"Визуал ленты (только UI)";
        case 2: return @"Плеер и интерфейс";
        case 3: return @"Профиль настроек и кэш";
        default: return @"";
    }
}

- (NSString *)tableView:(UITableView *)tableView titleForFooterInSection:(NSInteger)section {
    if (section == 3) {
        return @"PulseTok работает полностью локально на уровне UI — официальные серверы TikTok не изменяются.";
    }
    return nil;
}

- (NSInteger)tableView:(UITableView *)tableView numberOfRowsInSection:(NSInteger)section {
    switch (section) {
        case 0: return 3; // Theme, Accent, UI Opacity
        case 1: return 4; // Hide ads (UI), Hide live, Transparent comments, Hide UI toggle
        case 2: return 3; // Progress bar, Auto-play, Speed toggle+slider
        case 3: return 4; // Export, Import, Clean cache, Reset
        default: return 0;
    }
}

- (UITableViewCell *)tableView:(UITableView *)tableView cellForRowAtIndexPath:(NSIndexPath *)indexPath {
    if (indexPath.section == 0) {
        if (indexPath.row == 0) {
            return [self segmentedCellWithItems:@[@"Classic", @"Liquid Glass", @"AMOLED"]
                                       selected:[PTSettingsManager designStyle]
                                         action:@selector(designChanged:)];
        }
        if (indexPath.row == 1) {
            return [self segmentedCellWithItems:@[@"Cyan", @"Pink", @"Violet", @"Emerald"]
                                       selected:[PTSettingsManager accentColorType]
                                         action:@selector(accentChanged:)];
        }
        return [self sliderCellWithTitle:@"Прозрачность кнопок ленты"
                                minValue:0.15f
                                maxValue:1.0f
                                   value:(float)[PTSettingsManager uiOpacity]
                                  format:@"%.0f%%"
                              multiplier:100.0f
                                  action:@selector(opacityChanged:)];
    }

    if (indexPath.section == 1) {
        switch (indexPath.row) {
            case 0: return [self switchCell:@"Скрыть рекламные карточки" detail:@"Визуально прячет рекламные блоки в ленте" key:@"pt_hide_ads" def:YES];
            case 1: return [self switchCell:@"Скрыть эфиры (LIVE)" detail:@"Не показывает плашки эфиров в интерфейсе" key:@"pt_hide_live" def:NO];
            case 2: return [self switchCell:@"Прозрачные комментарии" detail:@"Делает панель комментариев полупрозрачной" key:@"pt_transparent_comments" def:YES];
            case 3: return [self switchCell:@"Кнопка скрытия UI" detail:@"Добавляет кнопку «только видео» поверх ленты" key:@"pt_hide_ui_button" def:YES];
        }
    }

    if (indexPath.section == 2) {
        switch (indexPath.row) {
            case 0: return [self switchCell:@"Прогресс-бар видео" detail:@"Всегда показывать полоску перемотки" key:@"pt_show_progress_bar" def:YES];
            case 1: return [self switchCell:@"Автопролистывание" detail:@"Переходить к следующему ролику после окончания" key:@"pt_auto_play_next" def:NO];
            case 2: return [self sliderCellWithTitle:@"Скорость плеера"
                                            minValue:0.5f
                                            maxValue:2.5f
                                               value:[PTSettingsManager playbackSpeed]
                                              format:@"%.2fx"
                                          multiplier:1.0f
                                              action:@selector(speedChanged:)];
        }
    }

    UITableViewCell *cell = [[UITableViewCell alloc] initWithStyle:UITableViewCellStyleSubtitle reuseIdentifier:nil];
    [PTGlassTheme styleCell:cell];
    if (indexPath.row == 0) {
        cell.textLabel.text = @"Экспорт пресета в буфер обмена";
        cell.detailTextLabel.text = @"Копирует все настройки PulseTok в JSON";
    } else if (indexPath.row == 1) {
        cell.textLabel.text = @"Импорт пресета из буфера обмена";
        cell.detailTextLabel.text = @"Загружает JSON-конфиг";
    } else if (indexPath.row == 2) {
        cell.textLabel.text = @"Очистить временный кэш";
        cell.detailTextLabel.text = @"Удаляет файлы из папки tmp";
    } else {
        cell.textLabel.text = @"Сбросить настройки по умолчанию";
        cell.textLabel.textColor = [UIColor systemRedColor];
    }
    return cell;
}

- (void)tableView:(UITableView *)tableView didSelectRowAtIndexPath:(NSIndexPath *)indexPath {
    [tableView deselectRowAtIndexPath:indexPath animated:YES];
    if (indexPath.section != 3) return;

    if (indexPath.row == 0) {
        [UIPasteboard generalPasteboard].string = [PTSettingsManager exportPresetJSON];
        [self showToast:@"Пресет скопирован (JSON)"];
    } else if (indexPath.row == 1) {
        NSString *txt = [UIPasteboard generalPasteboard].string ?: @"";
        BOOL ok = [PTSettingsManager importPresetJSON:txt];
        [self applyThemeAnimated:YES];
        [self showToast:(ok ? @"Пресет импортирован" : @"Неверный JSON в буфере")];
    } else if (indexPath.row == 2) {
        NSUInteger n = [PTSettingsManager cleanTemporaryCache];
        [self showToast:[NSString stringWithFormat:@"Удалено временных файлов: %lu", (unsigned long)n]];
    } else if (indexPath.row == 3) {
        [PTSettingsManager resetDefaults];
        [self applyThemeAnimated:YES];
        [self showToast:@"Настройки сброшены"];
    }
}

#pragma mark - Cell Builders

- (UITableViewCell *)segmentedCellWithItems:(NSArray<NSString *> *)items selected:(NSInteger)selected action:(SEL)action {
    UITableViewCell *cell = [[UITableViewCell alloc] initWithStyle:UITableViewCellStyleDefault reuseIdentifier:nil];
    cell.selectionStyle = UITableViewCellSelectionStyleNone;
    [PTGlassTheme styleCell:cell];

    UISegmentedControl *seg = [[UISegmentedControl alloc] initWithItems:items];
    seg.translatesAutoresizingMaskIntoConstraints = NO;
    seg.selectedSegmentIndex = selected;
    seg.selectedSegmentTintColor = [[PTSettingsManager accentColor] colorWithAlphaComponent:0.55];
    [seg addTarget:self action:action forControlEvents:UIControlEventValueChanged];
    if ([PTSettingsManager designStyle] != PTDesignStyleClassic) {
        [seg setTitleTextAttributes:@{NSForegroundColorAttributeName: [UIColor whiteColor]} forState:UIControlStateNormal];
        [seg setTitleTextAttributes:@{NSForegroundColorAttributeName: [UIColor whiteColor]} forState:UIControlStateSelected];
    }
    [cell.contentView addSubview:seg];
    [NSLayoutConstraint activateConstraints:@[
        [seg.leadingAnchor constraintEqualToAnchor:cell.contentView.leadingAnchor constant:12],
        [seg.trailingAnchor constraintEqualToAnchor:cell.contentView.trailingAnchor constant:-12],
        [seg.topAnchor constraintEqualToAnchor:cell.contentView.topAnchor constant:10],
        [seg.bottomAnchor constraintEqualToAnchor:cell.contentView.bottomAnchor constant:-10],
        [seg.heightAnchor constraintEqualToConstant:34]
    ]];
    return cell;
}

- (UITableViewCell *)switchCell:(NSString *)title detail:(NSString *)detail key:(NSString *)key def:(BOOL)def {
    UITableViewCell *cell = [[UITableViewCell alloc] initWithStyle:UITableViewCellStyleSubtitle reuseIdentifier:nil];
    cell.selectionStyle = UITableViewCellSelectionStyleNone;
    [PTGlassTheme styleCell:cell];

    UISwitch *sw = [[UISwitch alloc] init];
    sw.on = [PTSettingsManager boolForKey:key defaultValue:def];
    sw.onTintColor = [PTSettingsManager accentColor];
    sw.accessibilityLabel = key;
    [sw addTarget:self action:@selector(switchChanged:) forControlEvents:UIControlEventValueChanged];
    cell.accessoryView = sw;

    cell.textLabel.text = title;
    cell.detailTextLabel.text = detail;
    cell.detailTextLabel.numberOfLines = 0;
    return cell;
}

- (UITableViewCell *)sliderCellWithTitle:(NSString *)title minValue:(float)min maxValue:(float)max value:(float)val format:(NSString *)fmt multiplier:(float)mult action:(SEL)action {
    UITableViewCell *cell = [[UITableViewCell alloc] initWithStyle:UITableViewCellStyleDefault reuseIdentifier:nil];
    cell.selectionStyle = UITableViewCellSelectionStyleNone;
    [PTGlassTheme styleCell:cell];

    UILabel *label = [[UILabel alloc] init];
    label.translatesAutoresizingMaskIntoConstraints = NO;
    label.font = [UIFont systemFontOfSize:15 weight:UIFontWeightMedium];
    label.textColor = cell.textLabel.textColor;
    label.text = [NSString stringWithFormat:@"%@: %@", title, [NSString stringWithFormat:fmt, val * mult]];

    UISlider *slider = [[UISlider alloc] init];
    slider.translatesAutoresizingMaskIntoConstraints = NO;
    slider.minimumValue = min;
    slider.maximumValue = max;
    slider.value = val;
    slider.minimumTrackTintColor = [PTSettingsManager accentColor];
    slider.accessibilityHint = title;
    slider.tag = (NSInteger)(mult > 1.0f ? 1 : 2);
    [slider addTarget:self action:action forControlEvents:UIControlEventValueChanged];

    [cell.contentView addSubview:label];
    [cell.contentView addSubview:slider];
    [NSLayoutConstraint activateConstraints:@[
        [label.leadingAnchor constraintEqualToAnchor:cell.contentView.leadingAnchor constant:16],
        [label.trailingAnchor constraintEqualToAnchor:cell.contentView.trailingAnchor constant:-16],
        [label.topAnchor constraintEqualToAnchor:cell.contentView.topAnchor constant:10],

        [slider.leadingAnchor constraintEqualToAnchor:cell.contentView.leadingAnchor constant:16],
        [slider.trailingAnchor constraintEqualToAnchor:cell.contentView.trailingAnchor constant:-16],
        [slider.topAnchor constraintEqualToAnchor:label.bottomAnchor constant:6],
        [slider.bottomAnchor constraintEqualToAnchor:cell.contentView.bottomAnchor constant:-10]
    ]];
    return cell;
}

#pragma mark - Actions

- (void)designChanged:(UISegmentedControl *)sender {
    [PTSettingsManager setDesignStyle:(PTDesignStyle)sender.selectedSegmentIndex];
    [self applyThemeAnimated:YES];
}

- (void)accentChanged:(UISegmentedControl *)sender {
    [PTSettingsManager setAccentColorType:(PTAccentColor)sender.selectedSegmentIndex];
    [self applyThemeAnimated:YES];
}

- (void)switchChanged:(UISwitch *)sender {
    [PTSettingsManager setBool:sender.isOn forKey:sender.accessibilityLabel];
}

- (void)opacityChanged:(UISlider *)sender {
    [PTSettingsManager setUIOpacity:sender.value];
    [[NSNotificationCenter defaultCenter] postNotificationName:@"PulseTokVisualUpdate" object:nil];
}

- (void)speedChanged:(UISlider *)sender {
    [PTSettingsManager setPlaybackSpeed:sender.value];
    [PTSettingsManager setBool:(fabsf(sender.value - 1.0f) > 0.04f) forKey:@"pt_speed_enabled"];
}

- (void)showToast:(NSString *)message {
    UIAlertController *alert = [UIAlertController alertControllerWithTitle:nil message:message preferredStyle:UIAlertControllerStyleAlert];
    [self presentViewController:alert animated:YES completion:^{
        dispatch_after(dispatch_time(DISPATCH_TIME_NOW, (int64_t)(1.1 * NSEC_PER_SEC)), dispatch_get_main_queue(), ^{
            [alert dismissViewControllerAnimated:YES completion:nil];
        });
    }];
}

@end
