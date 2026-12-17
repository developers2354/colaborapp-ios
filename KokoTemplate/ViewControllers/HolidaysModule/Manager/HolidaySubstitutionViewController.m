//
//  HolidaySubstitutionViewController.m
//  KokoTemplate
//
//  Created by Desarrollo on 09/04/26.
//  Copyright © 2026 Coppel. All rights reserved.
//

#import "HolidaySubstitutionViewController.h"
#import "ManagerHolidaysWS.h"
#import "YBHud.h"
#import "Utils.h"

// -------------------------------------------------------
#pragma mark - Interface
// -------------------------------------------------------

@interface HolidaySubstitutionViewController () <UITableViewDelegate, UITableViewDataSource, UITextFieldDelegate, UIScrollViewDelegate, PushNavigationDelegate>

// Navigation header
@property (strong, nonatomic) UIView       *headerView;
@property (strong, nonatomic) UIButton     *backButton;
@property (strong, nonatomic) UILabel      *navTitleLabel;

// Scroll + content
@property (strong, nonatomic) UIScrollView *scrollView;
@property (strong, nonatomic) UIView       *contentView;

// Form fields
@property (strong, nonatomic) UITextField  *teamField;
@property (strong, nonatomic) UITextField  *employeeNumberField;
@property (strong, nonatomic) UITextField  *nameField;
@property (strong, nonatomic) UITextField  *positionField;
@property (strong, nonatomic) UITextField  *dateField;
@property (strong, nonatomic) UISwitch     *confidentialSwitch;
@property (strong, nonatomic) UIButton     *saveButton;
@property (strong, nonatomic) CAGradientLayer *saveButtonGradient;

// Team selection
@property (strong, nonatomic) NSString     *selectedDepartmentId;

// PersonId de Oracle del colaborador elegido como suplente (viene de /workers/search)
@property (strong, nonatomic) NSString     *selectedWorkerPersonId;

// Current substitution (active)
@property (strong, nonatomic) NSDictionary *currentSubstitution;
@property (strong, nonatomic) UIButton     *updateExpirationButton;
@property (strong, nonatomic) UIButton     *deletePermissionsButton;
@property (strong, nonatomic) UIView       *activeSubstitutionActionsView;
@property (strong, nonatomic) NSLayoutConstraint *saveButtonBottomToCard;
@property (strong, nonatomic) NSLayoutConstraint *actionsViewBottomToCard;

// Departments (from API)
@property (strong, nonatomic) NSArray<NSDictionary *> *availableDepartments;

// Worker autocomplete
@property (strong, nonatomic) NSArray<NSDictionary *> *availableWorkers;
@property (strong, nonatomic) UITableView             *workerSuggestionsTable;
@property (strong, nonatomic) UIView                  *nameContainerView;
@property (strong, nonatomic) NSTimer                 *searchTimer;
@property (assign, nonatomic) BOOL                     suppressSearch;

// Date state
@property (strong, nonatomic) UIDatePicker *datePicker;
@property (strong, nonatomic) NSDate       *selectedDate;
@property (assign, nonatomic) BOOL          hasSelectedDate;

@end

// -------------------------------------------------------
#pragma mark - Exact Android colors (substitution palette)
// -------------------------------------------------------

// #004695 – substitution_primary (dark navy)
static UIColor *SubPrimary(void)             { return [UIColor colorWithRed:0.00 green:0.275 blue:0.584 alpha:1.0]; }
// #1C42E8 – substitution_primary_container (bright blue)
static UIColor *SubPrimaryContainer(void)    { return [UIColor colorWithRed:0.110 green:0.259 blue:0.910 alpha:1.0]; }
// #D6E3FF – substitution_primary_fixed (lock icon bg)
static UIColor *SubPrimaryFixed(void)        { return [UIColor colorWithRed:0.839 green:0.890 blue:1.000 alpha:1.0]; }
// #DAFFDF – substitution_security_bg (green card)
static UIColor *SubSecurityBg(void)          { return [UIColor colorWithRed:0.855 green:1.000 blue:0.875 alpha:1.0]; }
// #FDF3DC – substitution_secondary_fixed_soft (yellow cream card)
static UIColor *SubInfoBg(void)              { return [UIColor colorWithRed:0.992 green:0.953 blue:0.863 alpha:1.0]; }
// #6E5E00 – substitution_secondary (info icon)
static UIColor *SubSecondary(void)           { return [UIColor colorWithRed:0.431 green:0.369 blue:0.000 alpha:1.0]; }
// #534600 – substitution_on_secondary_fixed_variant (info text)
static UIColor *SubOnSecondaryFixedVar(void) { return [UIColor colorWithRed:0.325 green:0.275 blue:0.000 alpha:1.0]; }
// Color que cambia según el modo claro/oscuro del sistema.
static UIColor *SubDynamic(UIColor *light, UIColor *dark) {
    if (@available(iOS 13.0, *)) {
        return [UIColor colorWithDynamicProvider:^UIColor *(UITraitCollection *traits) {
            return traits.userInterfaceStyle == UIUserInterfaceStyleDark ? dark : light;
        }];
    }
    return light;
}
// #004695 / blanco en modo oscuro – título de la pantalla sobre la superficie
static UIColor *SubTitle(void)               { return SubDynamic([UIColor colorWithRed:0.00 green:0.275 blue:0.584 alpha:1.0], [UIColor whiteColor]); }
// #4F4F4F / blanco en modo oscuro – substitution_on_surface (field text)
static UIColor *SubOnSurface(void)           { return SubDynamic([UIColor colorWithRed:0.310 green:0.310 blue:0.310 alpha:1.0], [UIColor whiteColor]); }
// #5F6062 / #DEDEDE en modo oscuro – substitution_on_surface_variant (labels/placeholder)
static UIColor *SubOnSurfaceVariant(void)    { return SubDynamic([UIColor colorWithRed:0.373 green:0.376 blue:0.384 alpha:1.0], [UIColor colorWithRed:0.871 green:0.871 blue:0.871 alpha:1.0]); }
// #838282 – substitution_outline (borders)
static UIColor *SubOutline(void)             { return [UIColor colorWithRed:0.514 green:0.510 blue:0.510 alpha:1.0]; }
// #00468B – substitution_on_primary_fixed_variant (subtitle in security card)
static UIColor *SubOnPrimaryFixedVar(void)   { return [UIColor colorWithRed:0.000 green:0.275 blue:0.545 alpha:1.0]; }

// -------------------------------------------------------
#pragma mark - Implementation
// -------------------------------------------------------

@implementation HolidaySubstitutionViewController

- (void)viewDidLoad {
    [super viewDidLoad];

    AppDelegate *appDel = (AppDelegate *)[UIApplication sharedApplication].delegate;
    appDel.delegateForNavigation = self;

    self.availableDepartments = @[];
    self.availableWorkers = @[];
    self.suppressSearch = NO;

    // Same background as all other manager holiday screens
    self.view.backgroundColor = [UIColor colorNamed:@"Background body"];

    [self buildHeader];
    [self buildScrollView];
    [self buildContent];

    // Worker suggestions table (overlay sobre self.view)
    self.workerSuggestionsTable = [[UITableView alloc] init];
    self.workerSuggestionsTable.delegate = self;
    self.workerSuggestionsTable.dataSource = self;
    self.workerSuggestionsTable.hidden = YES;
    self.workerSuggestionsTable.layer.cornerRadius = 8;
    self.workerSuggestionsTable.layer.borderWidth = 1;
    self.workerSuggestionsTable.layer.borderColor = SubOutline().CGColor;
    self.workerSuggestionsTable.layer.shadowColor = [UIColor blackColor].CGColor;
    self.workerSuggestionsTable.layer.shadowOpacity = 0.15;
    self.workerSuggestionsTable.layer.shadowOffset = CGSizeMake(0, 2);
    self.workerSuggestionsTable.layer.shadowRadius = 4;
    [self.view addSubview:self.workerSuggestionsTable];
    [self.view bringSubviewToFront:self.workerSuggestionsTable];

    [self loadDepartments];
}

- (void)viewDidLayoutSubviews {
    [super viewDidLayoutSubviews];
    self.saveButtonGradient.frame = self.saveButton.bounds;
}

// -------------------------------------------------------
#pragma mark - Header  (same as ManagerListViewController / HolidaySubstitutionViewController)
// -------------------------------------------------------

- (void)buildHeader {
    self.headerView = [[UIView alloc] init];
    self.headerView.backgroundColor = [UIColor colorNamed:@"Background body"];
    self.headerView.translatesAutoresizingMaskIntoConstraints = NO;
    [self.view addSubview:self.headerView];

    self.backButton = [UIButton buttonWithType:UIButtonTypeCustom];
    [self.backButton setImage:[UIImage imageNamed:@"wv_left_icon"] forState:UIControlStateNormal];
    [self.backButton addTarget:self action:@selector(backTapped) forControlEvents:UIControlEventTouchUpInside];
    self.backButton.translatesAutoresizingMaskIntoConstraints = NO;
    [self.headerView addSubview:self.backButton];

    self.navTitleLabel = [[UILabel alloc] init];
    self.navTitleLabel.text = @"Gestión de suplencias";
    self.navTitleLabel.textColor = [UIColor colorNamed:@"Labels"];
    self.navTitleLabel.font = [UIFont fontWithName:@"Circular-Medium" size:18]
        ?: [UIFont systemFontOfSize:18 weight:UIFontWeightMedium];
    self.navTitleLabel.translatesAutoresizingMaskIntoConstraints = NO;
    [self.headerView addSubview:self.navTitleLabel];

    UIView *separator = [[UIView alloc] init];
    separator.backgroundColor = [SubOutline() colorWithAlphaComponent:0.4];
    separator.translatesAutoresizingMaskIntoConstraints = NO;
    [self.headerView addSubview:separator];

    [NSLayoutConstraint activateConstraints:@[
        [self.headerView.topAnchor constraintEqualToAnchor:self.view.topAnchor],
        [self.headerView.leadingAnchor constraintEqualToAnchor:self.view.leadingAnchor],
        [self.headerView.trailingAnchor constraintEqualToAnchor:self.view.trailingAnchor],
        [self.headerView.heightAnchor constraintEqualToConstant:75],

        [self.backButton.leadingAnchor constraintEqualToAnchor:self.headerView.leadingAnchor constant:8],
        [self.backButton.bottomAnchor constraintEqualToAnchor:self.headerView.bottomAnchor constant:-2],
        [self.backButton.widthAnchor constraintEqualToConstant:46],
        [self.backButton.heightAnchor constraintEqualToConstant:46],

        [self.navTitleLabel.leadingAnchor constraintEqualToAnchor:self.backButton.trailingAnchor constant:3],
        [self.navTitleLabel.bottomAnchor constraintEqualToAnchor:self.headerView.bottomAnchor constant:-13],

        [separator.leadingAnchor constraintEqualToAnchor:self.headerView.leadingAnchor],
        [separator.trailingAnchor constraintEqualToAnchor:self.headerView.trailingAnchor],
        [separator.bottomAnchor constraintEqualToAnchor:self.headerView.bottomAnchor],
        [separator.heightAnchor constraintEqualToConstant:1],
    ]];
}

// -------------------------------------------------------
#pragma mark - Scroll View
// -------------------------------------------------------

- (void)buildScrollView {
    self.scrollView = [[UIScrollView alloc] init];
    self.scrollView.translatesAutoresizingMaskIntoConstraints = NO;
    self.scrollView.keyboardDismissMode = UIScrollViewKeyboardDismissModeOnDrag;
    self.scrollView.delegate = self;
    [self.view addSubview:self.scrollView];

    self.contentView = [[UIView alloc] init];
    self.contentView.translatesAutoresizingMaskIntoConstraints = NO;
    [self.scrollView addSubview:self.contentView];

    [NSLayoutConstraint activateConstraints:@[
        [self.scrollView.topAnchor constraintEqualToAnchor:self.headerView.bottomAnchor],
        [self.scrollView.leadingAnchor constraintEqualToAnchor:self.view.leadingAnchor],
        [self.scrollView.trailingAnchor constraintEqualToAnchor:self.view.trailingAnchor],
        [self.scrollView.bottomAnchor constraintEqualToAnchor:self.view.safeAreaLayoutGuide.bottomAnchor],

        [self.contentView.topAnchor constraintEqualToAnchor:self.scrollView.topAnchor],
        [self.contentView.leadingAnchor constraintEqualToAnchor:self.scrollView.leadingAnchor],
        [self.contentView.trailingAnchor constraintEqualToAnchor:self.scrollView.trailingAnchor],
        [self.contentView.bottomAnchor constraintEqualToAnchor:self.scrollView.bottomAnchor],
        [self.contentView.widthAnchor constraintEqualToAnchor:self.scrollView.widthAnchor],
    ]];
}

// -------------------------------------------------------
#pragma mark - Content
// -------------------------------------------------------

- (void)buildContent {
    UIView *cv = self.contentView;
    CGFloat side = 20.0;

    // Title: "Suplencias" – substitution_primary (#004695), blanco en modo oscuro
    UILabel *screenTitle = [[UILabel alloc] init];
    screenTitle.text = @"Suplencias";
    screenTitle.textColor = SubTitle();
    screenTitle.font = [UIFont fontWithName:@"Circular-Bold" size:26]
        ?: [UIFont systemFontOfSize:26 weight:UIFontWeightBold];
    screenTitle.translatesAutoresizingMaskIntoConstraints = NO;
    [cv addSubview:screenTitle];

    // Subtitle – on_surface_variant (#5F6062)
    UILabel *subtitle = [[UILabel alloc] init];
    subtitle.text = @"Asigna permisos para una suplencia temporal";
    subtitle.textColor = SubOnSurfaceVariant();
    subtitle.font = [UIFont fontWithName:@"Circular-Book" size:14]
        ?: [UIFont systemFontOfSize:14];
    subtitle.numberOfLines = 0;
    subtitle.translatesAutoresizingMaskIntoConstraints = NO;
    [cv addSubview:subtitle];

    UIView *formCard = [self buildFormCard];
    [cv addSubview:formCard];

    UIView *infoCard = [self buildInfoCard];
    [cv addSubview:infoCard];

    [NSLayoutConstraint activateConstraints:@[
        [screenTitle.topAnchor constraintEqualToAnchor:cv.topAnchor constant:20],
        [screenTitle.leadingAnchor constraintEqualToAnchor:cv.leadingAnchor constant:side],
        [screenTitle.trailingAnchor constraintEqualToAnchor:cv.trailingAnchor constant:-side],

        [subtitle.topAnchor constraintEqualToAnchor:screenTitle.bottomAnchor constant:8],
        [subtitle.leadingAnchor constraintEqualToAnchor:cv.leadingAnchor constant:side],
        [subtitle.trailingAnchor constraintEqualToAnchor:cv.trailingAnchor constant:-side],

        [formCard.topAnchor constraintEqualToAnchor:subtitle.bottomAnchor constant:24],
        [formCard.leadingAnchor constraintEqualToAnchor:cv.leadingAnchor constant:side],
        [formCard.trailingAnchor constraintEqualToAnchor:cv.trailingAnchor constant:-side],

        [infoCard.topAnchor constraintEqualToAnchor:formCard.bottomAnchor constant:24],
        [infoCard.leadingAnchor constraintEqualToAnchor:cv.leadingAnchor constant:side],
        [infoCard.trailingAnchor constraintEqualToAnchor:cv.trailingAnchor constant:-side],
        [infoCard.bottomAnchor constraintEqualToAnchor:cv.bottomAnchor constant:-24],
    ]];
}

// -------------------------------------------------------
#pragma mark - Form Card
// -------------------------------------------------------

- (UIView *)buildFormCard {
    UIView *card = [[UIView alloc] init];
    // substitution_surface = #FFFFFF
    card.backgroundColor = [UIColor colorNamed:@"Background body"];
    card.layer.cornerRadius = 16;
    card.layer.shadowColor = [UIColor blackColor].CGColor;
    card.layer.shadowOpacity = 0.08;
    card.layer.shadowOffset = CGSizeMake(0, 2);
    card.layer.shadowRadius = 8;
    card.translatesAutoresizingMaskIntoConstraints = NO;

    CGFloat p = 24.0;

    UILabel *l1 = [self sectionLabel:@"EQUIPOS"];
    UIView  *c1 = [self inputContainerWithArrow];
    self.teamField = [self tfFrom:c1];
    self.teamField.placeholder = @"Selecciona equipo comercial";
    self.teamField.inputView = [[UIView alloc] initWithFrame:CGRectZero];
    self.teamField.inputAccessoryView = nil;
    self.teamField.delegate = self;
    for (UIGestureRecognizer *gr in c1.gestureRecognizers) { [c1 removeGestureRecognizer:gr]; }
    UITapGestureRecognizer *teamTap = [[UITapGestureRecognizer alloc] initWithTarget:self action:@selector(showTeamPicker)];
    [c1 addGestureRecognizer:teamTap];
    [card addSubview:l1]; [card addSubview:c1];

    UILabel *l2 = [self sectionLabel:@"NÚMERO DE EMPLEADO"];
    UIView  *c2 = [self inputContainer];
    self.employeeNumberField = [self tfFrom:c2];
    self.employeeNumberField.placeholder = @"Auto-completado al seleccionar colaborador";
    self.employeeNumberField.inputView = [[UIView alloc] initWithFrame:CGRectZero];
    self.employeeNumberField.inputAccessoryView = nil;
    self.employeeNumberField.delegate = self;
    [card addSubview:l2]; [card addSubview:c2];

    UILabel *l3 = [self sectionLabel:@"NOMBRE"];
    UIView  *c3 = [self inputContainer];
    self.nameContainerView = c3;
    self.nameField = [self tfFrom:c3];
    self.nameField.placeholder = @"Ingresa nombre completo";
    self.nameField.inputAccessoryView = [self toolbar];
    self.nameField.delegate = self;
    [self.nameField addTarget:self action:@selector(nameFieldChanged:) forControlEvents:UIControlEventEditingChanged];
    [card addSubview:l3]; [card addSubview:c3];

    UILabel *l4 = [self sectionLabel:@"PUESTO"];
    UIView  *c4 = [self inputContainer];
    self.positionField = [self tfFrom:c4];
    self.positionField.placeholder = @"Auto-completado al seleccionar colaborador";
    self.positionField.inputView = [[UIView alloc] initWithFrame:CGRectZero];
    self.positionField.inputAccessoryView = nil;
    self.positionField.delegate = self;
    [card addSubview:l4]; [card addSubview:c4];

    UILabel *l5 = [self sectionLabel:@"TIEMPO"];
    UIView  *c5 = [self inputContainerWithCalendar];
    self.dateField = [self tfFrom:c5];
    self.dateField.placeholder = @"Selecciona una fecha";
    self.dateField.inputView = [self buildDatePicker];
    self.dateField.inputAccessoryView = [self toolbar];
    self.dateField.delegate = self;
    [card addSubview:l5]; [card addSubview:c5];

    UIView *secCard = [self buildSecurityCard];
    [card addSubview:secCard];

    // Save button with gradient (substitution_primary → substitution_primary_container)
    self.saveButton = [UIButton buttonWithType:UIButtonTypeCustom];
    self.saveButton.layer.cornerRadius = 28;
    self.saveButton.clipsToBounds = YES;
    [self.saveButton addTarget:self action:@selector(saveTapped) forControlEvents:UIControlEventTouchUpInside];
    self.saveButton.translatesAutoresizingMaskIntoConstraints = NO;

    // Icon + label laid out via UIStackView so they render on all iOS versions
    UIImageView *btnIconView = [[UIImageView alloc] init];
    if (@available(iOS 13, *)) {
        UIImageSymbolConfiguration *cfg = [UIImageSymbolConfiguration configurationWithPointSize:18
                                                                                          weight:UIImageSymbolWeightMedium];
        btnIconView.image = [[UIImage systemImageNamed:@"checkmark.circle.fill"
                                      withConfiguration:cfg]
                             imageWithTintColor:[UIColor whiteColor]
                             renderingMode:UIImageRenderingModeAlwaysOriginal];
    }
    btnIconView.contentMode = UIViewContentModeScaleAspectFit;

    UILabel *btnTitleLabel = [[UILabel alloc] init];
    btnTitleLabel.text = @"Guardar suplencia";
    btnTitleLabel.textColor = [UIColor whiteColor];
    btnTitleLabel.font = [UIFont fontWithName:@"Circular-Medium" size:16]
        ?: [UIFont systemFontOfSize:16 weight:UIFontWeightMedium];

    UIStackView *btnStack = [[UIStackView alloc] initWithArrangedSubviews:@[btnIconView, btnTitleLabel]];
    btnStack.axis = UILayoutConstraintAxisHorizontal;
    btnStack.spacing = 10;
    btnStack.alignment = UIStackViewAlignmentCenter;
    btnStack.userInteractionEnabled = NO;
    btnStack.translatesAutoresizingMaskIntoConstraints = NO;
    [self.saveButton addSubview:btnStack];
    [NSLayoutConstraint activateConstraints:@[
        [btnStack.centerXAnchor constraintEqualToAnchor:self.saveButton.centerXAnchor],
        [btnStack.centerYAnchor constraintEqualToAnchor:self.saveButton.centerYAnchor],
        [btnIconView.widthAnchor constraintEqualToConstant:20],
        [btnIconView.heightAnchor constraintEqualToConstant:20],
    ]];

    // Gradient layer  (angle 315° → diagonal bottom-left to top-right)
    CAGradientLayer *grad = [CAGradientLayer layer];
    grad.colors = @[
        (id)SubPrimary().CGColor,
        (id)SubPrimaryContainer().CGColor
    ];
    grad.startPoint = CGPointMake(1.0, 1.0);
    grad.endPoint   = CGPointMake(0.0, 0.0);
    self.saveButtonGradient = grad;
    [self.saveButton.layer insertSublayer:grad atIndex:0];

    [card addSubview:self.saveButton];

    // ---- Active substitution actions (hidden until a current substitution loads) ----
    self.activeSubstitutionActionsView = [[UIView alloc] init];
    self.activeSubstitutionActionsView.translatesAutoresizingMaskIntoConstraints = NO;
    self.activeSubstitutionActionsView.hidden = YES;
    [card addSubview:self.activeSubstitutionActionsView];

    // "Eliminar permisos" — red
    self.deletePermissionsButton = [UIButton buttonWithType:UIButtonTypeCustom];
    self.deletePermissionsButton.layer.cornerRadius = 28;
    self.deletePermissionsButton.clipsToBounds = YES;
    self.deletePermissionsButton.backgroundColor = [UIColor colorWithRed:0.82 green:0.10 blue:0.10 alpha:1];
    [self.deletePermissionsButton addTarget:self action:@selector(confirmDeleteCurrentSubstitution) forControlEvents:UIControlEventTouchUpInside];
    self.deletePermissionsButton.translatesAutoresizingMaskIntoConstraints = NO;
    if (@available(iOS 13, *)) {
        UIImageSymbolConfiguration *cfg = [UIImageSymbolConfiguration configurationWithPointSize:15 weight:UIImageSymbolWeightMedium];
        UIImage *trashIcon = [[UIImage systemImageNamed:@"trash.fill" withConfiguration:cfg]
                              imageWithTintColor:[UIColor whiteColor] renderingMode:UIImageRenderingModeAlwaysOriginal];
        [self.deletePermissionsButton setImage:trashIcon forState:UIControlStateNormal];
    }
    [self.deletePermissionsButton setTitle:@"  Eliminar permisos" forState:UIControlStateNormal];
    self.deletePermissionsButton.titleLabel.font = [UIFont fontWithName:@"Circular-Medium" size:14]
        ?: [UIFont systemFontOfSize:14 weight:UIFontWeightMedium];
    [self.activeSubstitutionActionsView addSubview:self.deletePermissionsButton];

    // "Actualizar expiración" — primary blue gradient
    self.updateExpirationButton = [UIButton buttonWithType:UIButtonTypeCustom];
    self.updateExpirationButton.layer.cornerRadius = 28;
    self.updateExpirationButton.clipsToBounds = YES;
    self.updateExpirationButton.backgroundColor = SubPrimary();
    [self.updateExpirationButton addTarget:self action:@selector(confirmUpdateCurrentSubstitutionExpiration) forControlEvents:UIControlEventTouchUpInside];
    self.updateExpirationButton.translatesAutoresizingMaskIntoConstraints = NO;
    if (@available(iOS 13, *)) {
        UIImageSymbolConfiguration *cfg = [UIImageSymbolConfiguration configurationWithPointSize:15 weight:UIImageSymbolWeightMedium];
        UIImage *calIcon = [[UIImage systemImageNamed:@"calendar.badge.clock" withConfiguration:cfg]
                            imageWithTintColor:[UIColor whiteColor] renderingMode:UIImageRenderingModeAlwaysOriginal];
        [self.updateExpirationButton setImage:calIcon forState:UIControlStateNormal];
    }
    [self.updateExpirationButton setTitle:@"  Actualizar expiración" forState:UIControlStateNormal];
    self.updateExpirationButton.titleLabel.font = [UIFont fontWithName:@"Circular-Medium" size:14]
        ?: [UIFont systemFontOfSize:14 weight:UIFontWeightMedium];
    [self.activeSubstitutionActionsView addSubview:self.updateExpirationButton];

    // Botones apilados verticalmente: Actualizar (azul, primario) arriba; Eliminar (rojo, destructivo) abajo
    [NSLayoutConstraint activateConstraints:@[
        // Actualizar expiración (top)
        [self.updateExpirationButton.leadingAnchor constraintEqualToAnchor:self.activeSubstitutionActionsView.leadingAnchor],
        [self.updateExpirationButton.trailingAnchor constraintEqualToAnchor:self.activeSubstitutionActionsView.trailingAnchor],
        [self.updateExpirationButton.topAnchor constraintEqualToAnchor:self.activeSubstitutionActionsView.topAnchor],
        [self.updateExpirationButton.heightAnchor constraintEqualToConstant:56],

        // Eliminar permisos (bottom)
        [self.deletePermissionsButton.leadingAnchor constraintEqualToAnchor:self.activeSubstitutionActionsView.leadingAnchor],
        [self.deletePermissionsButton.trailingAnchor constraintEqualToAnchor:self.activeSubstitutionActionsView.trailingAnchor],
        [self.deletePermissionsButton.topAnchor constraintEqualToAnchor:self.updateExpirationButton.bottomAnchor constant:12],
        [self.deletePermissionsButton.bottomAnchor constraintEqualToAnchor:self.activeSubstitutionActionsView.bottomAnchor],
        [self.deletePermissionsButton.heightAnchor constraintEqualToConstant:56],
    ]];

    // ---- Layout ----
    NSArray *items = @[l1, c1, l3, c3, l2, c2, l4, c4, l5, c5, secCard, self.saveButton];
    UIView *prev = nil;
    for (UIView *v in items) {
        [NSLayoutConstraint activateConstraints:@[
            [v.leadingAnchor constraintEqualToAnchor:card.leadingAnchor constant:p],
            [v.trailingAnchor constraintEqualToAnchor:card.trailingAnchor constant:-p],
        ]];
        CGFloat top = (prev == nil) ? p : [self isLabel:v] ? 24 : 8;
        NSLayoutConstraint *topC = (prev == nil)
            ? [v.topAnchor constraintEqualToAnchor:card.topAnchor constant:p]
            : [v.topAnchor constraintEqualToAnchor:prev.bottomAnchor constant:top];
        topC.active = YES;
        prev = v;
    }

    // Fixed heights for input containers and buttons
    for (UIView *v in @[c1, c2, c3, c4, c5]) {
        [v.heightAnchor constraintEqualToConstant:56].active = YES;
    }
    [self.saveButton.heightAnchor constraintEqualToConstant:56].active = YES;
    self.saveButtonBottomToCard = [self.saveButton.bottomAnchor constraintEqualToAnchor:card.bottomAnchor constant:-p];
    self.saveButtonBottomToCard.active = YES;

    // activeSubstitutionActionsView: top alineado con saveButton, bottom al card (cuando esté activo)
    self.actionsViewBottomToCard = [self.activeSubstitutionActionsView.bottomAnchor constraintEqualToAnchor:card.bottomAnchor constant:-p];
    self.actionsViewBottomToCard.active = NO;
    [NSLayoutConstraint activateConstraints:@[
        [self.activeSubstitutionActionsView.leadingAnchor constraintEqualToAnchor:self.saveButton.leadingAnchor],
        [self.activeSubstitutionActionsView.trailingAnchor constraintEqualToAnchor:self.saveButton.trailingAnchor],
        [self.activeSubstitutionActionsView.topAnchor constraintEqualToAnchor:self.saveButton.topAnchor],
        // sin height fijo: los botones internos definen la altura (124 = 56 + 12 + 56)
    ]];

    return card;
}

- (BOOL)isLabel:(UIView *)v { return [v isKindOfClass:[UILabel class]]; }

// -------------------------------------------------------
#pragma mark - Security Card  (DAFFDF green)
// -------------------------------------------------------

- (UIView *)buildSecurityCard {
    UIView *card = [[UIView alloc] init];
    card.backgroundColor = SubSecurityBg();       // #DAFFDF
    card.layer.cornerRadius = 12;
    card.translatesAutoresizingMaskIntoConstraints = NO;

    // Lock icon container – substitution_primary_fixed (#D6E3FF), cornerRadius 12
    UIView *iconBg = [[UIView alloc] init];
    iconBg.backgroundColor = SubPrimaryFixed();
    iconBg.layer.cornerRadius = 12;
    iconBg.translatesAutoresizingMaskIntoConstraints = NO;
    [card addSubview:iconBg];

    UIImageView *lockIcon = [[UIImageView alloc] init];
    if (@available(iOS 13, *)) {
        lockIcon.image = [UIImage systemImageNamed:@"lock.fill"];
    }
    lockIcon.tintColor = SubPrimary();            // #004695
    lockIcon.contentMode = UIViewContentModeScaleAspectFit;
    lockIcon.translatesAutoresizingMaskIntoConstraints = NO;
    [iconBg addSubview:lockIcon];

    UILabel *confTitle = [[UILabel alloc] init];
    confTitle.text = @"Información confidencial";
    confTitle.textColor = SubPrimary();            // #004695
    confTitle.font = [UIFont fontWithName:@"Circular-Bold" size:14]
        ?: [UIFont systemFontOfSize:14 weight:UIFontWeightBold];
    confTitle.translatesAutoresizingMaskIntoConstraints = NO;
    [card addSubview:confTitle];

    UILabel *confSub = [[UILabel alloc] init];
    confSub.text = @"RESTRINGIR ACCESO TOTAL";
    confSub.textColor = SubOnPrimaryFixedVar();    // #00468B
    confSub.font = [UIFont fontWithName:@"Circular-Book" size:10]
        ?: [UIFont systemFontOfSize:10];
    confSub.translatesAutoresizingMaskIntoConstraints = NO;
    [card addSubview:confSub];

    self.confidentialSwitch = [[UISwitch alloc] init];
    self.confidentialSwitch.onTintColor = SubPrimary();
    self.confidentialSwitch.translatesAutoresizingMaskIntoConstraints = NO;
    [card addSubview:self.confidentialSwitch];

    [NSLayoutConstraint activateConstraints:@[
        [card.topAnchor constraintEqualToAnchor:iconBg.topAnchor constant:-14],
        [card.bottomAnchor constraintEqualToAnchor:iconBg.bottomAnchor constant:14],

        [iconBg.leadingAnchor constraintEqualToAnchor:card.leadingAnchor constant:16],
        [iconBg.centerYAnchor constraintEqualToAnchor:card.centerYAnchor],
        [iconBg.widthAnchor constraintEqualToConstant:40],
        [iconBg.heightAnchor constraintEqualToConstant:40],

        [lockIcon.centerXAnchor constraintEqualToAnchor:iconBg.centerXAnchor],
        [lockIcon.centerYAnchor constraintEqualToAnchor:iconBg.centerYAnchor],
        [lockIcon.widthAnchor constraintEqualToConstant:20],
        [lockIcon.heightAnchor constraintEqualToConstant:20],

        [confTitle.leadingAnchor constraintEqualToAnchor:iconBg.trailingAnchor constant:12],
        [confTitle.bottomAnchor constraintEqualToAnchor:card.centerYAnchor constant:-1],

        [confSub.leadingAnchor constraintEqualToAnchor:confTitle.leadingAnchor],
        [confSub.topAnchor constraintEqualToAnchor:card.centerYAnchor constant:3],

        [self.confidentialSwitch.trailingAnchor constraintEqualToAnchor:card.trailingAnchor constant:-16],
        [self.confidentialSwitch.centerYAnchor constraintEqualToAnchor:card.centerYAnchor],
        [self.confidentialSwitch.leadingAnchor constraintGreaterThanOrEqualToAnchor:confTitle.trailingAnchor constant:8],
    ]];

    return card;
}

// -------------------------------------------------------
#pragma mark - Info Card  (FDF3DC yellow-cream)
// -------------------------------------------------------

- (UIView *)buildInfoCard {
    UIView *card = [[UIView alloc] init];
    card.backgroundColor = SubInfoBg();           // #FDF3DC
    card.layer.cornerRadius = 16;
    card.translatesAutoresizingMaskIntoConstraints = NO;

    UIImageView *infoIcon = [[UIImageView alloc] init];
    if (@available(iOS 13, *)) {
        infoIcon.image = [UIImage systemImageNamed:@"info.circle.fill"];
    }
    infoIcon.tintColor = SubSecondary();          // #6E5E00
    infoIcon.contentMode = UIViewContentModeScaleAspectFit;
    infoIcon.translatesAutoresizingMaskIntoConstraints = NO;
    [card addSubview:infoIcon];

    UILabel *text = [[UILabel alloc] init];
    text.text = @"La suplencia se activará inmediatamente después de la confirmación y expirará automáticamente en la fecha seleccionada.";
    text.textColor = SubOnSecondaryFixedVar();    // #534600
    text.font = [UIFont fontWithName:@"Circular-Book" size:14]
        ?: [UIFont systemFontOfSize:14];
    text.numberOfLines = 0;
    text.translatesAutoresizingMaskIntoConstraints = NO;
    [card addSubview:text];

    [NSLayoutConstraint activateConstraints:@[
        [infoIcon.leadingAnchor constraintEqualToAnchor:card.leadingAnchor constant:20],
        [infoIcon.topAnchor constraintEqualToAnchor:card.topAnchor constant:18],
        [infoIcon.widthAnchor constraintEqualToConstant:24],
        [infoIcon.heightAnchor constraintEqualToConstant:24],

        [text.leadingAnchor constraintEqualToAnchor:infoIcon.trailingAnchor constant:16],
        [text.trailingAnchor constraintEqualToAnchor:card.trailingAnchor constant:-20],
        [text.topAnchor constraintEqualToAnchor:card.topAnchor constant:18],
        [text.bottomAnchor constraintEqualToAnchor:card.bottomAnchor constant:-18],
    ]];

    return card;
}

// -------------------------------------------------------
#pragma mark - Input Field Builders
// -------------------------------------------------------

- (UILabel *)sectionLabel:(NSString *)text {
    UILabel *l = [[UILabel alloc] init];
    l.text = text;
    l.textColor = SubOnSurfaceVariant();          // #5F6062
    l.font = [UIFont fontWithName:@"Circular-Bold" size:12]
        ?: [UIFont systemFontOfSize:12 weight:UIFontWeightBold];
    l.translatesAutoresizingMaskIntoConstraints = NO;
    return l;
}

- (UIView *)inputContainer {
    UIView *v = [self baseContainer];
    UITextField *tf = [self baseTextField];
    [v addSubview:tf];
    [NSLayoutConstraint activateConstraints:@[
        [tf.leadingAnchor constraintEqualToAnchor:v.leadingAnchor constant:18],
        [tf.trailingAnchor constraintEqualToAnchor:v.trailingAnchor constant:-18],
        [tf.centerYAnchor constraintEqualToAnchor:v.centerYAnchor],
    ]];
    return v;
}

- (UIView *)inputContainerWithArrow {
    UIView *v = [self baseContainer];
    UITextField *tf = [self baseTextField];
    [v addSubview:tf];

    UIImageView *arrow = [[UIImageView alloc] init];
    if (@available(iOS 13, *)) arrow.image = [UIImage systemImageNamed:@"chevron.down"];
    arrow.tintColor = SubOnSurfaceVariant();
    arrow.contentMode = UIViewContentModeScaleAspectFit;
    arrow.translatesAutoresizingMaskIntoConstraints = NO;
    [v addSubview:arrow];

    [NSLayoutConstraint activateConstraints:@[
        [tf.leadingAnchor constraintEqualToAnchor:v.leadingAnchor constant:18],
        [tf.trailingAnchor constraintEqualToAnchor:arrow.leadingAnchor constant:-8],
        [tf.centerYAnchor constraintEqualToAnchor:v.centerYAnchor],
        [arrow.trailingAnchor constraintEqualToAnchor:v.trailingAnchor constant:-16],
        [arrow.centerYAnchor constraintEqualToAnchor:v.centerYAnchor],
        [arrow.widthAnchor constraintEqualToConstant:20],
        [arrow.heightAnchor constraintEqualToConstant:20],
    ]];
    UITapGestureRecognizer *tap = [[UITapGestureRecognizer alloc] initWithTarget:tf action:@selector(becomeFirstResponder)];
    [v addGestureRecognizer:tap];
    return v;
}

- (UIView *)inputContainerWithCalendar {
    UIView *v = [self baseContainer];
    UITextField *tf = [self baseTextField];
    [v addSubview:tf];

    UIImageView *cal = [[UIImageView alloc] init];
    if (@available(iOS 13, *)) cal.image = [UIImage systemImageNamed:@"calendar"];
    cal.tintColor = SubOnSurfaceVariant();
    cal.contentMode = UIViewContentModeScaleAspectFit;
    cal.translatesAutoresizingMaskIntoConstraints = NO;
    [v addSubview:cal];

    [NSLayoutConstraint activateConstraints:@[
        [tf.leadingAnchor constraintEqualToAnchor:v.leadingAnchor constant:18],
        [tf.trailingAnchor constraintEqualToAnchor:cal.leadingAnchor constant:-8],
        [tf.centerYAnchor constraintEqualToAnchor:v.centerYAnchor],
        [cal.trailingAnchor constraintEqualToAnchor:v.trailingAnchor constant:-16],
        [cal.centerYAnchor constraintEqualToAnchor:v.centerYAnchor],
        [cal.widthAnchor constraintEqualToConstant:22],
        [cal.heightAnchor constraintEqualToConstant:22],
    ]];
    UITapGestureRecognizer *tap = [[UITapGestureRecognizer alloc] initWithTarget:tf action:@selector(becomeFirstResponder)];
    [v addGestureRecognizer:tap];
    return v;
}

- (UIView *)baseContainer {
    UIView *v = [[UIView alloc] init];
    v.backgroundColor = [UIColor colorNamed:@"Background body"];
    v.layer.cornerRadius = 10;
    v.layer.borderWidth  = 1;
    v.layer.borderColor  = SubOutline().CGColor;  // #838282
    v.translatesAutoresizingMaskIntoConstraints = NO;
    return v;
}

- (UITextField *)baseTextField {
    UITextField *tf = [[UITextField alloc] init];
    tf.font = [UIFont fontWithName:@"Circular-Book" size:14] ?: [UIFont systemFontOfSize:14];
    tf.textColor = SubOnSurface();                // #4F4F4F
    tf.translatesAutoresizingMaskIntoConstraints = NO;
    // Placeholder color via attributed string is set after placeholder text is assigned outside
    return tf;
}

- (UITextField *)tfFrom:(UIView *)container {
    for (UIView *sub in container.subviews) {
        if ([sub isKindOfClass:[UITextField class]]) return (UITextField *)sub;
    }
    return nil;
}

// -------------------------------------------------------
#pragma mark - Pickers & Toolbar
// -------------------------------------------------------

- (UIView *)buildDatePicker {
    self.datePicker = [[UIDatePicker alloc] init];
    self.datePicker.datePickerMode = UIDatePickerModeDate;
    self.datePicker.locale = [NSLocale localeWithLocaleIdentifier:@"es_MX"];
    if (@available(iOS 13.4, *)) self.datePicker.preferredDatePickerStyle = UIDatePickerStyleWheels;
    [self.datePicker addTarget:self action:@selector(dateChanged:) forControlEvents:UIControlEventValueChanged];
    return self.datePicker;
}

- (UIToolbar *)toolbar {
    UIToolbar *bar = [[UIToolbar alloc] initWithFrame:CGRectMake(0, 0, self.view.frame.size.width, 44)];
    UIBarButtonItem *flex = [[UIBarButtonItem alloc] initWithBarButtonSystemItem:UIBarButtonSystemItemFlexibleSpace target:nil action:nil];
    UIBarButtonItem *done = [[UIBarButtonItem alloc] initWithTitle:@"Listo"
        style:UIBarButtonItemStyleDone target:self action:@selector(dismissKeyboard)];
    done.tintColor = SubPrimary();
    bar.items = @[flex, done];
    return bar;
}

// -------------------------------------------------------
#pragma mark - Team Picker (Action Sheet)
// -------------------------------------------------------

- (void)showTeamPicker {
    if (self.availableDepartments.count == 0) return;
    UIAlertController *sheet = [UIAlertController alertControllerWithTitle:@"Selecciona equipo"
                                                                   message:nil
                                                            preferredStyle:UIAlertControllerStyleActionSheet];
    for (NSDictionary *dept in self.availableDepartments) {
        NSString *name = dept[@"name"];
        NSString *deptId = dept[@"id"];
        [sheet addAction:[UIAlertAction actionWithTitle:name style:UIAlertActionStyleDefault handler:^(UIAlertAction *a) {
            self.teamField.text = name;
            self.selectedDepartmentId = deptId;
            [self clearWorkerSelection];
        }]];
    }
    [sheet addAction:[UIAlertAction actionWithTitle:@"Cancelar" style:UIAlertActionStyleCancel handler:nil]];
    sheet.popoverPresentationController.sourceView = self.teamField.superview;
    sheet.popoverPresentationController.sourceRect = self.teamField.superview.bounds;
    [self presentViewController:sheet animated:YES completion:nil];
}

// -------------------------------------------------------
#pragma mark - Date Picker
// -------------------------------------------------------

- (void)dateChanged:(UIDatePicker *)dp {
    self.selectedDate    = dp.date;
    self.hasSelectedDate = YES;
    NSDateFormatter *fmt = [[NSDateFormatter alloc] init];
    fmt.dateFormat = @"dd/MM/yyyy";
    fmt.locale     = [NSLocale localeWithLocaleIdentifier:@"es_MX"];
    self.dateField.text = [fmt stringFromDate:dp.date];
}

// -------------------------------------------------------
#pragma mark - Actions
// -------------------------------------------------------

- (void)backTapped       { [self.navigationController popViewControllerAnimated:YES]; }
- (void)dismissKeyboard {
    if ([self.dateField isFirstResponder] && self.dateField.text.length == 0) {
        [self dateChanged:self.datePicker];
    }
    [self hideWorkerSuggestions];
    [self.view endEditing:YES];
}

- (void)saveTapped {
    if (![self validateForm]) return;
    [self dismissKeyboard];

    // Build date strings
    NSDateFormatter *apiFmt = [[NSDateFormatter alloc] init];
    apiFmt.dateFormat = @"yyyy-MM-dd";
    apiFmt.locale     = [NSLocale localeWithLocaleIdentifier:@"en_US_POSIX"];
    NSString *fechaAlta = [apiFmt stringFromDate:[NSDate date]];
    NSString *fechaFin  = [apiFmt stringFromDate:self.selectedDate];

    YBHud *hud = [[YBHud alloc] initWithHudType:DGActivityIndicatorAnimationTypeBallSpinFadeLoader andText:@"Guardando..."];
    [hud showInView:self.view];

    [ManagerHolidaysWS saveSubstitution:self.employeeNumberField.text
                               personId:self.selectedWorkerPersonId ?: @""
                          nombrePersona:self.nameField.text
                              fechaAlta:fechaAlta
                               fechaFin:fechaFin
                    assignmentIdGerente:[self holidayManagerAssignmentId]
                        personIdGerente:[self holidayManagerPersonId]
                                 puesto:self.positionField.text ?: @""
                           successBlock:^(id response) {
        dispatch_async(dispatch_get_main_queue(), ^{
            [hud dismiss];
            UIAlertController *alert = [UIAlertController alertControllerWithTitle:@"Éxito"
                message:@"Suplencia guardada correctamente" preferredStyle:UIAlertControllerStyleAlert];
            [alert addAction:[UIAlertAction actionWithTitle:@"Aceptar" style:UIAlertActionStyleDefault
                handler:^(UIAlertAction *a) {
                    [self clearForm];
                    [self.navigationController popViewControllerAnimated:YES];
                }]];
            [self presentViewController:alert animated:YES completion:nil];
        });
    } errorBlock:^(id response) {
        dispatch_async(dispatch_get_main_queue(), ^{
            [hud dismiss];
            NSString *errorMsg = @"Ocurrió un error al guardar la suplencia";
            NSHTTPURLResponse *httpResponse = [response isKindOfClass:[NSError class]] ? [(NSError *)response userInfo][AFNetworkingOperationFailingURLResponseErrorKey] : nil;
            if ([httpResponse isKindOfClass:[NSHTTPURLResponse class]] && httpResponse.statusCode == 409) {
                // La API responde 409 cuando la persona ya es suplente activo de este gerente.
                errorMsg = @"Este colaborador ya es tu suplente activo.";
            } else if ([Utils extractVacationsErrorMessage:response].length > 0) {
                errorMsg = [Utils extractVacationsErrorMessage:response];
            } else if ([response isKindOfClass:[NSDictionary class]]) {
                NSString *code = [NSString stringWithFormat:@"%@", response[@"statusCode"] ?: response[@"code"] ?: @""];
                if (code.length > 0) errorMsg = [NSString stringWithFormat:@"Error %@. Intenta de nuevo.", code];
            } else if ([response isKindOfClass:[NSError class]]) {
                errorMsg = [(NSError *)response localizedDescription] ?: errorMsg;
            }
            UIAlertController *alert = [UIAlertController alertControllerWithTitle:@"Error"
                message:errorMsg preferredStyle:UIAlertControllerStyleAlert];
            [alert addAction:[UIAlertAction actionWithTitle:@"Aceptar" style:UIAlertActionStyleDefault handler:nil]];
            [self presentViewController:alert animated:YES completion:nil];
        });
    }];
}

// Con un solo departamento se preselecciona ese; con varios, "TODOS LOS DEPARTAMENTOS" (id -1) para
// poder buscar por nombre sin escoger un centro (igual que Android).
- (void)applyDefaultDepartment {
    NSDictionary *defaultDepartment = nil;
    if (self.availableDepartments.count == 1) {
        defaultDepartment = self.availableDepartments[0];
    } else {
        for (NSDictionary *dept in self.availableDepartments) {
            if ([dept[@"id"] isEqualToString:@"-1"]) { defaultDepartment = dept; break; }
        }
    }
    if (!defaultDepartment) return;
    self.selectedDepartmentId = defaultDepartment[@"id"];
    self.teamField.text = defaultDepartment[@"name"];
}

- (BOOL)validateForm {
    if (self.selectedDepartmentId.length == 0)     { [self highlightField:self.teamField           msg:@"Selecciona un equipo"]; return NO; }
    if (self.nameField.text.length == 0)           { [self highlightField:self.nameField           msg:@"Ingresa el nombre"]; return NO; }
    if (self.employeeNumberField.text.length == 0) { [self highlightField:self.employeeNumberField msg:@"Selecciona al colaborador de la lista de resultados"]; return NO; }
    if (self.positionField.text.length == 0)       { [self highlightField:self.positionField       msg:@"Ingresa el puesto"]; return NO; }
    if (self.dateField.text.length == 0)           { [self highlightField:self.dateField           msg:@"Selecciona la fecha"]; return NO; }
    return YES;
}

- (void)highlightField:(UITextField *)field msg:(NSString *)msg {
    [field becomeFirstResponder];
    UIColor *red = [UIColor colorNamed:@"Error_Red"] ?: [UIColor systemRedColor];
    UIView *container = field.superview;
    container.layer.borderColor = red.CGColor;

    UILabel *errLbl = [[UILabel alloc] init];
    errLbl.text      = msg;
    errLbl.textColor = red;
    errLbl.font      = [UIFont systemFontOfSize:12];
    errLbl.tag       = 9999;
    errLbl.translatesAutoresizingMaskIntoConstraints = NO;
    UIView *card = container.superview;
    [[card viewWithTag:9999] removeFromSuperview];
    [card addSubview:errLbl];
    [NSLayoutConstraint activateConstraints:@[
        [errLbl.topAnchor constraintEqualToAnchor:container.bottomAnchor constant:4],
        [errLbl.leadingAnchor constraintEqualToAnchor:container.leadingAnchor constant:4],
    ]];
    dispatch_after(dispatch_time(DISPATCH_TIME_NOW, (int64_t)(3.0 * NSEC_PER_SEC)), dispatch_get_main_queue(), ^{
        [errLbl removeFromSuperview];
        container.layer.borderColor = SubOutline().CGColor;
    });
}

- (void)clearForm {
    self.teamField.text        = @"";
    self.selectedDepartmentId  = nil;
    [self applyDefaultDepartment];
    self.positionField.text    = @"";
    self.dateField.text        = @"";
    self.confidentialSwitch.on = NO;
    self.hasSelectedDate       = NO;
    self.selectedDate          = nil;
    self.currentSubstitution   = nil;
    [self clearWorkerSelection];
    [self.searchTimer invalidate];
    [self updateActionButtons];
    [self updateFormLockState:NO];
}

// -------------------------------------------------------
#pragma mark - UITextFieldDelegate
// -------------------------------------------------------

- (BOOL)textField:(UITextField *)textField shouldChangeCharactersInRange:(NSRange)range replacementString:(NSString *)string {
    // Equipos, Tiempo, número de empleado y puesto: solo lectura / auto-completado
    if (textField == self.teamField || textField == self.dateField ||
        textField == self.employeeNumberField || textField == self.positionField) return NO;
    return YES;
}

// -------------------------------------------------------
#pragma mark - Departments
// -------------------------------------------------------

- (void)loadDepartments {
    [ManagerHolidaysWS getDepartmentsWithPersonId:[self holidayManagerPersonId]
                                     assignmentId:[self holidayManagerAssignmentId]
                                     successBlock:^(id data) {
        dispatch_async(dispatch_get_main_queue(), ^{
            NSLog(@"[Departments] Respuesta: %@", data);
            NSArray *centros = data[@"data"][@"response"][@"centros"];
            if ([centros isKindOfClass:[NSArray class]] && centros.count > 0) {
                NSMutableArray *depts = [NSMutableArray array];
                for (NSDictionary *c in centros) {
                    id deptIdRaw = c[@"num_centro"];
                    NSString *deptId   = [deptIdRaw isKindOfClass:[NSString class]] ? deptIdRaw
                                       : [deptIdRaw isKindOfClass:[NSNumber class]] ? [deptIdRaw stringValue] : @"";
                    NSString *deptName = [c[@"nom_centro"] isKindOfClass:[NSString class]] ? c[@"nom_centro"] : @"";
                    if (deptId.length > 0 && deptName.length > 0) {
                        [depts addObject:@{@"id": deptId, @"name": deptName}];
                    }
                }
                self.availableDepartments = [depts copy];
                [self applyDefaultDepartment];
            } else {
                NSLog(@"[Departments] No se recibieron equipos o formato inesperado");
            }
            [self loadCurrentSubstitution];
        });
    } errorBlock:^(id error) {
        dispatch_async(dispatch_get_main_queue(), ^{
            NSLog(@"[Departments] Error cargando equipos: %@", error);
            [self loadCurrentSubstitution];
        });
    }];
}

// -------------------------------------------------------
#pragma mark - Worker Search
// -------------------------------------------------------

- (void)nameFieldChanged:(UITextField *)tf {
    if (self.suppressSearch) return;
    self.suppressSearch = YES;
    self.employeeNumberField.text = @"";
    self.positionField.text = @"";
    self.selectedWorkerPersonId = nil;
    self.suppressSearch = NO;
    [self scheduleWorkerSearch];
}

- (void)scheduleWorkerSearch {
    [self.searchTimer invalidate];
    self.searchTimer = [NSTimer scheduledTimerWithTimeInterval:0.5
                                                       target:self
                                                     selector:@selector(performWorkerSearch)
                                                     userInfo:nil
                                                      repeats:NO];
}

- (void)performWorkerSearch {
    NSString *displayName = self.nameField.text;
    if (displayName.length < 3 || self.selectedDepartmentId.length == 0) {
        [self hideWorkerSuggestions];
        return;
    }
    // "TODOS LOS DEPARTAMENTOS" (id -1) se manda vacío para buscar en todos.
    NSString *departmentId = [self.selectedDepartmentId isEqualToString:@"-1"] ? @"" : self.selectedDepartmentId;
    [ManagerHolidaysWS searchSubstitutionWorkersWithDepartmentId:departmentId
                                                     displayName:displayName
                                                        personId:[self holidayManagerPersonId]
                                                    assignmentId:[self holidayManagerAssignmentId]
                                                    successBlock:^(id data) {
        dispatch_async(dispatch_get_main_queue(), ^{
            NSArray *empleados = data[@"data"][@"response"][@"empleados"];
            NSMutableArray *workers = [NSMutableArray array];
            if ([empleados isKindOfClass:[NSArray class]]) {
                for (NSDictionary *e in empleados) {
                    // num_empleado llega como NSNumber desde el API
                    id numRaw = e[@"num_empleado"];
                    NSString *num = [numRaw isKindOfClass:[NSString class]] ? numRaw
                                  : [numRaw isKindOfClass:[NSNumber class]] ? [numRaw stringValue] : @"";
                    NSString *name     = [e[@"nom_empleado"] isKindOfClass:[NSString class]] ? e[@"nom_empleado"] : @"";
                    NSString *position = [e[@"puesto"]       isKindOfClass:[NSString class]] ? e[@"puesto"]       : @"";
                    id personIdRaw = e[@"PersonId"];
                    NSString *personId = [personIdRaw isKindOfClass:[NSString class]] ? personIdRaw
                                       : [personIdRaw isKindOfClass:[NSNumber class]] ? [personIdRaw stringValue] : @"";
                    if (num.length > 0 && name.length > 0) {
                        [workers addObject:@{@"number": num, @"name": name, @"position": position, @"personId": personId}];
                    }
                }
            }
            self.availableWorkers = [workers copy];
            if (self.availableWorkers.count > 0) {
                [self showWorkerSuggestions];
            } else {
                [self hideWorkerSuggestions];
            }
        });
    } errorBlock:^(id error) {
        dispatch_async(dispatch_get_main_queue(), ^{
            [self hideWorkerSuggestions];
        });
    }];
}

- (void)showWorkerSuggestions {
    if (!self.nameContainerView) return;
    CGRect rect = [self.nameContainerView convertRect:self.nameContainerView.bounds toView:self.view];
    CGFloat tableY = CGRectGetMaxY(rect) + 2;
    CGFloat tableH = MIN((CGFloat)self.availableWorkers.count * 50.0, 200.0);
    self.workerSuggestionsTable.frame = CGRectMake(rect.origin.x, tableY, rect.size.width, tableH);
    self.workerSuggestionsTable.hidden = NO;
    [self.workerSuggestionsTable reloadData];
    [self.view bringSubviewToFront:self.workerSuggestionsTable];
}

- (void)hideWorkerSuggestions {
    self.workerSuggestionsTable.hidden = YES;
}

- (void)clearWorkerSelection {
    [self.searchTimer invalidate];
    self.suppressSearch = YES;
    self.nameField.text = @"";
    self.employeeNumberField.text = @"";
    self.positionField.text = @"";
    self.selectedWorkerPersonId = nil;
    self.suppressSearch = NO;
    [self hideWorkerSuggestions];
    self.availableWorkers = @[];
}

// -------------------------------------------------------
#pragma mark - Current Substitution
// -------------------------------------------------------

// IDs de Oracle del gerente: si el usuario en sesión es suplente se usan los de su gerente,
// si no, los propios. Nunca usar aquí un num_centro (ID de departamento).
- (NSString *)holidayManagerPersonId {
    NSString *v = [[NSUserDefaults standardUserDefaults] stringForKey:@"HOLIDAYS_MANAGER_PERSON_ID"] ?: @"";
    return v.length > 0 ? v : ([[NSUserDefaults standardUserDefaults] stringForKey:@"HOLIDAYS_PERSON_ID"] ?: @"");
}

- (NSString *)holidayManagerAssignmentId {
    NSString *v = [[NSUserDefaults standardUserDefaults] stringForKey:@"HOLIDAYS_MANAGER_ASSIGNMENT_ID"] ?: @"";
    return v.length > 0 ? v : ([[NSUserDefaults standardUserDefaults] stringForKey:@"HOLIDAYS_ASSIGNMENT_ID"] ?: @"");
}

- (void)loadCurrentSubstitution {
    NSString *managerPersonId = [self holidayManagerPersonId];
    if (managerPersonId.length == 0) return;

    [ManagerHolidaysWS getCurrentSubstitutionForManagerPersonId:managerPersonId successBlock:^(id data) {
        dispatch_async(dispatch_get_main_queue(), ^{
            [self handleCurrentSubstitutionResponse:data];
        });
    } errorBlock:^(id error) {
        // 404 = sin suplencia activa, ignorar silenciosamente
        dispatch_async(dispatch_get_main_queue(), ^{
            [self bindCurrentSubstitution:nil];
        });
    }];
}

- (void)handleCurrentSubstitutionResponse:(id)data {
    NSArray *items = data[@"data"][@"response"][@"data"];
    NSDictionary *active = nil;
    if ([items isKindOfClass:[NSArray class]]) {
        for (NSDictionary *item in items) {
            id statusVal = item[@"status"];
            if ([statusVal isKindOfClass:[NSNumber class]] && [statusVal boolValue]) {
                active = item;
                break;
            }
        }
    }
    [self bindCurrentSubstitution:active];
}

- (void)bindCurrentSubstitution:(NSDictionary *)substitution {
    self.currentSubstitution = substitution;
    [self updateActionButtons];
    if (!substitution) return;

    self.suppressSearch = YES;
    self.nameField.text = substitution[@"nombrePersona"] ?: @"";
    id empNum = substitution[@"numEmpleado"];
    self.employeeNumberField.text = [empNum isKindOfClass:[NSString class]] ? empNum
        : [empNum respondsToSelector:@selector(stringValue)] ? [empNum stringValue] : @"";
    self.positionField.text = substitution[@"puesto"] ?: @"";
    self.suppressSearch = NO;

    NSString *fechaFin = substitution[@"fechaFin"] ?: @"";
    if (fechaFin.length > 0) {
        NSDateFormatter *apiFmt = [[NSDateFormatter alloc] init];
        apiFmt.dateFormat = @"yyyy-MM-dd";
        apiFmt.locale = [NSLocale localeWithLocaleIdentifier:@"en_US_POSIX"];
        NSDate *date = [apiFmt dateFromString:fechaFin];
        if (date) {
            self.selectedDate = date;
            self.hasSelectedDate = YES;
            [self.datePicker setDate:date animated:NO];
            NSDateFormatter *displayFmt = [[NSDateFormatter alloc] init];
            displayFmt.dateFormat = @"dd/MM/yyyy";
            displayFmt.locale = [NSLocale localeWithLocaleIdentifier:@"es_MX"];
            self.dateField.text = [displayFmt stringFromDate:date];
        }
    }

    [self updateFormLockState:YES];
}

- (void)updateActionButtons {
    BOOL hasActive = self.currentSubstitution != nil;
    self.saveButton.hidden = hasActive;
    self.activeSubstitutionActionsView.hidden = !hasActive;
    self.saveButtonBottomToCard.active = !hasActive;
    self.actionsViewBottomToCard.active = hasActive;
    [self.view layoutIfNeeded];
}

- (void)updateFormLockState:(BOOL)locked {
    for (UIGestureRecognizer *gr in self.teamField.superview.gestureRecognizers) {
        gr.enabled = !locked;
    }
    self.teamField.alpha = locked ? 0.5 : 1.0;
    self.nameField.userInteractionEnabled = !locked;
    self.nameField.alpha = locked ? 0.5 : 1.0;
    self.employeeNumberField.superview.alpha = locked ? 0.5 : 1.0;
}

// -------------------------------------------------------
#pragma mark - Delete / Update substitution
// -------------------------------------------------------

- (void)confirmDeleteCurrentSubstitution {
    NSDictionary *sub = self.currentSubstitution;
    if (!sub) return;
    NSString *name = sub[@"nombrePersona"] ?: @"";
    NSString *msg = [NSString stringWithFormat:@"¿Quieres eliminar los permisos de suplencia de %@?", name];
    UIAlertController *alert = [UIAlertController alertControllerWithTitle:@"Atención"
                                                                   message:msg
                                                            preferredStyle:UIAlertControllerStyleAlert];
    [alert addAction:[UIAlertAction actionWithTitle:@"Cancelar" style:UIAlertActionStyleCancel handler:nil]];
    [alert addAction:[UIAlertAction actionWithTitle:@"Eliminar" style:UIAlertActionStyleDestructive handler:^(UIAlertAction *a) {
        NSInteger subId = [sub[@"id"] integerValue];
        [self deleteSubstitutionWithId:subId];
    }]];
    [self presentViewController:alert animated:YES completion:nil];
}

- (void)deleteSubstitutionWithId:(NSInteger)substitutionId {
    YBHud *hud = [[YBHud alloc] initWithHudType:DGActivityIndicatorAnimationTypeBallSpinFadeLoader andText:@"Eliminando..."];
    [hud showInView:self.view];
    [ManagerHolidaysWS deleteSubstitutionWithId:substitutionId successBlock:^(id data) {
        dispatch_async(dispatch_get_main_queue(), ^{
            [hud dismiss];
            NSString *metaStatus = data[@"meta"][@"status"];
            NSString *payloadStatus = data[@"data"][@"response"][@"status"];
            NSString *message = data[@"data"][@"response"][@"message"] ?: @"Suplente eliminado correctamente";
            BOOL success = [metaStatus isEqualToString:@"SUCCESS"] || [payloadStatus isEqualToString:@"200"];
            if (success) {
                UIAlertController *ok = [UIAlertController alertControllerWithTitle:@"Éxito"
                    message:message preferredStyle:UIAlertControllerStyleAlert];
                [ok addAction:[UIAlertAction actionWithTitle:@"Aceptar" style:UIAlertActionStyleDefault handler:^(UIAlertAction *a) {
                    self.currentSubstitution = nil;
                    [self clearForm];
                    [self updateActionButtons];
                    [self updateFormLockState:NO];
                }]];
                [self presentViewController:ok animated:YES completion:nil];
            } else {
                [self showErrorMessage:@"No fue posible eliminar la suplencia"];
            }
        });
    } errorBlock:^(id error) {
        dispatch_async(dispatch_get_main_queue(), ^{
            [hud dismiss];
            [self showErrorMessage:@"Error al eliminar la suplencia"];
        });
    }];
}

- (void)confirmUpdateCurrentSubstitutionExpiration {
    NSDictionary *sub = self.currentSubstitution;
    if (!sub) return;
    if (!self.hasSelectedDate || self.dateField.text.length == 0) {
        [self highlightField:self.dateField msg:@"Selecciona la fecha"];
        return;
    }
    NSString *name = sub[@"nombrePersona"] ?: @"";
    NSString *msg = [NSString stringWithFormat:@"¿Quieres actualizar la expiración de la suplencia de %@?", name];
    UIAlertController *alert = [UIAlertController alertControllerWithTitle:@"Atención"
                                                                   message:msg
                                                            preferredStyle:UIAlertControllerStyleAlert];
    [alert addAction:[UIAlertAction actionWithTitle:@"Cancelar" style:UIAlertActionStyleCancel handler:nil]];
    [alert addAction:[UIAlertAction actionWithTitle:@"Actualizar" style:UIAlertActionStyleDefault handler:^(UIAlertAction *a) {
        NSInteger subId = [sub[@"id"] integerValue];
        NSDateFormatter *fmt = [[NSDateFormatter alloc] init];
        fmt.dateFormat = @"yyyy-MM-dd";
        fmt.locale = [NSLocale localeWithLocaleIdentifier:@"en_US_POSIX"];
        NSString *endDate = [fmt stringFromDate:self.selectedDate];
        [self updateSubstitutionExpirationWithId:subId endDate:endDate];
    }]];
    [self presentViewController:alert animated:YES completion:nil];
}

- (void)updateSubstitutionExpirationWithId:(NSInteger)substitutionId endDate:(NSString *)endDate {
    YBHud *hud = [[YBHud alloc] initWithHudType:DGActivityIndicatorAnimationTypeBallSpinFadeLoader andText:@"Actualizando..."];
    [hud showInView:self.view];
    [ManagerHolidaysWS updateSubstitutionExpirationWithId:substitutionId endDate:endDate successBlock:^(id data) {
        dispatch_async(dispatch_get_main_queue(), ^{
            [hud dismiss];
            NSString *metaStatus = data[@"meta"][@"status"];
            NSString *payloadStatus = data[@"data"][@"response"][@"status"];
            NSString *message = data[@"data"][@"response"][@"message"] ?: @"Suplente actualizado correctamente";
            BOOL success = [metaStatus isEqualToString:@"SUCCESS"] || [payloadStatus isEqualToString:@"200"];
            if (success) {
                UIAlertController *ok = [UIAlertController alertControllerWithTitle:@"Éxito"
                    message:message preferredStyle:UIAlertControllerStyleAlert];
                [ok addAction:[UIAlertAction actionWithTitle:@"Aceptar" style:UIAlertActionStyleDefault handler:nil]];
                [self presentViewController:ok animated:YES completion:nil];
            } else {
                [self showErrorMessage:@"No fue posible actualizar la expiración"];
            }
        });
    } errorBlock:^(id error) {
        dispatch_async(dispatch_get_main_queue(), ^{
            [hud dismiss];
            [self showErrorMessage:@"Error al actualizar la expiración"];
        });
    }];
}

- (void)showErrorMessage:(NSString *)message {
    UIAlertController *alert = [UIAlertController alertControllerWithTitle:@"Error"
        message:message preferredStyle:UIAlertControllerStyleAlert];
    [alert addAction:[UIAlertAction actionWithTitle:@"Aceptar" style:UIAlertActionStyleDefault handler:nil]];
    [self presentViewController:alert animated:YES completion:nil];
}

// -------------------------------------------------------
#pragma mark - UITableViewDataSource (worker suggestions)
// -------------------------------------------------------

- (NSInteger)tableView:(UITableView *)tableView numberOfRowsInSection:(NSInteger)section {
    return (NSInteger)self.availableWorkers.count;
}

- (UITableViewCell *)tableView:(UITableView *)tableView cellForRowAtIndexPath:(NSIndexPath *)indexPath {
    UITableViewCell *cell = [tableView dequeueReusableCellWithIdentifier:@"WorkerCell"];
    if (!cell) {
        cell = [[UITableViewCell alloc] initWithStyle:UITableViewCellStyleSubtitle reuseIdentifier:@"WorkerCell"];
    }
    NSDictionary *worker = self.availableWorkers[indexPath.row];
    cell.textLabel.text = worker[@"name"];
    cell.detailTextLabel.text = [NSString stringWithFormat:@"No. %@", worker[@"number"]];
    cell.textLabel.font = [UIFont systemFontOfSize:14];
    cell.detailTextLabel.font = [UIFont systemFontOfSize:12];
    cell.detailTextLabel.textColor = SubOnSurfaceVariant();
    return cell;
}

// -------------------------------------------------------
#pragma mark - UITableViewDelegate (worker suggestions)
// -------------------------------------------------------

- (void)tableView:(UITableView *)tableView didSelectRowAtIndexPath:(NSIndexPath *)indexPath {
    NSDictionary *worker = self.availableWorkers[indexPath.row];
    self.suppressSearch = YES;
    self.nameField.text = worker[@"name"];
    self.employeeNumberField.text = worker[@"number"];
    self.positionField.text = worker[@"position"];
    self.selectedWorkerPersonId = worker[@"personId"];
    self.suppressSearch = NO;
    [self hideWorkerSuggestions];
    [self.nameField resignFirstResponder];
}

// -------------------------------------------------------
#pragma mark - UIScrollViewDelegate
// -------------------------------------------------------

- (void)scrollViewWillBeginDragging:(UIScrollView *)scrollView {
    [self hideWorkerSuggestions];
}

// -------------------------------------------------------
#pragma mark - PushNavigationDelegate
// -------------------------------------------------------

- (void)openNavigation:(AlertMessageVO *)alert {}
- (void)checkPush {}
- (void)updatePush {}

@end
