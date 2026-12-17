//
//  WorkersHolidayCalendarViewController.m
//  KokoTemplate
//
//  Created by SNAKE on 7/31/19.
//  Copyright © 2019 Kokonut. All rights reserved.
//

#import "WorkersHolidayCalendarViewController.h"
#import "ManagerHolidaysWS.h"
#import "WorkerHolidayWS.h"
#import "Colaborador.h"
#import "WorkersListTableViewCell.h"
#import "ManagerHolidayVO.h"
#import "ManagerCenterHolidayVO.h"
#import "WorkerHolidayVO.h"
#import "WorkerHolidayDatesVO.h"
#import "HolidayBonusVO.h"
#import <FSCalendar.h>
#import "MonthSelectCalendarViewController.h"
#import "HolidayDatesTableViewCell.h"
#import "WorkerCalendarViewController.h"
#import "HolidaysCalendarViewController.h"
#import "ManagerWorkerCalendarViewController.h"
#import "FSCalendarCollectionView.h"
#import <SDWebImage/SDWebImageDownloader.h>
#import <SDWebImage/SDImageCache.h>
#define CELL_LIST_ID @"HolidaysDatesCell"

@interface WorkersHolidayCalendarViewController () <FSCalendarDataSource,FSCalendarDelegate,FSCalendarDelegateAppearance, PushNavigationDelegate> {
     YBHud *hud;
    NSMutableArray *datesItems;
    NSMutableDictionary *calendarData;
    NSString *_selectedAbsenceTypeId; // tipo de vacaciones elegido por el gerente para el colaborador
    NSMutableArray *datesArray;
    NSMutableArray *duplicateArray;
    NSMutableArray *halfDatesArray;
    NSIndexPath *currentIndexPath;
    DeskChatViewController *action;
    AppDelegate *appDel;
    SDWebImageDownloader *manager;
}

@property (weak, nonatomic) IBOutlet UIView *headerView;
@property (weak, nonatomic) IBOutlet UIView *workerView;
@property (weak, nonatomic) IBOutlet NSLayoutConstraint *workerViewHeight;
@property (weak, nonatomic) IBOutlet UIImageView *profileImage;
@property (weak, nonatomic) IBOutlet UILabel *workerNameLabel;

@property (weak, nonatomic) IBOutlet UILabel *holidaysAutorizationLabel;
@property (weak, nonatomic) IBOutlet UILabel *holidaysAutorizationDaysLabel;
@property (weak, nonatomic) IBOutlet NSLayoutConstraint *holidaysAutorizationHeight;
@property (weak, nonatomic) IBOutlet NSLayoutConstraint *holidaysAutorizationDaysHeight;
@property (weak, nonatomic) IBOutlet UILabel *holidaysScheduleLabel;
@property (weak, nonatomic) IBOutlet UILabel *holidaysScheduleDaysLabel;
@property (weak, nonatomic) IBOutlet NSLayoutConstraint *holidaysScheduleHeight;
@property (weak, nonatomic) IBOutlet NSLayoutConstraint *holidaysScheduleDaysHeight;

@property (weak, nonatomic) IBOutlet UIButton *numberOfDaysButton;
@property (weak, nonatomic) IBOutlet UILabel *decisionDaysLabel;
@property (weak, nonatomic) IBOutlet UILabel *decisionLabel;
@property (weak, nonatomic) IBOutlet UILabel *pendingDaysLabel;
@property (weak, nonatomic) IBOutlet UILabel *pendingLabel;
@property (weak, nonatomic) IBOutlet UILabel *additionalDaysLabel;
@property (weak, nonatomic) IBOutlet UILabel *additionalLabel;
@property (weak, nonatomic) IBOutlet UILabel *totalDaysLabel;
@property (weak, nonatomic) IBOutlet UILabel *totalRegisterLabel;
@property (weak, nonatomic) IBOutlet UILabel *dateDaysLabel;
@property (weak, nonatomic) IBOutlet UILabel *dateLabel;
@property (weak, nonatomic) IBOutlet UILabel *spliceLabel;

@property (weak, nonatomic) IBOutlet UITableView *datesTableView;

@property (weak, nonatomic) IBOutlet UIButton *scheduleButton;
@property (nonatomic) BOOL checkInfoView;
@property (nonatomic) BOOL hasDirectivoDays;
// Autorización automática de lo que agenda el gerente/suplente (approvalJobId / FAILED_TO_START de cada POST)
@property (strong, nonatomic) NSMutableArray<NSString *> *approvalJobIds;
@property (nonatomic) BOOL approvalNotStarted;
@property (strong, nonatomic) NSLayoutConstraint *dateTopToDirectivoConstraint;
@property (strong, nonatomic) NSLayoutConstraint *dateTopToTotalConstraint;

@property (strong, nonatomic) NSDateFormatter *dateFormatter1;

@property (weak, nonatomic) IBOutlet UIButton *listButton;
@property (weak, nonatomic) IBOutlet UIButton *calendarButton;
@property (weak, nonatomic) IBOutlet FSCalendar *calendar;
@property (strong, nonatomic) WorkerHolidayVO *completeWorkerVO;
@property (weak, nonatomic) IBOutlet NSLayoutConstraint *pendingDaysHeight;
@property (weak, nonatomic) IBOutlet NSLayoutConstraint *pendingDaysTexteTop;
@property (weak, nonatomic) IBOutlet NSLayoutConstraint *pendingDaysTop;

@property (weak, nonatomic) IBOutlet NSLayoutConstraint *pendingDaysTextLabel;

@property (weak, nonatomic) IBOutlet UIScrollView *mainScroll;

@property (strong, nonatomic) IBOutlet UIView *contentView;
@property (weak, nonatomic) IBOutlet UILabel *monthNameLabel;
@property (weak, nonatomic) IBOutlet UILabel *yearnumberLabel;
@property (strong, nonatomic) NSString *desConfig;
@property (strong, nonatomic) NSString *instructionsMessage;
@property (weak, nonatomic) IBOutlet UIButton *chatButtonAction;
@property (weak, nonatomic) IBOutlet UIImageView *notificationBadgeZendesk;

@property (nonatomic, assign) int sizeCount;
@property (strong, nonatomic) NSString *messageService;
@property (strong, nonatomic) NSString *yearToSend;
@property (strong, nonatomic) NSString *monthToSend;
@property (nonatomic) BOOL checkCalendarService;
@property (nonatomic) BOOL goToDetail;
@property (nonatomic) BOOL startCalendar;
@property (nonatomic) BOOL startCalendarView;
@property (strong, nonatomic) UILabel *directivoTextLabel;
@property (strong, nonatomic) UILabel *directivoDaysLabel;
@end

@implementation WorkersHolidayCalendarViewController

- (void)viewDidLoad {
    [super viewDidLoad];
    // Autorizaciones que siguieron en segundo plano: al terminar se recarga la pantalla si sigue visible.
    [[NSNotificationCenter defaultCenter] addObserver:self selector:@selector(holidayJobsDidFinish:) name:HolidaysVacationJobsDidFinishNotification object:nil];
    appDel = (AppDelegate*) [UIApplication sharedApplication].delegate;
    appDel.delegateForNavigation = self;
    action = [[DeskChatViewController alloc]init];
    NSString *checkStatusChat = [NSString stringWithFormat:@"%@", [[NSUserDefaults standardUserDefaults] stringForKey:@"chatActive"]];
    if ([checkStatusChat isEqualToString:@"YES"]) {
        [_chatButtonAction setImage:[UIImage imageNamed:@"iconChatActive"] forState:UIControlStateNormal];
    } else {
        [_chatButtonAction setImage:[UIImage imageNamed:@"iconChat"] forState:UIControlStateNormal];
    }
    int chatOn = (int)[[NSUserDefaults standardUserDefaults] integerForKey:@"chatHome"];
    if (chatOn == 1) {
        [_chatButtonAction setHidden:NO];
    } else {
        [_chatButtonAction setHidden:YES];
    }
    NSString *checkPush = [NSString stringWithFormat:@"%@", [[NSUserDefaults standardUserDefaults] stringForKey:@"PushActive"]];
    if ([checkPush isEqualToString:@"YES"]) {
        [_notificationBadgeZendesk setHidden:NO];
    } else {
        [_notificationBadgeZendesk setHidden:YES];
    }
    [_workerView setHidden:YES];
    _sizeCount = 90;
    datesItems = [[NSMutableArray alloc] init];
    calendarData = [[NSMutableDictionary alloc] init];
    datesArray = [[NSMutableArray alloc] init];
     _dateFormatter1 = [[NSDateFormatter alloc] init];
    _messageService = [[NSString alloc] init];
    _yearToSend = [[NSString alloc] init];
    _monthToSend = [[NSString alloc] init];
    _desConfig = [[NSString alloc] init];
    _instructionsMessage = [[NSString alloc] init];
    duplicateArray = [[NSMutableArray alloc] init];
    _datesTableView.delegate = self;
    _datesTableView.dataSource = self;
    _datesTableView.tableFooterView = [[UIView alloc] init];
    _datesTableView.separatorStyle = UITableViewCellSeparatorStyleNone;
    _datesTableView.backgroundColor = [UIColor colorNamed:@"Background body"];
    _datesTableView.sectionHeaderHeight = 0;
    _datesTableView.sectionFooterHeight = 0;
    if (@available(iOS 15.0, *)) {
        _datesTableView.sectionHeaderTopPadding = 0;
    }
    _workerViewHeight.constant = 100;
    _holidaysScheduleDaysHeight.constant = 0;
    _holidaysScheduleHeight.constant = 0;
    _holidaysAutorizationHeight.constant = 0;
    _holidaysAutorizationDaysHeight.constant = 0;
    _workerNameLabel.text = [_workerVO.nom_empleado capitalizedString];
    [self loadProfileImage];
    
    if (IS_IPHONE_5) {
        UIFont *font = _decisionLabel.font;
        _decisionLabel.font = [font fontWithSize:10];
        _pendingLabel.font = [font fontWithSize:10];
        _additionalLabel.font = [font fontWithSize:10];
        _totalRegisterLabel.font = [font fontWithSize:10];
        _additionalLabel.font = [font fontWithSize:10];
        _dateLabel.font = [font fontWithSize:10];
    }
    [_listButton setImage:[UIImage imageNamed:@"icn_list_active"] forState:UIControlStateNormal];
    [_calendarButton setImage:[UIImage imageNamed:@"noun_Calendar_1585321"] forState:UIControlStateNormal];
    _calendar.appearance.caseOptions = FSCalendarCaseOptionsHeaderUsesUpperCase;
    _calendar.appearance.caseOptions = FSCalendarCaseOptionsWeekdayUsesSingleUpperCase;
    _calendar.placeholderType = FSCalendarPlaceholderTypeNone;
    UIFont *font = _numberOfDaysButton.titleLabel.font;
    UIFont *fontMedium = _holidaysAutorizationDaysLabel.font;
    _calendar.appearance.headerTitleFont = [font fontWithSize:14];
    _calendar.appearance.weekdayFont = [fontMedium fontWithSize:12];
    _calendar.appearance.titleFont = [fontMedium fontWithSize:13];
    _calendar.firstWeekday = 2;
    _calendar.appearance.headerTitleColor = [UIColor clearColor];
    _calendar.clipsToBounds = YES;
    if (IS_IPHONE_5) {
        [_mainScroll setScrollEnabled:YES];
    } else {
        [_mainScroll setScrollEnabled:NO];
    }

    [self setupDirectivoRow];

    // "● Vacaciones" — el label verde NO está conectado a outlet; lo encontramos buscando entre los siblings
    UIView *spliceParent = _spliceLabel.superview;
    UILabel *vacacionesLabel = nil;
    for (UIView *v in spliceParent.subviews) {
        if ([v isKindOfClass:[UILabel class]] && v != _spliceLabel) {
            UILabel *lbl = (UILabel *)v;
            if (lbl.text && [lbl.text containsString:@"Vacaciones"] && lbl.text.length < 25) {
                vacacionesLabel = lbl;
                break;
            }
        }
    }
    if (vacacionesLabel) {
        // Fuente más grande
        vacacionesLabel.font = [UIFont fontWithName:@"Circular-Medium" size:17] ?: [UIFont systemFontOfSize:17 weight:UIFontWeightMedium];
        // Eliminar constraint de altura fijo (12pt) que cortaba el texto
        for (NSLayoutConstraint *c in vacacionesLabel.constraints) {
            if (c.firstAttribute == NSLayoutAttributeHeight && c.firstItem == vacacionesLabel) {
                [c setActive:NO];
            }
        }
        // Más espacio arriba (entre worker card e iconos/"Vacaciones")
        for (NSLayoutConstraint *c in spliceParent.constraints) {
            if (c.firstItem == vacacionesLabel && c.firstAttribute == NSLayoutAttributeTop) {
                c.constant = 24; break;
            }
        }
    }

    // Anclar la lista directo debajo del label "Vacaciones" (no del spliceLabel oculto)
    // así el margen es mínimo entre icono/label y la primera card
    UIView *parent = _datesTableView.superview;
    NSLayoutConstraint *toDeactivate = nil;
    for (NSLayoutConstraint *c in parent.constraints) {
        if (c.firstItem == _datesTableView && c.firstAttribute == NSLayoutAttributeTop) {
            toDeactivate = c; break;
        }
    }
    if (toDeactivate) [toDeactivate setActive:NO];
    if (vacacionesLabel) {
        [[_datesTableView.topAnchor constraintEqualToAnchor:vacacionesLabel.bottomAnchor constant:6] setActive:YES];
    } else {
        [[_datesTableView.topAnchor constraintEqualToAnchor:_spliceLabel.bottomAnchor constant:4] setActive:YES];
    }

    // El calendar sí queda debajo del mes label (cuando se muestra)
    NSLayoutConstraint *toDeactivateCal = nil;
    for (NSLayoutConstraint *c in parent.constraints) {
        if (c.firstItem == _calendar && c.firstAttribute == NSLayoutAttributeTop) {
            toDeactivateCal = c; break;
        }
    }
    if (toDeactivateCal) [toDeactivateCal setActive:NO];
    [[_calendar.topAnchor constraintEqualToAnchor:_monthNameLabel.bottomAnchor constant:12] setActive:YES];
}

-(void)setupDirectivoRow {
    _directivoTextLabel = [[UILabel alloc] init];
    _directivoTextLabel.text = @"Días adicionales por nómina directivo";
    _directivoTextLabel.font = [UIFont fontWithName:@"Circular-Book" size:12] ?: [UIFont systemFontOfSize:12];
    _directivoTextLabel.numberOfLines = 2;
    _directivoTextLabel.lineBreakMode = NSLineBreakByWordWrapping;
    _directivoTextLabel.hidden = YES;
    _directivoTextLabel.translatesAutoresizingMaskIntoConstraints = NO;

    _directivoDaysLabel = [[UILabel alloc] init];
    _directivoDaysLabel.textAlignment = NSTextAlignmentRight;
    _directivoDaysLabel.font = [UIFont fontWithName:@"Circular-Medium" size:12] ?: [UIFont systemFontOfSize:12];
    _directivoDaysLabel.hidden = YES;
    _directivoDaysLabel.translatesAutoresizingMaskIntoConstraints = NO;

    UIView *daysParent = _dateDaysLabel.superview;
    if (!daysParent) return;
    [daysParent addSubview:_directivoTextLabel];
    [daysParent addSubview:_directivoDaysLabel];

    NSLayoutConstraint *dateLabelTopC = nil, *dateDaysLabelTopC = nil;
    for (NSLayoutConstraint *c in daysParent.constraints) {
        if (c.firstItem == _dateLabel && c.firstAttribute == NSLayoutAttributeTop) {
            dateLabelTopC = c;
        } else if (c.firstItem == _dateDaysLabel && c.firstAttribute == NSLayoutAttributeTop) {
            dateDaysLabelTopC = c;
        }
    }
    if (dateLabelTopC) [NSLayoutConstraint deactivateConstraints:@[dateLabelTopC]];
    if (dateDaysLabelTopC) [NSLayoutConstraint deactivateConstraints:@[dateDaysLabelTopC]];

    [NSLayoutConstraint activateConstraints:@[
        [_directivoTextLabel.topAnchor constraintEqualToAnchor:_totalRegisterLabel.bottomAnchor constant:11],
        [_directivoTextLabel.leadingAnchor constraintEqualToAnchor:daysParent.leadingAnchor constant:56],
        [_directivoTextLabel.trailingAnchor constraintLessThanOrEqualToAnchor:_directivoDaysLabel.leadingAnchor constant:-8],
        [_directivoTextLabel.heightAnchor constraintEqualToConstant:32],
        [_directivoDaysLabel.topAnchor constraintEqualToAnchor:_totalRegisterLabel.bottomAnchor constant:11],
        [daysParent.trailingAnchor constraintEqualToAnchor:_directivoDaysLabel.trailingAnchor constant:60],
        [_directivoDaysLabel.heightAnchor constraintEqualToConstant:15],
        [_directivoDaysLabel.widthAnchor constraintEqualToConstant:55],
        // Alinea la fecha con la primera línea de "Fecha de prima vacacional" (no con directivoDaysLabel, que mide 15pt vs 32pt).
        [_dateDaysLabel.firstBaselineAnchor constraintEqualToAnchor:_dateLabel.firstBaselineAnchor],
    ]];
    // La fecha de prima va debajo del row directivo, o debajo de totalRegister cuando no es directivo (default).
    _dateTopToDirectivoConstraint = [_dateLabel.topAnchor constraintEqualToAnchor:_directivoTextLabel.bottomAnchor constant:11];
    _dateTopToTotalConstraint = [_dateLabel.topAnchor constraintEqualToAnchor:_totalRegisterLabel.bottomAnchor constant:11];
    _dateTopToTotalConstraint.active = YES;
}

-(void)loadProfileImage {
    [_profileImage setImage:[UIImage imageNamed:@"ic_profile"]];

    NSString *foto = _workerVO.fotoperfil ?: @"";
    if ([foto hasPrefix:@"http://"] || [foto hasPrefix:@"https://"]) {
        NSURL *url = [NSURL URLWithString:foto];
        [_profileImage sd_setImageWithURL:url placeholderImage:[UIImage imageNamed:@"ic_profile"]];
        return;
    }

    NSString *personId = _workerVO.personId ?: @"";
    if (personId.length == 0) return;

    EmployeePhotoCache *cache = [EmployeePhotoCache sharedCache];
    if (foto.length > 0) {
        [cache storeBase64:foto forPersonId:personId];
    }
    UIImage *cached = [cache cachedImageForPersonId:personId];
    if (cached) {
        [_profileImage setImage:cached];
        return;
    }

    __weak typeof(self) weakSelf = self;
    [cache imageForPersonId:personId completion:^(UIImage * _Nullable image) {
        if (!image) return;
        typeof(self) strongSelf = weakSelf;
        if (!strongSelf) return;
        if (![strongSelf->_workerVO.personId isEqualToString:personId]) return;
        [strongSelf->_profileImage setImage:image];
    }];
}

-(void)viewWillAppear:(BOOL)animated {
    [super viewWillAppear:YES];
    [_monthNameLabel setHidden:YES];
    [_yearnumberLabel setHidden:YES];
    hud = [[YBHud alloc] initWithHudType:DGActivityIndicatorAnimationTypeBallBeat andText:@"Cargando"];
    [hud showInView:self.view animated:YES];
    [datesItems removeAllObjects];
    [duplicateArray removeAllObjects];
    [_datesTableView reloadData];
    _checkCalendarService = NO;
    _startCalendar = NO;
    _goToDetail = NO;
    currentIndexPath = nil;
    [_calendar setHidden:YES];
    _workerViewHeight.constant = 102;
    _holidaysScheduleDaysHeight.constant = 0;
    _holidaysScheduleHeight.constant = 0;
    _holidaysAutorizationHeight.constant = 0;
    _holidaysAutorizationDaysHeight.constant = 0;

    // Resetear estado expandido del card (sino al volver de detalle queda colapsado
    // pero las labels visibles, overflow encima de "Vacaciones"/iconos/mes)
    [_decisionLabel setHidden:YES];
    [_decisionDaysLabel setHidden:YES];
    [_pendingLabel setHidden:YES];
    [_pendingDaysLabel setHidden:YES];
    [_additionalLabel setHidden:YES];
    [_additionalDaysLabel setHidden:YES];
    [_totalRegisterLabel setHidden:YES];
    [_totalDaysLabel setHidden:YES];
    [_directivoTextLabel setHidden:YES];
    [_directivoDaysLabel setHidden:YES];
    [_dateLabel setHidden:YES];
    [_dateDaysLabel setHidden:YES];
    _checkInfoView = NO;
    _startCalendarView = NO;
    _sizeCount = 90;
    [_numberOfDaysButton setImage:[UIImage imageNamed:@"icnArrowDown"] forState:UIControlStateNormal];

    [self connected];
}

- (void)viewDidAppear:(BOOL)animated {
    [super viewDidAppear:YES];
    [self changeMonthName];
}

-(void)viewDidLayoutSubviews {
    [super viewDidLayoutSubviews];
    [self setStyles];
}

-(void)setStyles {
   // _headerView.layer.shadowColor = [UIColor colorWithRed:0.0f / 255.0f green:32.0f / 255.0f blue:56.0f / 255.0f alpha:0.60f].CGColor;
    _headerView.layer.shadowOffset = CGSizeMake(1, 2);
    _headerView.layer.shadowOpacity = 0.5;
    _headerView.layer.shadowRadius = 5;
    
   // _workerView.layer.shadowColor = [UIColor colorWithRed:0.0f / 255.0f green:32.0f / 255.0f blue:56.0f / 255.0f alpha:0.60f].CGColor;
    _workerView.layer.shadowOffset = CGSizeMake(1, 2);
    _workerView.layer.shadowOpacity = 1;
    _workerView.layer.shadowRadius = 5;
    
    _workerView.layer.cornerRadius = 5;
    // RF4: solo el colaborador agenda o reagenda sus vacaciones; jefe y suplente no.
    [_scheduleButton setHidden:YES];
    _profileImage.clipsToBounds = YES;
    _profileImage.layer.cornerRadius = _profileImage.frame.size.width/2;
    
    [_mainScroll addSubview:_contentView];
    
    
    if (_startCalendarView == YES) {
        [_contentView setFrame:CGRectMake(0, 0, self.view.frame.size.width, _contentView.frame.size.height + 0.1 + 10)];
    } else {
        [_contentView setFrame:CGRectMake(0, 0, self.view.frame.size.width, _contentView.frame.size.height + 0.1 - 2)];
    }
    [_mainScroll setContentSize:CGSizeMake(self.view.frame.size.width, _contentView.frame.size.height - _sizeCount + 20)];
    
}

//ACCIONES DE BOTONES
- (IBAction)backAction:(id)sender {
    [self.navigationController popViewControllerAnimated:YES];
}
- (IBAction)scheduleAction:(id)sender {
    // Igual que Android: primero se elige el tipo de vacaciones y el calendario se limita a ese tipo
    // (días disponibles y fecha límite).
    [self selectVacationTypeForWorkerWithCompletion:^(NSDictionary *type) {
        [self openScheduleCalendarForType:type];
    }];
}

- (void)openScheduleCalendarForType:(NSDictionary *)type {
    ManagerWorkerCalendarViewController *calendarNavigation = [[ManagerWorkerCalendarViewController alloc]initWithNibName:@"ManagerWorkerCalendarViewController" bundle:[NSBundle mainBundle]];
    calendarNavigation.instructionMessage = @"";
    calendarNavigation.numberOfDays = _numberOfDaysButton.titleLabel.text;;
    calendarNavigation.availableDaysLimit = _completeWorkerVO.num_totalvacaciones - _completeWorkerVO.num_diasagendados;
    if (type) {
        // Máximo de días = días disponibles del tipo; máximo de fecha = su fecha límite.
        calendarNavigation.availableDaysLimit = [type[@"diasDisponibles"] floatValue];
        NSDate *limitDate = [WorkerHolidayWS dateFromIsoDay:type[@"fechaLimite"]];
        NSDate *tomorrow = [[NSCalendar currentCalendar] dateByAddingUnit:NSCalendarUnitDay value:1 toDate:[[NSCalendar currentCalendar] startOfDayForDate:[NSDate date]] options:0];
        if (limitDate && [limitDate compare:tomorrow] == NSOrderedAscending) {
            [self presentViewController:[Alerts showNewAlertWithTitle:@"Atención" andMessage:@"Por ahora el colaborador no tiene días de vacaciones que se puedan agendar." titleButton:@"Aceptar" setAcceptBlock:nil btnCancel:NO andSetCancel:nil errorCode:nil whitFontSize:0] animated:YES completion:nil];
            return;
        }
        calendarNavigation.maxLimitDate = limitDate;
    }
    calendarNavigation.modalPresentationStyle = UIModalPresentationFullScreen;
    calendarNavigation.modalPresentationStyle = UIModalPresentationCustom;
    calendarNavigation.messageSend = _messageService;
    calendarNavigation.instructionMessage = _instructionsMessage;
    calendarNavigation.buttonName = _desConfig;
    calendarNavigation.delegate = self;
    [self presentViewController:calendarNavigation animated:YES completion:nil];
}
- (IBAction)numberOfDaysAction:(id)sender {
    if (_checkInfoView != YES) {
        [_decisionLabel setHidden:NO];
        [_decisionDaysLabel setHidden:NO];
        [_pendingLabel setHidden:NO];
        [_pendingDaysLabel setHidden:NO];
        [_additionalLabel setHidden:NO];
        [_additionalDaysLabel setHidden:NO];
        [_totalRegisterLabel setHidden:NO];
        [_totalDaysLabel setHidden:NO];
        [_directivoTextLabel setHidden:!_hasDirectivoDays];
        [_directivoDaysLabel setHidden:!_hasDirectivoDays];
        [_dateLabel setHidden:NO];
        [_dateDaysLabel setHidden:NO];
        _workerViewHeight.constant = [self expandedInfoHeight];
        _checkInfoView = YES;
        _startCalendarView = YES;
        _sizeCount = -40;
        [_numberOfDaysButton setImage:[UIImage imageNamed:@"icnArrowUp"] forState:UIControlStateNormal];
        [self.view setNeedsLayout];
        [self.view layoutIfNeeded];
    } else {
        [_decisionLabel setHidden:YES];
        [_decisionDaysLabel setHidden:YES];
        [_pendingLabel setHidden:YES];
        [_pendingDaysLabel setHidden:YES];
        [_additionalLabel setHidden:YES];
        [_additionalDaysLabel setHidden:YES];
        [_totalRegisterLabel setHidden:YES];
        [_totalDaysLabel setHidden:YES];
        [_directivoTextLabel setHidden:YES];
        [_directivoDaysLabel setHidden:YES];
        [_dateLabel setHidden:YES];
        [_dateDaysLabel setHidden:YES];
        _workerViewHeight.constant = 100;
        _checkInfoView = NO;
        _startCalendarView = NO;
        _sizeCount = 90;
        [_numberOfDaysButton setImage:[UIImage imageNamed:@"icnArrowDown"] forState:UIControlStateNormal];
        [self.view setNeedsLayout];
        [self.view layoutIfNeeded];
    }
    [self changeMonthName];
}

- (IBAction)listViewAction:(id)sender {
    [_monthNameLabel setHidden:YES];
    [_yearnumberLabel setHidden:YES];
    hud = [[YBHud alloc] initWithHudType:DGActivityIndicatorAnimationTypeBallBeat andText:@"Cargando"];
    [hud showInView:self.view animated:YES];
    _startCalendar = NO;
    _startCalendarView = NO;
    [datesItems removeAllObjects];
    [_calendar reloadData];
    [_datesTableView reloadData];
    [self startService];
    [_mainScroll setContentOffset: CGPointMake(0, - _mainScroll.contentInset.top) animated:YES];
    if (IS_IPHONE_5) {
        [_mainScroll setScrollEnabled:YES];
    } else {
        [_mainScroll setScrollEnabled:NO];
    }
    [_datesTableView setHidden:NO];
    [_calendar setHidden:YES];
    [_listButton setImage:[UIImage imageNamed:@"icn_list_active"] forState:UIControlStateNormal];
    [_calendarButton setImage:[UIImage imageNamed:@"noun_Calendar_1585321"] forState:UIControlStateNormal];
}


- (IBAction)lcalendarViewAction:(id)sender {
    [_monthNameLabel setHidden:NO];
    [_yearnumberLabel setHidden:NO];
    [_calendar setHidden:YES];
    [datesItems removeAllObjects];
    [_datesTableView reloadData];
    [duplicateArray removeAllObjects];
    _startCalendarView = YES;
    [self.view setNeedsLayout];
    [self.view layoutIfNeeded];
    hud = [[YBHud alloc] initWithHudType:DGActivityIndicatorAnimationTypeBallBeat andText:@"Cargando"];
    [hud showInView:self.view animated:YES];
    [self startService];
    [_mainScroll setScrollEnabled:YES];
    [_datesTableView setHidden:YES];
    [_listButton setImage:[UIImage imageNamed:@"icn_list_inactive"] forState:UIControlStateNormal];
    [_calendarButton setImage:[UIImage imageNamed:@"icn_calendar"] forState:UIControlStateNormal];
}

- (IBAction)chatButtonAction:(id)sender {
    action.delegate = self;
    [action startZendeskChat:self department:@"Solicitud vacaciones calendario detalle"];
}

-(void)dissmissModal {
    action.delegate = self;
    [action closeChatWithAnimation:self];
    [action checkChat];
}

- (void)onGoingChat:(BOOL)check {
    if (check == YES) {
        [_chatButtonAction setImage:[UIImage imageNamed:@"iconChatActive"] forState:UIControlStateNormal];
    } else {
        [_chatButtonAction setImage:[UIImage imageNamed:@"iconChat"] forState:UIControlStateNormal];
    }
}

- (void)checkPush {
    NSString *checkPush = [NSString stringWithFormat:@"%@", [[NSUserDefaults standardUserDefaults] stringForKey:@"PushActive"]];
    if ([checkPush isEqualToString:@"YES"]) {
        [_notificationBadgeZendesk setHidden:NO];
    } else {
        [_notificationBadgeZendesk setHidden:YES];
    }
}

-(void)updatePush {
    NSString *checkPush = [NSString stringWithFormat:@"%@", [[NSUserDefaults standardUserDefaults] stringForKey:@"PushActive"]];
    if ([checkPush isEqualToString:@"YES"]) {
        [_notificationBadgeZendesk setHidden:NO];
    } else {
        [_notificationBadgeZendesk setHidden:YES];
    }
}

- (void)openNavigation:(AlertMessageVO *)alert {
    
}

#pragma mark - WS

- (void)connected {
    //SE REVISA CONEXION A INTERNET
    Reachability *reach = [Reachability reachabilityForInternetConnection];
    
    if ([reach currentReachabilityStatus]) {
        [self startService];
    } else {
        [self presentViewController:[Alerts showNewAlertWithTitle:@"Alerta" andMessage:@"Servicio no disponible en este momento, intente más tarde" titleButton:@"Aceptar" setAcceptBlock:^{
            [self.navigationController popViewControllerAnimated:YES];
        } btnCancel:NO andSetCancel:nil errorCode:nil whitFontSize:0] animated:YES completion:nil];
    }
}

//LLAMADO DE SERVICIO
-(void)startService {
    NSString *personId = _workerVO.personId ?: @"";
    NSString *assignmentId = _workerVO.assignmentId ?: @"";
    NSString *legalEntityId = _workerVO.legalEntityId ?: @"";
    NSString *managerPersonId = [[NSUserDefaults standardUserDefaults] stringForKey:@"HOLIDAYS_MANAGER_PERSON_ID"] ?: @"";
    NSString *managerId = managerPersonId.length > 0 ? managerPersonId : ([[NSUserDefaults standardUserDefaults] stringForKey:@"HOLIDAYS_PERSON_ID"] ?: @"");
    NSInteger month = [_monthStringActual integerValue];
    NSInteger year = [_yearStringActual integerValue];

    [ManagerHolidaysWS getCollaboratorSummaryWithAssignmentId:assignmentId personId:personId legalEntityId:legalEntityId managerId:managerId role:@"MANAGER" month:month year:year successBlock:^(id data) {
        dispatch_async(dispatch_get_main_queue(), ^{
            [self handleSummaryResponse:data];
        });
    } errorBlock:^(id error) {
        dispatch_async(dispatch_get_main_queue(), ^{
            [hud dismiss];
            [self presentViewController:[Alerts showNewAlertWithTitle:@"Alerta" andMessage:@"Servicio no disponible en este momento, intente más tarde" titleButton:@"Aceptar" setAcceptBlock:^{ [self backNavigation]; } btnCancel:NO andSetCancel:nil errorCode:nil whitFontSize:0] animated:NO completion:nil];
        });
    }];
}

-(void)handleSummaryResponse:(id)data {
    BaseWSResponseVO *meta = [Parser tryParseData:[data objectForKey:@"meta"] toObjectOfClass:[BaseWSResponseVO class]];
    if ([meta.status isEqualToString:@"ERROR"]) {
        [hud dismiss];
        [self presentViewController:[Alerts showNewAlertWithTitle:@"Alerta" andMessage:@"Servicio no disponible en este momento, intente más tarde" titleButton:@"Aceptar" setAcceptBlock:^{
            [self.navigationController popViewControllerAnimated:YES];
        } btnCancel:NO andSetCancel:nil errorCode:nil whitFontSize:0] animated:YES completion:nil];
        return;
    }

    id resultRaw = [[data objectForKey:@"data"] objectForKey:@"response"];
    NSDictionary *result = nil;
    if ([resultRaw isKindOfClass:[NSArray class]] && [(NSArray *)resultRaw count] > 0) {
        result = ((NSArray *)resultRaw)[0];
    } else if ([resultRaw isKindOfClass:[NSDictionary class]]) {
        result = (NSDictionary *)resultRaw;
    }
    if (!result) {
        [_workerView setHidden:NO];
        [hud dismiss];
        return;
    }

    WorkerHolidayVO *holidayVO = [Parser tryParseData:result toObjectOfClass:[WorkerHolidayVO class]];
    _completeWorkerVO = holidayVO;

    [self populateHeaderWithVO:holidayVO];

    NSMutableArray *ops = [[NSMutableArray alloc] init];
    id detalle = [result objectForKey:@"detalle"];
    id empalmes = [result objectForKey:@"empalmes"];
    id periodos = [result objectForKey:@"periodos"];
    if ([detalle isKindOfClass:[NSArray class]]) [ops addObjectsFromArray:(NSArray *)detalle];
    if ([empalmes isKindOfClass:[NSArray class]]) [ops addObjectsFromArray:(NSArray *)empalmes];
    if (ops.count == 0 && [periodos isKindOfClass:[NSArray class]]) [ops addObjectsFromArray:(NSArray *)periodos];

    if (ops.count > 0) {
        [self processPeriodsFromArray:ops];
    } else {
        // Sin periodos: limpiar listado
        [datesItems removeAllObjects];
        [datesArray removeAllObjects];
        [duplicateArray removeAllObjects];
        [_datesTableView reloadData];
        if (_calendar) {
            _calendar.dataSource = self;
            _calendar.delegate = self;
            [_calendar reloadData];
        }
        [_datesTableView setHidden:YES];
        [_calendar setHidden:YES];
        [_monthNameLabel setHidden:YES];
        [_yearnumberLabel setHidden:YES];
        [hud dismiss];

        // Igual que Android: si no hay periodos avisar al usuario y regresar a la pantalla anterior
        NSString *desMensaje = [NSString stringWithFormat:@"%@", result[@"des_mensaje"] ?: @""];
        if (desMensaje.length == 0 || [desMensaje isEqualToString:@"(null)"] || [desMensaje isEqualToString:@"<null>"]) {
            desMensaje = @"El colaborador no tiene periodos de vacaciones registrados.";
        }
        [self presentViewController:[Alerts showNewAlertWithTitle:@"Atención" andMessage:desMensaje titleButton:@"Aceptar" setAcceptBlock:^{
            [self.navigationController popViewControllerAnimated:YES];
        } btnCancel:NO andSetCancel:nil errorCode:nil whitFontSize:0] animated:YES completion:nil];
        return;
    }

    dispatch_after(dispatch_time(DISPATCH_TIME_NOW, (int64_t)(0.5 * NSEC_PER_SEC)), dispatch_get_main_queue(), ^{
        [_workerView setHidden:NO];
        [hud dismiss];
    });
}

-(void)populateHeaderWithVO:(WorkerHolidayVO *)holidayVO {
    float decisionDays = holidayVO.num_decision;
    NSString *preDecisionDays = [NSString stringWithFormat:@"%.1f días", decisionDays];
    if ([preDecisionDays containsString:@".5"]) {
        _decisionDaysLabel.text = [NSString stringWithFormat:@"%.1f días", decisionDays];
    } else {
        _decisionDaysLabel.text = [NSString stringWithFormat:@"%.f días", decisionDays];
    }

    float numberOfDays = holidayVO.num_decision + holidayVO.num_decisionanterior + holidayVO.num_adicionales;
    NSString *preNumberOfDays = [NSString stringWithFormat:@"%.1f días", numberOfDays];
    if ([preNumberOfDays containsString:@".5"]) {
        [_numberOfDaysButton setTitle:[NSString stringWithFormat:@"%.1f días", numberOfDays] forState:UIControlStateNormal];
    } else {
        [_numberOfDaysButton setTitle:[NSString stringWithFormat:@"%.f días", numberOfDays] forState:UIControlStateNormal];
    }

    if (holidayVO.num_decisionanterior == 0) {
        _pendingDaysHeight.constant = 0;
        _pendingDaysTextLabel.constant = 0;
        _pendingDaysTexteTop.constant = 0;
        _pendingDaysTop.constant = 0;
    } else {
        float pendingDays = holidayVO.num_decisionanterior;
        NSString *prep = [NSString stringWithFormat:@"%.1f días", pendingDays];
        if ([prep containsString:@".5"]) {
            _pendingDaysLabel.text = [NSString stringWithFormat:@"%.1f días", pendingDays];
        } else {
            _pendingDaysLabel.text = [NSString stringWithFormat:@"%.f días", pendingDays];
        }
    }

    if (holidayVO.num_diasautorizados) {
        _holidaysScheduleDaysHeight.constant = 15;
        _holidaysScheduleHeight.constant = 15;
        [_holidaysScheduleLabel setHidden:NO];
        [_holidaysScheduleDaysLabel setHidden:NO];
        float scheduleDaysAuto = holidayVO.num_diasautorizados;
        NSString *s = [NSString stringWithFormat:@"%.1f días", scheduleDaysAuto];
        if ([s containsString:@".5"]) {
            _holidaysScheduleDaysLabel.text = [NSString stringWithFormat:@"%.1f días", scheduleDaysAuto];
        } else {
            _holidaysScheduleDaysLabel.text = [NSString stringWithFormat:@"%.f días", scheduleDaysAuto];
        }
    } else {
        _holidaysScheduleDaysHeight.constant = 0;
        _holidaysScheduleHeight.constant = 0;
        [_holidaysScheduleLabel setHidden:YES];
        [_holidaysScheduleDaysLabel setHidden:YES];
    }

    float additionalDays = holidayVO.num_adicionales;
    NSString *preAd = [NSString stringWithFormat:@"%.1f días", additionalDays];
    if ([preAd containsString:@".5"]) {
        _additionalDaysLabel.text = [NSString stringWithFormat:@"%.1f días", additionalDays];
    } else {
        _additionalDaysLabel.text = [NSString stringWithFormat:@"%.f días", additionalDays];
    }

    float totalDays = holidayVO.num_adicionalesagregadas;
    NSString *preTot = [NSString stringWithFormat:@"%.1f días", totalDays];
    if ([preTot containsString:@".5"]) {
        _totalDaysLabel.text = [NSString stringWithFormat:@"%.1f días", totalDays];
    } else {
        _totalDaysLabel.text = [NSString stringWithFormat:@"%.f días", totalDays];
    }

    // Días adicionales por nómina directivo (arriba de la fecha de prima vacacional)
    float directivoDays = holidayVO.num_diasdirectivos;
    NSString *preDir = [NSString stringWithFormat:@"%.1f días", directivoDays];
    if ([preDir containsString:@".5"]) {
        _directivoDaysLabel.text = [NSString stringWithFormat:@"%.1f días", directivoDays];
    } else {
        _directivoDaysLabel.text = [NSString stringWithFormat:@"%.f días", directivoDays];
    }
    [self updateDirectivoRowVisible:holidayVO.employeeCategory];

    NSString *primaDate = holidayVO.fec_primavacacional;
    BOOL hasPrima = primaDate && primaDate.length > 0 && ![primaDate isEqualToString:@"null"] && ![primaDate isEqualToString:@"(null)"];
    _dateDaysLabel.text = hasPrima ? primaDate : @"";
    // El summary del gerente no trae fec_primavacacional; se consulta el endpoint legacy por num_empleado del colaborador.
    [self loadPrimaVacacionalForWorker];

    _messageService = [NSString stringWithFormat:@"%@", holidayVO.des_mensaje ?: @""];
    _instructionsMessage = [NSString stringWithFormat:@"%@", holidayVO.des_marca ?: @""];
    _desConfig = [NSString stringWithFormat:@"%@", holidayVO.des_config ?: @""];
}

// Convierte cualquier formato (yyyy-MM-dd, dd-MM-yyyy, T...) al formato legacy "Lunes DD-MM-YYYY"
-(NSString *)formatDateLegacy:(NSString *)dateStr {
    if (!dateStr || dateStr.length == 0 || [dateStr isEqualToString:@"<null>"] || [dateStr isEqualToString:@"null"] || [dateStr isEqualToString:@"(null)"]) return @"";
    NSString *s = [dateStr stringByTrimmingCharactersInSet:[NSCharacterSet whitespaceAndNewlineCharacterSet]];
    if ([s containsString:@","]) {
        NSArray *parts = [s componentsSeparatedByString:@","];
        if (parts.count > 1) s = [(NSString *)parts[1] stringByTrimmingCharactersInSet:[NSCharacterSet whitespaceCharacterSet]];
    }
    if ([s containsString:@"T"]) s = [s componentsSeparatedByString:@"T"][0];

    NSArray *parts = [s componentsSeparatedByString:@"-"];
    if (parts.count != 3) return s;
    NSString *p0 = [(NSString *)parts[0] stringByTrimmingCharactersInSet:[NSCharacterSet whitespaceCharacterSet]];
    NSString *p1 = [(NSString *)parts[1] stringByTrimmingCharactersInSet:[NSCharacterSet whitespaceCharacterSet]];
    NSString *p2 = [(NSString *)parts[2] stringByTrimmingCharactersInSet:[NSCharacterSet whitespaceCharacterSet]];
    NSString *yyyyMMdd = (p0.length == 4)
        ? [NSString stringWithFormat:@"%@-%@-%@", p0, p1, p2]
        : [NSString stringWithFormat:@"%@-%@-%@", p2, p1, p0];

    NSDateFormatter *parser = [[NSDateFormatter alloc] init];
    parser.dateFormat = @"yyyy-MM-dd";
    parser.locale = [NSLocale localeWithLocaleIdentifier:@"en_US_POSIX"];
    NSDate *date = [parser dateFromString:yyyyMMdd];
    if (!date) return s;

    NSDateFormatter *out = [[NSDateFormatter alloc] init];
    out.locale = [NSLocale localeWithLocaleIdentifier:@"es"];
    out.dateFormat = @"EEEE";
    NSString *dayName = [[out stringFromDate:date] capitalizedString];
    out.dateFormat = @"dd-MM-yyyy";
    NSString *ddmmyyyy = [out stringFromDate:date];
    return [NSString stringWithFormat:@"%@ %@", dayName, ddmmyyyy];
}

-(void)processPeriodsFromArray:(NSArray *)ops {
    [datesItems removeAllObjects];
    [datesArray removeAllObjects];
    [duplicateArray removeAllObjects];

    for (int i = 0; i < (int)ops.count; i++) {
        if (![ops[i] isKindOfClass:[NSDictionary class]]) continue;
        NSDictionary *p = (NSDictionary *)ops[i];

        WorkerHolidayDatesVO *datesVO = [[WorkerHolidayDatesVO alloc] init];
        // Importante: formato "Lunes DD-MM-YYYY" para que getDuplicateDates y el cell de fechas funcionen
        datesVO.fec_ini = [self formatDateLegacy:[NSString stringWithFormat:@"%@", p[@"fec_ini"] ?: @""]];
        datesVO.fec_fin = [self formatDateLegacy:[NSString stringWithFormat:@"%@", p[@"fec_fin"] ?: @""]];
        datesVO.color = [NSString stringWithFormat:@"%@", p[@"color"] ?: @""];
        datesVO.color_marca = [NSString stringWithFormat:@"%@", p[@"color_marca"] ?: @""];
        datesVO.colorletra = [NSString stringWithFormat:@"%@", p[@"colorletra"] ?: @""];
        datesVO.num_dias = [NSString stringWithFormat:@"%@", p[@"num_dias"] ?: @"0"];
        NSNumber *iduStatus = p[@"idu_estatus"];
        datesVO.idu_estatus = [iduStatus isKindOfClass:[NSNumber class]] ? [iduStatus intValue] : 0;
        id folioRaw = p[@"idu_folio"];
        datesVO.idu_folio = [folioRaw isKindOfClass:[NSNumber class]] ? [(NSNumber *)folioRaw longLongValue] : [[NSString stringWithFormat:@"%@", folioRaw] longLongValue];
        datesVO.nom_estatus = [NSString stringWithFormat:@"%@", p[@"nom_estatus"] ?: @""];
        NSNumber *iduMarca = p[@"idu_marca"];
        datesVO.idu_marca = [iduMarca isKindOfClass:[NSNumber class]] ? [iduMarca intValue] : 0;
        // Observaciones / comentario del periodo (Android usa des_comentario o comments del OAS v2)
        id comentRaw = p[@"des_comentario"] ?: p[@"comments"];
        datesVO.des_comentario = (comentRaw && comentRaw != [NSNull null]) ? [NSString stringWithFormat:@"%@", comentRaw] : @"";
        // Fechas reales y medios días del periodo (absenceDates/halfDayDates del resumen)
        [WorkerHolidayWS applyRealDatesFromPeriod:p toDatesVO:datesVO];
        [datesItems addObject:datesVO];

        // Inicializar mes/año del label desde el primer período (formato esperado "Lunes DD-MM-YYYY")
        if (i == 0 && datesVO.fec_ini.length > 0) {
            NSArray *spaceParts = [datesVO.fec_ini componentsSeparatedByString:@" "];
            if (spaceParts.count >= 2) {
                NSArray *ddmmyy = [spaceParts[1] componentsSeparatedByString:@"-"];
                if (ddmmyy.count == 3) {
                    NSString *yearIni = ddmmyy[2];
                    NSString *monthIni = ddmmyy[1];
                    NSDateFormatter *f = [[NSDateFormatter alloc] init];
                    f.locale = [NSLocale localeWithLocaleIdentifier:@"es"];
                    [f setDateFormat:@"dd-MM-yyyy"];
                    if (_startCalendar && _monthToSend.length > 0 && _yearToSend.length > 0
                        && (![_monthToSend isEqualToString:monthIni] || ![_yearToSend isEqualToString:yearIni])) {
                        NSString *newDate = [NSString stringWithFormat:@"01-%@-%@", _monthToSend, _yearToSend];
                        _dateSelected = [f dateFromString:newDate];
                    } else {
                        _dateSelected = [f dateFromString:spaceParts[1]];
                    }
                    [f setDateFormat:@"MMMM"];
                    NSString *monthName = [f stringFromDate:_dateSelected];
                    _monthNameLabel.text = [monthName capitalizedString];
                    _yearnumberLabel.text = yearIni;
                }
            }
        }
    }

    [self getDuplicateDates:@"0"];
    [_datesTableView reloadData];
    if (_calendar) {
        _calendar.dataSource = self;
        _calendar.delegate = self;
        [_calendar reloadData];
    }

    // Mostrar lista o calendario según el modo activo (por defecto lista)
    if (_startCalendarView) {
        [_datesTableView setHidden:YES];
        [_calendar setHidden:NO];
        [_monthNameLabel setHidden:NO];
        [_yearnumberLabel setHidden:NO];
    } else {
        [_datesTableView setHidden:NO];
        [_calendar setHidden:YES];
        // Android no muestra el nombre del mes en el modo lista
        [_monthNameLabel setHidden:YES];
        [_yearnumberLabel setHidden:YES];
    }
}

-(void)managerCalendar:(NSString *)employeNumber option:(NSString *)optionNumber query:(NSString *)queryNumber managerNumber:(NSString *)managerNumber center:(NSString *)centersNumber replacementNumber:(NSString *)replacementNumber startDate:(NSString *)startDate endDate:(NSString *)endDate workerName:(NSString *)workerName monthNumber:(NSString *)monthNumber yearNumber:(NSString *)yearNumber typeRequest:(NSString *)typeRequest {
    [ManagerHolidaysWS managerCalendar:employeNumber option:optionNumber query:queryNumber managerNumber:managerNumber center:centersNumber replacementNumber:replacementNumber startDate:startDate endDate:endDate workerName:workerName monthNumber:monthNumber yearNumber:yearNumber typeRequest:(NSString *)typeRequest successBlock:^(id data) {
        BaseWSResponseVO *responseData = [Parser tryParseData:[data objectForKey:@"meta"] toObjectOfClass:[BaseWSResponseVO class]];
        if([responseData.status isEqualToString:@"ERROR"]){
            // ERROR
            NSMutableArray *result = [[data objectForKey:@"data"] objectForKey:@"response"];
            NSString *errorCode = [NSString stringWithFormat:@"%@", [result valueForKey:@"errorCode"]];
            [hud dismiss];
            [self presentViewController:[Alerts showNewAlertWithTitle:@"Alerta" andMessage:@"Servicio no disponible en este momento, intente más tarde" titleButton:@"Aceptar" setAcceptBlock:^{
                if ([errorCode isEqualToString:@"-6"]) {
                    LogOutHelper *navigation = [[LogOutHelper alloc] init];
                    [navigation logOutNavigation:self.navigationController];
                } else {
                    [self.navigationController popViewControllerAnimated:YES];
                }
            } btnCancel:NO andSetCancel:nil errorCode:errorCode whitFontSize:0] animated:YES completion:nil];
        } else {
            NSMutableArray *result = [[data objectForKey:@"data"] objectForKey:@"response"];
            NSMutableArray *results = [[NSMutableArray alloc] init];

            WorkerHolidayVO *holidayVO = [[WorkerHolidayVO alloc] init];
            holidayVO = [Parser tryParseData:result toObjectOfClass:[WorkerHolidayVO class]];
            
            _completeWorkerVO = holidayVO;
            
            float decisionDays =  holidayVO.num_decision;
            NSString *preDecisionDays = [NSString stringWithFormat:@"%.1f días", decisionDays];
            if ([preDecisionDays containsString:@".5"]) {
                _decisionDaysLabel.text = [NSString stringWithFormat:@"%.1f días", decisionDays];
            } else {
                _decisionDaysLabel.text = [NSString stringWithFormat:@"%.f días", decisionDays];
            }
            
            float numberOfDays =  holidayVO.num_decision + holidayVO.num_decisionanterior +  holidayVO.num_adicionales;
            NSString *preNumberOfDays = [NSString stringWithFormat:@"%.1f días", numberOfDays];
            if ([preNumberOfDays containsString:@".5"]) {
                [_numberOfDaysButton setTitle:[NSString stringWithFormat:@"%.1f días", numberOfDays] forState:UIControlStateNormal];
            } else {
                [_numberOfDaysButton setTitle:[NSString stringWithFormat:@"%.f días", numberOfDays] forState:UIControlStateNormal];
            }
            
            if (holidayVO.num_decisionanterior == 0) {
//                [_pendingDayslabel setHidden:YES];
                _pendingDaysHeight.constant = 0;
                _pendingDaysTextLabel.constant = 0;
                _pendingDaysTexteTop.constant = 0;
                _pendingDaysTop.constant = 0;
//                [_pendingDaysLine setHidden:YES];
            } else {
                float pendingDays =  holidayVO.num_decisionanterior;
                NSString *prependingDays = [NSString stringWithFormat:@"%.1f días", pendingDays];
                if ([prependingDays containsString:@".5"]) {
                    _pendingDaysLabel.text = [NSString stringWithFormat:@"%.1f días", pendingDays];
                } else {
                    _pendingDaysLabel.text = [NSString stringWithFormat:@"%.f días", pendingDays];
                }
            }
            
            if (holidayVO.num_diasautorizados) {
                _holidaysScheduleDaysHeight.constant = 15;
                _holidaysScheduleHeight.constant = 15;
                [_holidaysScheduleLabel setHidden:NO];
                [_holidaysScheduleDaysLabel setHidden:NO];
                
                
                float scheduleDaysAuto =  holidayVO.num_diasautorizados;
                NSString *scheduleDaysAutoDays = [NSString stringWithFormat:@"%.1f días", scheduleDaysAuto];
                if ([scheduleDaysAutoDays containsString:@".5"]) {
                    _holidaysScheduleDaysLabel.text = [NSString stringWithFormat:@"%.1f días", scheduleDaysAuto];
                } else {
                    _holidaysScheduleDaysLabel.text = [NSString stringWithFormat:@"%.f días", scheduleDaysAuto];
                }
            } else {
                _holidaysScheduleDaysHeight.constant = 0;
                _holidaysScheduleHeight.constant = 0;
                [_holidaysScheduleLabel setHidden:YES];
                [_holidaysScheduleDaysLabel setHidden:YES];
            }
            
            float additionalDays =  holidayVO.num_adicionales;
            NSString *preAdditionalDays = [NSString stringWithFormat:@"%.1f días", additionalDays];
            if ([preAdditionalDays containsString:@".5"]) {
                _additionalDaysLabel.text = [NSString stringWithFormat:@"%.1f días", additionalDays];
            } else {
                _additionalDaysLabel.text = [NSString stringWithFormat:@"%.f días", additionalDays];
            }
            
            float totalDays =  holidayVO.num_adicionalesagregadas;
            NSString *preTotalDays = [NSString stringWithFormat:@"%.1f días", totalDays];
            if ([preTotalDays containsString:@".5"]) {
                _totalDaysLabel.text = [NSString stringWithFormat:@"%.1f días", totalDays];
            } else {
                _totalDaysLabel.text = [NSString stringWithFormat:@"%.f días", totalDays];
            }
            
            _dateDaysLabel.text = [NSString stringWithFormat:@"%@", holidayVO.fec_primavacacional];
            // El summary del gerente no trae fec_primavacacional; se consulta el endpoint legacy por num_empleado del colaborador.
            [self loadPrimaVacacionalForWorker];
            
            _messageService = [NSString stringWithFormat:@"%@", holidayVO.des_mensaje];
            _instructionsMessage = [NSString stringWithFormat:@"%@", holidayVO.des_marca];
            _desConfig = [NSString stringWithFormat:@"%@", holidayVO.des_config];
            
            NSMutableArray *ops = [[[data objectForKey:@"data"] objectForKey:@"response"] objectForKey:@"periodos"];
            if (ops.count > 0) {
                float daysValue = 0;
                [holidayVO.periodos removeAllObjects];
                for(int i=0;i<ops.count;i++) {
                    WorkerHolidayDatesVO *datesVO = [[WorkerHolidayDatesVO alloc] init];
                    datesVO.fec_ini = [NSString stringWithFormat:@"%@", [ops[i] valueForKey:@"fec_ini"]];
                    datesVO.fec_fin = [NSString stringWithFormat:@"%@", [ops[i] valueForKey:@"fec_fin"]];
                    if (i == 0) {
                        NSArray *datesComponentsIni = [datesVO.fec_ini componentsSeparatedByString:@" "];
                        NSString *stringIni = datesComponentsIni[1];
                        NSArray *datesComponentsIniComp = [stringIni componentsSeparatedByString:@"-"];
                        NSString *yearIni = [Utils cleanCharacters:datesComponentsIniComp[2]];
                        NSString *monthIni = [Utils cleanCharacters:datesComponentsIniComp[1]];
                        NSDateFormatter *f = [[NSDateFormatter alloc] init];
                        f.locale = [NSLocale localeWithLocaleIdentifier:@"es"];
                        [f setDateFormat:@"dd-MM-yyyy"];
                        if (_startCalendar == YES) {
                            if ([_monthToSend isEqualToString:monthIni] && [_yearToSend isEqualToString:yearIni]) {
                                _dateSelected = [f dateFromString:stringIni];
                                [f setDateFormat:@"MMMM"];
                                NSString *monthName = [f stringFromDate:_dateSelected];
                                _monthNameLabel.text = [monthName capitalizedString];
                                _yearnumberLabel.text = yearIni;
                            } else {
                                NSString *newDateString = [NSString stringWithFormat:@"1-%@-%@", _monthToSend, _yearToSend];
                                _dateSelected = [f dateFromString:newDateString];
                                [f setDateFormat:@"MMMM"];
                                NSString *monthName = [f stringFromDate:_dateSelected];
                                _monthNameLabel.text = [monthName capitalizedString];
                                _yearnumberLabel.text = yearIni;
                            }
                        } else {
                            _dateSelected = [f dateFromString:stringIni];
                            [f setDateFormat:@"MMMM"];
                            NSString *monthName = [f stringFromDate:_dateSelected];
                            _monthNameLabel.text = [monthName capitalizedString];
                            _yearnumberLabel.text = yearIni;
                        }
                    }
                    datesVO.color = [NSString stringWithFormat:@"%@", [ops[i] valueForKey:@"color"]];
                    datesVO.color_marca = [NSString stringWithFormat:@"%@", [ops[i] valueForKey:@"color_marca"]];
                    datesVO.colorletra = [NSString stringWithFormat:@"%@", [ops[i] valueForKey:@"colorletra"]];
                    datesVO.num_dias = [NSString stringWithFormat:@"%@", [ops[i] valueForKey:@"num_dias"]];
                    NSNumber *iduStatus = [ops[i] valueForKey:@"idu_estatus"];
                    datesVO.idu_estatus = [iduStatus intValue];
                    NSNumber *iduFolio = [ops[i] valueForKey:@"idu_folio"];
                    datesVO.idu_folio = [iduFolio intValue];
                    NSString *status = [NSString stringWithFormat:@"%@", [ops[i] valueForKey:@"nom_estaus"]];
                    datesVO.nom_estatus = status;
                    datesVO.num_dias = [NSString stringWithFormat:@"%@", [ops[i] valueForKey:@"num_dias"]];
                    datesVO.num_dias = [NSString stringWithFormat:@"%@", [ops[i] valueForKey:@"num_dias"]];
                    datesVO.des_comentario = [NSString stringWithFormat:@"%@", [ops[i] valueForKey:@"des_comentario"]];
                    NSNumber *iduMark = [ops[i] valueForKey:@"idu_marca"];
                    datesVO.idu_marca = [iduMark intValue];
                    [WorkerHolidayWS applyRealDatesFromPeriod:ops[i] toDatesVO:datesVO];
                    daysValue = daysValue + [datesVO.num_dias floatValue];
                    NSArray *marks = [ops[i] objectForKey:@"ver_marca"];
                    NSMutableArray *markArray = [[NSMutableArray alloc] init];
                    if (marks.count > 0) {
                        NSMutableArray *addObjectForRango = [[NSMutableArray alloc] init];
                        for(int j=0;j<marks.count;j++) {
                            ManagerHolidayVO *workerList = [[ManagerHolidayVO alloc] init];
                            workerList.fotoperfil = [NSString stringWithFormat:@"%@", [marks[j] valueForKey:@"fotoperfil"]];
                            workerList.nom_empmarca = [NSString stringWithFormat:@"%@", [marks[j] valueForKey:@"nom_empmarca"]];
                            NSNumber *iduMarkList = [marks[j] valueForKey:@"num_empmarca"];
                            workerList.num_empmarca = [iduMarkList intValue];
                            [markArray addObject:workerList];
                            
                            if ([typeRequest isEqualToString:@"1"]) {
                                NSArray *rangoArray = [marks[j] valueForKey:@"rango_dias"];
                                for(int k=0;k<rangoArray.count;k++) {
                                    NSString *valueRango = [NSString stringWithFormat:@"%@", rangoArray[k]];
                                    int valueInteger = [valueRango intValue];
                                    [addObjectForRango addObject:[NSString stringWithFormat:@"%02d", valueInteger]];
                                }
                            }
                        }
                        datesVO.rango_dias = addObjectForRango;
                        datesVO.periodos = markArray;
                    }
                    [datesItems addObject: datesVO];
                }
                [_datesTableView reloadData];
                [_datesTableView setHidden:NO];
                [_datesTableView sizeToFit];
            }
            
            if ([typeRequest isEqualToString:@"1"]) {
                [_datesTableView setHidden:YES];
                NSLocale *locale = [[NSLocale alloc] initWithLocaleIdentifier:@"es_MX"];
                [_calendar setLocale:locale];
                _calendar.appearance.caseOptions = FSCalendarCaseOptionsHeaderUsesUpperCase;
                _calendar.appearance.caseOptions = FSCalendarCaseOptionsWeekdayUsesSingleUpperCase;
                _calendar.dataSource = self;
                _calendar.delegate = self;
                _calendar.layer.cornerRadius = 5;
                _calendar.today = nil;
                [self getDuplicateDates:typeRequest];
                [_calendar setHidden:NO];
            } else {
                [self getDuplicateDates:typeRequest];
            }
            
            dispatch_after(dispatch_time(DISPATCH_TIME_NOW, (int64_t)(1.0 * NSEC_PER_SEC)), dispatch_get_main_queue(), ^{
                [_workerView setHidden:NO];
                [hud dismiss];
            });
        }
    } errorBlock:^(id error) {
        [hud dismiss];
        [self presentViewController:[Alerts showNewAlertWithTitle:@"Alerta" andMessage:@"Servicio no disponible en este momento, intente más tarde" titleButton:@"Aceptar" setAcceptBlock:^{
                   [self backNavigation];
        } btnCancel:NO andSetCancel:nil errorCode:nil whitFontSize:0] animated:YES completion:nil];
    }];
}

-(void)backNavigation {
    UserVO *user = [SimplePersistance GetUserInfo];
    if(user.beneficiosDesdeMenu) {
        LogOutHelper *navigation = [[LogOutHelper alloc] init];
        [navigation backNavigationForMenu:self.navigationController];
    } else {
        [self.navigationController popViewControllerAnimated:YES];
    }
}

#pragma mark - TableView Delegates
//DELGADOS DE TABLEVIEW

- (NSInteger)tableView:(nonnull UITableView *)tableView numberOfRowsInSection:(NSInteger)section {
    return 1;
}

-(NSInteger)numberOfSectionsInTableView:(UITableView *)tableView {
    return datesItems.count;
}

-(CGFloat)tableView:(UITableView *)tableView heightForRowAtIndexPath:(NSIndexPath *)indexPath {
    WorkerHolidayDatesVO *datesdetailVO = datesItems[indexPath.section];
    if ([datesdetailVO.color isEqualToString:@""] || datesdetailVO.color == nil) {
        return 85;
    } else {
        return 130;
    }
}

-(UIView*)tableView:(UITableView *)tableView viewForHeaderInSection:(NSInteger)section {
    return nil;
}

-(CGFloat)tableView:(UITableView *)tableView heightForHeaderInSection:(NSInteger)section {
    return 10.0;
}

-(CGFloat)tableView:(UITableView *)tableView heightForFooterInSection:(NSInteger)section {
    return CGFLOAT_MIN;
}

-(UIView *)tableView:(UITableView *)tableView viewForFooterInSection:(NSInteger)section {
    return nil;
}

-(UITableViewCell *)tableView:(UITableView *)tableView cellForRowAtIndexPath:(NSIndexPath *)indexPath {
    return [self getCellForTableView:indexPath.section withTableView:tableView];
}

//Configuracion de la celda
-(UITableViewCell *)getCellForTableView:(NSInteger)position withTableView:(UITableView *)tableView {
    [tableView registerNib:[UINib nibWithNibName:@"HolidayDatesTableViewCell" bundle:[NSBundle mainBundle]] forCellReuseIdentifier:CELL_LIST_ID];
    HolidayDatesTableViewCell *listCell = [tableView dequeueReusableCellWithIdentifier:CELL_LIST_ID];
    if(!listCell) {
        listCell = [[HolidayDatesTableViewCell alloc]initWithStyle:UITableViewCellStyleDefault reuseIdentifier:CELL_LIST_ID];
    }
    listCell.selectionStyle = UITableViewCellSelectionStyleNone;
    WorkerHolidayDatesVO *datesdetailVO = datesItems[position];
    NSString *startDate = [NSString stringWithFormat:@"%@", datesdetailVO.fec_ini];
    listCell.startDateLabel.text = [NSString stringWithFormat:@"%@", startDate];
    NSString *endDate = [NSString stringWithFormat:@"%@", datesdetailVO.fec_fin];
    listCell.endDateLabel.text = [NSString stringWithFormat:@"%@", endDate];
    NSString *numDias = [NSString stringWithFormat:@"%@ días", datesdetailVO.num_dias];
    float preNumDias = [numDias floatValue];
    if ([numDias containsString:@".5"]) {
        numDias = [NSString stringWithFormat:@"%.1f días", preNumDias];
    } else {
        numDias = [NSString stringWithFormat:@"%.f días", preNumDias];
    }
    
    listCell.holidaysLabel.text = [NSString stringWithFormat:@"%@",numDias];
    [listCell.selectImage setHidden:YES];
    [listCell.statusLabel setHidden:YES];
    [listCell.infoButton setHidden:YES];
    if (datesdetailVO.idu_marca == 1) {
        [listCell.markLabel setHidden: NO];
        [_spliceLabel setHidden:NO];
    } else {
        [listCell.markLabel setHidden: YES];
        [_spliceLabel setHidden:YES];
    }
    
    listCell.statusLabel.text = datesdetailVO.nom_estatus;
    [listCell.statusLabel setHidden:NO];
    listCell.statusLabel.backgroundColor = [Utils colorWithHexString:datesdetailVO.color];
    listCell.statusLabel.clipsToBounds = YES;
    listCell.statusLabel.layer.cornerRadius = listCell.statusLabel.bounds.size.height / 2;
    listCell.statusLabel.textColor = [Utils colorWithHexString:datesdetailVO.colorletra];
    [listCell.infoButton setImage:[UIImage imageNamed:@"ic_alert"] forState:UIControlStateNormal];
    [listCell.infoButton setHidden:NO];
    [listCell.infoButton setUserInteractionEnabled:NO];
    // Ícono más chico (~70% del tamaño original)
    listCell.infoButton.transform = CGAffineTransformMakeScale(0.7, 0.7);

    // Separar visualmente "Autorizada"/icono de "Fecha inicio": pill un poco arriba, fechas un poco abajo
    listCell.statusLabel.transform = CGAffineTransformMakeTranslation(0, -4);
    listCell.startDateLabel.transform = CGAffineTransformMakeTranslation(0, 10);
    listCell.endDateLabel.transform = CGAffineTransformMakeTranslation(0, 10);
    listCell.holidaysLabel.transform = CGAffineTransformMakeTranslation(0, 10);

    // Estilo Android: fondo blanco con borde gris, sin sombra, esquinas suaves
    listCell.selectionStyle = UITableViewCellSelectionStyleNone;
    listCell.backgroundColor = [UIColor clearColor];
    listCell.contentView.backgroundColor = [UIColor colorNamed:@"Background body"];
    listCell.contentView.layer.cornerRadius = 8;
    listCell.contentView.layer.borderWidth = 1.0;
    listCell.contentView.layer.borderColor = [UIColor colorWithRed:0.78 green:0.78 blue:0.78 alpha:1.0].CGColor;
    listCell.contentView.layer.masksToBounds = YES;
    listCell.layer.shadowOpacity = 0;
    listCell.layer.cornerRadius = 0;
    listCell.clipsToBounds = NO;

    return listCell;
}

-(void)tableView:(UITableView *)tableView didSelectRowAtIndexPath:(NSIndexPath *)indexPath {
    if (_checkCalendarService == YES) {
        WorkerHolidayDatesVO *holidayVO = datesItems[indexPath.section];
        HolidaysCalendarViewController *navigation = [[HolidaysCalendarViewController alloc]initWithNibName:@"HolidaysCalendarViewController" bundle:[NSBundle mainBundle]];
        navigation.workerVO = holidayVO;
        navigation.workerNumberVO = _workerVO;
        navigation.completeWorkerVO = _completeWorkerVO;
        navigation.duplicateItemsAll = duplicateArray;
        navigation.messageSend = _messageService;
        navigation.instructionsMessage = _instructionsMessage;
        navigation.desConfig = _desConfig;
        [self.navigationController pushViewController:navigation animated:YES];
    } else {
        currentIndexPath = indexPath;
        _checkCalendarService = YES;
        _goToDetail = YES;
        hud = [[YBHud alloc] initWithHudType:DGActivityIndicatorAnimationTypeBallBeat andText:@"Cargando"];
        [hud showInView:self.view animated:YES];
        WorkerHolidayDatesVO *datesdetailVO = datesItems[indexPath.section];
        // fec_ini llega como "Lunes DD-MM-YYYY"; al dividir por "-" → [0]="Lunes DD", [1]="MM", [2]="YYYY"
        NSArray *datesComponentsIni = [datesdetailVO.fec_ini componentsSeparatedByString:@"-"];
        if (datesComponentsIni.count == 3) {
            _yearToSend = [Utils cleanCharacters:datesComponentsIni[2]];
            _monthToSend = [Utils cleanCharacters:datesComponentsIni[1]];
            _monthStringActual = _monthToSend;
            _yearStringActual = _yearToSend;
        }
        [self startService];
    }
}

//DETALLE DE FECHA
-(void)sendToDetail:(NSIndexPath*)savedIndexPath {
    [_datesTableView setHidden:NO];
    [_calendar setHidden:YES];
    WorkerHolidayDatesVO *holidayVO = datesItems[savedIndexPath.section];
    HolidaysCalendarViewController *navigation = [[HolidaysCalendarViewController alloc]initWithNibName:@"HolidaysCalendarViewController" bundle:[NSBundle mainBundle]];
    navigation.workerVO = holidayVO;
    navigation.workerNumberVO = _workerVO;
    navigation.completeWorkerVO = _completeWorkerVO;
    navigation.duplicateItemsAll = duplicateArray;
    navigation.messageSend = _messageService;
    navigation.instructionsMessage = _instructionsMessage;
    navigation.desConfig = _desConfig;
    [self.navigationController pushViewController:navigation animated:YES];
}

//CAMBIO DE VISTA PARA LAS FECHAS
- (void)calendarCurrentPageDidChange:(FSCalendar *)calendar {
    ////NSLog(@"CAMBIO MES");
    [hud dismiss];
    NSDateFormatter *formatter = [[NSDateFormatter alloc] init];
    formatter.locale = [NSLocale localeWithLocaleIdentifier:@"es"];
    [formatter setDateFormat:@"yyyy"];
    NSString *year = [formatter stringFromDate:calendar.currentPage];
    [formatter setDateFormat:@"MM"];
    NSString *monthNumber = [NSString stringWithFormat:@"%@", [formatter stringFromDate:calendar.currentPage]];
    
    for (int i = 1; i < datesArray.count; ++i) {
        NSString *checkDate = [NSString stringWithFormat:@"%@", datesArray[i]];
        NSArray *datesComponentsIniComp = [checkDate componentsSeparatedByString:@"-"];
        NSString *yearIni = [Utils cleanCharacters:datesComponentsIniComp[2]];
        NSString *monthIni = [Utils cleanCharacters:datesComponentsIniComp[1]];
        if ([yearIni isEqualToString:year]) {
            if ([monthIni isEqualToString:monthNumber]) {
                [_calendar setHidden:YES];
                [datesItems removeAllObjects];
                [_datesTableView reloadData];
                [duplicateArray removeAllObjects];
                hud = [[YBHud alloc] initWithHudType:DGActivityIndicatorAnimationTypeBallBeat andText:@"Cargando"];
                [hud showInView:self.view animated:YES];
                _yearToSend = year;
                _monthToSend = monthNumber;
                _monthStringActual = monthNumber;
                _yearStringActual = year;
                [self startService];
                [_mainScroll setScrollEnabled:YES];
                [_datesTableView setHidden:YES];
                break;
            }
        }
    }
    _startCalendar = YES;
    [formatter setDateFormat:@"MMMM"];
    NSString *monthName = [formatter stringFromDate:calendar.currentPage];
    _monthNameLabel.text = [monthName capitalizedString];
    _yearnumberLabel.text = year;
}

- (void)selectedDates:(NSMutableDictionary *)dates {
    calendarData = dates;
    dispatch_after(dispatch_time(DISPATCH_TIME_NOW, (int64_t)(0.5 * NSEC_PER_SEC)), dispatch_get_main_queue(), ^{
        // El tipo de vacaciones ya se eligió antes de abrir el calendario.
        CommentModalViewController *navigation = [[CommentModalViewController alloc]initWithNibName:@"CommentModalViewController" bundle:[NSBundle mainBundle]];
        navigation.modalPresentationStyle = UIModalPresentationFullScreen;
        navigation.modalPresentationStyle = UIModalPresentationCustom;
        navigation.delegate = self;
        navigation.type = @"1";
        [self presentViewController:navigation animated:YES completion:nil];
    });
}

-(void)calendarAutorization:(NSString *)comment {
    hud = [[YBHud alloc] initWithHudType:DGActivityIndicatorAnimationTypeBallBeat andText:@"Cargando"];
    [hud showInView:self.view animated:YES];

    // 1) Expandir periodos (formato legacy yyyymmdd) a días individuales con duration/tipo/turno (formato OAS v2)
    NSDateFormatter *f = [[NSDateFormatter alloc] init];
    f.dateFormat = @"yyyy-MM-dd";
    f.locale = [NSLocale localeWithLocaleIdentifier:@"en_US_POSIX"];

    NSMutableArray *combined = [[NSMutableArray alloc] init];
    NSMutableArray *ops = [calendarData objectForKey:@"periodos"];
    for (NSDictionary *p in ops) {
        if (![p isKindOfClass:[NSDictionary class]]) continue;
        NSString *fecIni = [NSString stringWithFormat:@"%@", p[@"fec_ini"] ?: @""];
        NSString *fecFin = [NSString stringWithFormat:@"%@", p[@"fec_fin"] ?: @""];
        NSNumber *numDiasNum = p[@"num_dias"];
        double numDias = [numDiasNum isKindOfClass:[NSNumber class]] ? [numDiasNum doubleValue] : 0;
        if (fecIni.length < 8 || fecFin.length < 8) continue;
        NSString *startStr = [NSString stringWithFormat:@"%@-%@-%@", [fecIni substringWithRange:NSMakeRange(0,4)], [fecIni substringWithRange:NSMakeRange(4,2)], [fecIni substringWithRange:NSMakeRange(6,2)]];
        NSString *endStr = [NSString stringWithFormat:@"%@-%@-%@", [fecFin substringWithRange:NSMakeRange(0,4)], [fecFin substringWithRange:NSMakeRange(4,2)], [fecFin substringWithRange:NSMakeRange(6,2)]];
        NSDate *start = [f dateFromString:startStr];
        NSDate *end = [f dateFromString:endStr];
        if (!start || !end) continue;

        NSCalendar *cal = [NSCalendar calendarWithIdentifier:NSCalendarIdentifierGregorian];
        NSDate *cursor = start;
        while ([cursor compare:end] != NSOrderedDescending) {
            NSString *dateStr = [f stringFromDate:cursor];
            NSDictionary *entry;
            if (numDias == 0.5 && [cursor isEqualToDate:start] && [start isEqualToDate:end]) {
                entry = @{@"nsdate": cursor, @"date": dateStr, @"duration": @(0.5), @"tipo": @"v", @"turno": @"Vespertino"};
            } else {
                entry = @{@"nsdate": cursor, @"date": dateStr, @"duration": @(1.0), @"tipo": @"c", @"turno": @"Completo"};
            }
            [combined addObject:entry];
            cursor = [cal dateByAddingUnit:NSCalendarUnitDay value:1 toDate:cursor options:0];
        }
    }

    if (combined.count == 0) {
        [hud dismiss];
        [self presentViewController:[Alerts showNewAlertWithTitle:@"Atención" andMessage:@"No se pudo procesar las fechas seleccionadas" titleButton:@"Aceptar" setAcceptBlock:nil btnCancel:NO andSetCancel:nil errorCode:nil whitFontSize:0] animated:YES completion:nil];
        return;
    }

    // Validación: días solicitados no pueden exceder los disponibles del colaborador
    float availableDays = _completeWorkerVO.num_totalvacaciones - _completeWorkerVO.num_diasagendados;
    float requestedDays = 0;
    for (NSDictionary *item in combined) requestedDays += [item[@"duration"] floatValue];
    if (requestedDays > availableDays) {
        [hud dismiss];
        NSString *availStr = [[NSString stringWithFormat:@"%.1f", availableDays] hasSuffix:@".5"]
            ? [NSString stringWithFormat:@"%.1f", availableDays]
            : [NSString stringWithFormat:@"%.0f", availableDays];
        NSString *msg = [NSString stringWithFormat:@"El colaborador solo cuenta con %@ días disponibles. No puedes solicitar más.", availStr];
        [self presentViewController:[Alerts showNewAlertWithTitle:@"Atención" andMessage:msg titleButton:@"Aceptar" setAcceptBlock:nil btnCancel:NO andSetCancel:nil errorCode:nil whitFontSize:0] animated:YES completion:nil];
        return;
    }

    // 2) Ordenar por fecha
    [combined sortUsingComparator:^NSComparisonResult(NSDictionary *a, NSDictionary *b) {
        return [a[@"date"] compare:b[@"date"]];
    }];

    // 3) Agrupar por días consecutivos (igual que los otros flujos)
    NSCalendar *cal = [NSCalendar calendarWithIdentifier:NSCalendarIdentifierGregorian];
    NSMutableArray<NSMutableArray*> *groups = [NSMutableArray array];
    NSMutableArray *currentGroup = [NSMutableArray array];
    NSDate *prevDate = nil;
    for (NSDictionary *item in combined) {
        NSDate *date = item[@"nsdate"];
        if (prevDate != nil) {
            NSDateComponents *diff = [cal components:NSCalendarUnitDay fromDate:prevDate toDate:date options:0];
            if (diff.day > 1) {
                if (currentGroup.count > 0) { [groups addObject:currentGroup]; currentGroup = [NSMutableArray array]; }
            }
        }
        NSDictionary *entry = @{@"date": item[@"date"], @"duration": item[@"duration"],
                                @"tipo": item[@"tipo"], @"turno": item[@"turno"]};
        [currentGroup addObject:entry];
        prevDate = date;
    }
    if (currentGroup.count > 0) [groups addObject:currentGroup];
    if (groups.count == 0) { [hud dismiss]; return; }

    [self sendWorkerVacationGroupsAtIndex:0 fromGroups:groups comment:comment];
}

// Envía cada grupo de días consecutivos como un POST /vacations (xapi v2) — mismo patrón que ManagerWorkersDetailDays.
-(void)sendWorkerVacationGroupsAtIndex:(NSUInteger)index fromGroups:(NSArray<NSArray*>*)groups comment:(NSString *)comment {
    NSString *personId = _workerVO.personId ?: @"";
    NSString *assignmentId = _workerVO.assignmentId ?: @"";
    NSString *legalEntityId = _workerVO.legalEntityId ?: @"";
    // Opcionales para las notificaciones: managerId (personId del gerente logueado) y employeeName.
    NSString *managerPersonId = [[NSUserDefaults standardUserDefaults] stringForKey:@"HOLIDAYS_MANAGER_PERSON_ID"] ?: @"";
    NSString *managerId = managerPersonId.length > 0 ? managerPersonId : ([[NSUserDefaults standardUserDefaults] stringForKey:@"HOLIDAYS_PERSON_ID"] ?: @"");
    NSString *employeeName = _workerVO.nom_empleado ?: @"";
    // Flujo gerente: managerName + createdBy=="MANAGER" hacen que Oracle autorice en automático.
    NSString *managerName = [Colaborador sharedInstance].nombrecolaborador ?: @"";
    NSString *createdBy = @"MANAGER";

    if (index == 0) {
        _approvalJobIds = [NSMutableArray array];
        _approvalNotStarted = NO;
    }

    [WorkerHolidayWS createVacationForPersonId:personId assignmentId:assignmentId legalEntityId:legalEntityId dates:groups[index] absenceTypeId:_selectedAbsenceTypeId comments:comment managerId:managerId employeeName:employeeName managerName:managerName createdBy:createdBy successBlock:^(id data) {
        dispatch_async(dispatch_get_main_queue(), ^{
            BaseWSResponseVO *meta = [Parser tryParseData:[data objectForKey:@"meta"] toObjectOfClass:[BaseWSResponseVO class]];
            if ([meta.status isEqualToString:@"ERROR"]) {
                [hud dismiss];
                NSString *apiMsg = [Utils extractVacationsErrorMessage:data];
                NSString *errMsg = (apiMsg.length > 0) ? apiMsg : @"No se pudo solicitar las vacaciones, intente más tarde";
                [self presentViewController:[Alerts showNewAlertWithTitle:@"Alerta" andMessage:errMsg titleButton:@"Aceptar" setAcceptBlock:nil btnCancel:NO andSetCancel:nil errorCode:nil whitFontSize:0] animated:YES completion:nil];
                return;
            }
            BOOL notStarted = NO;
            [ManagerHolidaysWS collectAutoApprovalJobFromResponse:data jobIds:self.approvalJobIds notStarted:&notStarted];
            if (notStarted) self.approvalNotStarted = YES;

            NSUInteger next = index + 1;
            if (next < groups.count) {
                [self sendWorkerVacationGroupsAtIndex:next fromGroups:groups comment:comment];
                return;
            }
            // La vacación ya se creó; la autorización automática corre en segundo plano en Oracle. Se espera a
            // que termine (loader máx. 15 s) para que al regresar ya aparezca autorizada (igual que Android).
            [ManagerHolidaysWS waitForAutoApprovalJobs:self.approvalJobIds notStarted:self.approvalNotStarted defaultMessage:@"Solicitud de vacaciones enviada correctamente." completion:^(NSString *message) {
                [hud dismiss];
                [self presentViewController:[Alerts showNewAlertWithTitle:@"Atención" andMessage:message titleButton:@"Aceptar" setAcceptBlock:^{
                    [self.navigationController popViewControllerAnimated:YES];
                } btnCancel:NO andSetCancel:nil errorCode:nil whitFontSize:0] animated:YES completion:nil];
            }];
        });
    } errorBlock:^(id error) {
        dispatch_async(dispatch_get_main_queue(), ^{
            [hud dismiss];
            NSString *apiMsg = [Utils extractVacationsErrorMessage:error];
            NSString *errMsg = (apiMsg.length > 0) ? apiMsg : @"Servicio no disponible en este momento, intente más tarde";
            [self presentViewController:[Alerts showNewAlertWithTitle:@"Alerta" andMessage:errMsg titleButton:@"Aceptar" setAcceptBlock:nil btnCancel:NO andSetCancel:nil errorCode:nil whitFontSize:0] animated:YES completion:nil];
        });
    }];
}

-(void)managerHoliday:(NSString *)employeNumber option:(NSString *)optionNumber center:(NSString *)centersNumber managerNumber:(NSString *)managerNumber replacementNumber:(NSString *)replacementNumber status:(NSString *)status workerName:(NSString *)workerName iduAutorization:(NSString *)iduAutorization comments:(NSString *)comments dates:(NSMutableArray*)dates {
    [ManagerHolidaysWS managerHolidayRejectAndAutorization:employeNumber option:optionNumber center:centersNumber managerNumber:managerNumber replacementNumber:replacementNumber status:status workerName:workerName iduAutorization:iduAutorization comments:comments dates:dates successBlock:^(id data) {
        BaseWSResponseVO *responseData = [Parser tryParseData:[data objectForKey:@"meta"] toObjectOfClass:[BaseWSResponseVO class]];
        if([responseData.status isEqualToString:@"ERROR"]){
            // ERROR
            NSMutableArray *result = [[data objectForKey:@"data"] objectForKey:@"response"];
            NSString *errorCode = [NSString stringWithFormat:@"%@", [result valueForKey:@"errorCode"]];
            [hud dismiss];
            [self presentViewController:[Alerts showNewAlertWithTitle:@"Alerta" andMessage:@"Servicio no disponible en este momento, intente más tarde" titleButton:@"Aceptar" setAcceptBlock:^{
                if ([errorCode isEqualToString:@"-6"]) {
                    LogOutHelper *navigation = [[LogOutHelper alloc] init];
                    [navigation logOutNavigation:self.navigationController];
                }else{
                    [self.navigationController popViewControllerAnimated:YES];
                }
            } btnCancel:NO andSetCancel:nil errorCode:errorCode whitFontSize:0] animated:YES completion:nil];
        } else {
            NSMutableArray *result = [[data objectForKey:@"data"] objectForKey:@"response"];
            NSString *message = [NSString stringWithFormat:@"%@", [result valueForKey:@"des_mensaje"]];
            dispatch_async(dispatch_get_main_queue(), ^(void) {
                AlertWithdrawSavingsViewController *alertPrint = [[AlertWithdrawSavingsViewController alloc] initWithNibName:@"AlertWithdrawSavingsViewController" bundle:[NSBundle mainBundle]];
                [alertPrint restartView];
                alertPrint.modalPresentationStyle = UIModalPresentationFullScreen;
                alertPrint.modalPresentationStyle = UIModalPresentationCustom;
                [self presentViewController:alertPrint animated:YES completion:nil];
                if ([optionNumber isEqualToString:@"14"]) {
                    [alertPrint setAcceptBlock:^{[self.navigationController popViewControllerAnimated:YES];}];
                } else {
                    [alertPrint setAcceptBlock:^{[self dismissViewControllerAnimated:YES completion:nil];}];
                }
                [alertPrint hideTexts];
                alertPrint.messageLabel.text = message;
                [alertPrint.okButton setTitle:@"Aceptar" forState:UIControlStateNormal];
                UIFont *font = alertPrint.messageLabel.font;
                if (IS_IPHONE_5) {
                    alertPrint.messageLabel.font = [font fontWithSize:13];
                } else {
                    alertPrint.messageLabel.font = [font fontWithSize:15];
                }
                [hud dismiss];
            });
            dispatch_after(dispatch_time(DISPATCH_TIME_NOW, (int64_t)(1.0 * NSEC_PER_SEC)), dispatch_get_main_queue(), ^{
                [hud dismiss];
            });
        }
    } errorBlock:^(id error) {
        [hud dismiss];
        [self presentViewController:[Alerts showNewAlertWithTitle:@"Alerta" andMessage:@"Servicio no disponible en este momento, intente más tarde" titleButton:@"Aceptar" setAcceptBlock:^{
            [self backNavigation];
        } btnCancel:NO andSetCancel:nil errorCode:nil whitFontSize:0] animated:YES completion:nil];
    }];
}


//DUPLICADOS
-(void)getDuplicateDates:(NSString*)type {
    // Medio día: solo si en todos los periodos que lo incluyen es medio día (se pinta solo con borde)
    NSMutableSet *fullDays = [[NSMutableSet alloc] init];
    NSMutableSet *halfDays = [[NSMutableSet alloc] init];
    for(int i=0;i<datesItems.count;i++) {
        WorkerHolidayDatesVO *datesVO = datesItems[i];
        NSArray *periodHalfDays = [WorkerHolidayWS halfDaysOfPeriod:datesVO format:@"dd-MM-yyyy"];
        for (NSString *periodDay in [WorkerHolidayWS realDaysOfPeriod:datesVO format:@"dd-MM-yyyy"]) {
            if ([periodHalfDays containsObject:periodDay]) {
                [halfDays addObject:periodDay];
            } else {
                [fullDays addObject:periodDay];
            }
        }
    }
    [halfDays minusSet:fullDays];
    halfDatesArray = [NSMutableArray arrayWithArray:[halfDays allObjects]];

    if (![type isEqualToString:@"1"]) {
        for(int i=0;i<datesItems.count;i++) {
        WorkerHolidayDatesVO *datesVO = datesItems[i];
        // Solo las fechas reales del periodo (un periodo reagendado puede tener huecos, ej. 13 y 18);
        // sin ese dato todo el rango, incluido el último día.
        [datesArray addObjectsFromArray:[WorkerHolidayWS realDaysOfPeriod:datesVO format:@"dd-MM-yyyy"]];
        
        NSDateFormatter *dateFormatter = [NSDateFormatter new];
        dateFormatter.dateFormat = @"dd-MM-yyyy";
        NSArray *sortedArray = [datesArray sortedArrayUsingComparator:^(NSString *string1, NSString *string2) {
            NSDate *date1 = [dateFormatter dateFromString:string1];
            NSDate *date2 = [dateFormatter dateFromString:string2];

            return [date1 compare:date2];
        }];
        
        [datesArray removeAllObjects];
        datesArray = [NSMutableArray arrayWithArray:sortedArray];
        }
        } else {
            for(int i=0;i<datesItems.count;i++) {
                WorkerHolidayDatesVO *datesVO = datesItems[i];
                if (datesVO.rango_dias > 0) {
                for (int i = 1; i < datesArray.count; ++i) {
                    NSString *checkDate = [NSString stringWithFormat:@"%@", datesArray[i]];
                    NSString *checkDay = [checkDate substringToIndex:2];
                    if ([datesVO.rango_dias containsObject:checkDay]) {
                        [duplicateArray addObject:checkDate];
                    }
                }
            }
            }
            if (_goToDetail != YES) {
                [_calendar setCurrentPage:_dateSelected];
                [_calendar reloadData];
            }
        }

    if (_goToDetail == YES) {
        [_calendar setHidden:YES];
        [self sendToDetail:currentIndexPath];
    }
}

//DELEGADOS DE CALENDARIO MINIMOS Y MAXIMOS

- (NSDate *)minimumDateForCalendar:(FSCalendar *)calendar {
    NSDate *currentYear=[[NSDate alloc]init];
    currentYear=[NSDate date];
    NSDateFormatter *formatter1 = [[NSDateFormatter alloc] init];
    [formatter1 setDateFormat:@"yyyy"];
    NSString *currentYearString = [formatter1 stringFromDate:currentYear];
    
    //Get first date of current year
    NSString *firstDateString=[NSString stringWithFormat:@"01-01-%@",currentYearString];
    NSDateFormatter *formatter2 = [[NSDateFormatter alloc] init];
    
    [formatter2 setDateFormat:@"dd-MM-yyyy"];
    NSDate *firstDate = [[NSDate alloc]init];
    firstDate = [formatter2 dateFromString:firstDateString];
    
    return firstDate;
}

- (NSDate *)maximumDateForCalendar:(FSCalendar *)calendar {
    _dateFormatter1.dateFormat = @"dd-MM-yyyy";
    NSString *today = [NSString stringWithFormat:@"%@", [datesArray lastObject]];
    return [self.dateFormatter1 dateFromString:today];
}

- (void)calendar:(FSCalendar *)calendar boundingRectWillChange:(CGRect)bounds animated:(BOOL)animated {
    // Do other updates here
    [self.view layoutIfNeeded];
}

- (UIColor *)calendar:(FSCalendar *)calendar appearance:(FSCalendarAppearance *)appearance fillDefaultColorForDate:(NSDate *)date {
    NSDateFormatter *formatter = [[NSDateFormatter alloc] init];
    formatter.locale = [NSLocale localeWithLocaleIdentifier:@"es"];
    [formatter setDateFormat:@"yyyy"];
    NSString *year = [formatter stringFromDate:date];
    [formatter setDateFormat:@"dd"];
    NSString *day = [formatter stringFromDate:date];
    
    [formatter setDateFormat:@"MM"];
    NSString *monthNumber = [NSString stringWithFormat:@"%@", [formatter stringFromDate:date]];
    //    NSString *idInOut = [NSString stringWithFormat:@"%d", _idDay];
    //    if ([idInOut isEqualToString:@"0"]) {
    NSString *futureString = [NSString stringWithFormat:@"%@-%@-%@", day, monthNumber, year];
    
    if ([halfDatesArray containsObject:futureString]) {
        // Medio día: sin relleno, solo borde (ver borderDefaultColorForDate)
        return nil;
    } else if ([duplicateArray containsObject:futureString]) {
        return [UIColor colorWithRed:(255/255.f) green:(130/255.f) blue:(86/255.f) alpha:1.0];
    } else if ([datesArray containsObject:futureString]) {
        return [UIColor colorWithRed:(109/255.f) green:(195/255.f) blue:(16/255.f) alpha:1.0];
    } else {
        return nil;
    }
}

// Medio día: círculo solo con borde, verde o melón si hay empalme (igual que en el selector de fechas de Android)
- (UIColor *)calendar:(FSCalendar *)calendar appearance:(FSCalendarAppearance *)appearance borderDefaultColorForDate:(NSDate *)date {
    NSDateFormatter *formatter = [[NSDateFormatter alloc] init];
    formatter.locale = [NSLocale localeWithLocaleIdentifier:@"en_US_POSIX"];
    [formatter setDateFormat:@"dd-MM-yyyy"];
    NSString *futureString = [formatter stringFromDate:date];
    if (![halfDatesArray containsObject:futureString] || ![datesArray containsObject:futureString]) {
        return nil;
    } else if ([duplicateArray containsObject:futureString]) {
        return [UIColor colorWithRed:(255/255.f) green:(130/255.f) blue:(86/255.f) alpha:1.0];
    } else {
        return [UIColor colorWithRed:(109/255.f) green:(195/255.f) blue:(16/255.f) alpha:1.0];
    }
}

- (void)calendar:(FSCalendar *)calendar willDisplayCell:(FSCalendarCell *)cell forDate:(NSDate *)date atMonthPosition:(FSCalendarMonthPosition)monthPosition {
    // Borde más visible para el medio día
    cell.shapeLayer.lineWidth = 2.0;
}

- ( UIColor *)calendar:(FSCalendar *)calendar appearance:(FSCalendarAppearance *)appearance titleDefaultColorForDate:(NSDate *)date {
    
    NSDateFormatter *formatter = [[NSDateFormatter alloc] init];
    formatter.locale = [NSLocale localeWithLocaleIdentifier:@"es"];
    [formatter setDateFormat:@"yyyy"];
    NSString *year = [formatter stringFromDate:date];
    [formatter setDateFormat:@"dd"];
    NSString *day = [formatter stringFromDate:date];
    
    [formatter setDateFormat:@"MM"];
    NSString *monthNumber = [NSString stringWithFormat:@"%@", [formatter stringFromDate:date]];
    //    NSString *idInOut = [NSString stringWithFormat:@"%d", _idDay];
    //    if ([idInOut isEqualToString:@"0"]) {
    NSString *futureString = [NSString stringWithFormat:@"%@-%@-%@", day, monthNumber, year];
    
    
    NSDate *now = [NSDate date];
    _dateFormatter1 = [[NSDateFormatter alloc] init];
    formatter.locale = [NSLocale localeWithLocaleIdentifier:@"es"];
    [formatter setDateFormat:@"yyyy"];
    NSString *yearNow = [formatter stringFromDate:now];
    [formatter setDateFormat:@"dd"];
    NSString *dayNow = [formatter stringFromDate:now];
    [formatter setDateFormat:@"MM"];
    NSString *monthNumberNow = [NSString stringWithFormat:@"%@", [formatter stringFromDate:now]];
    NSString * todayDayString = [NSString stringWithFormat:@"%@/%@/%@", yearNow, monthNumberNow, dayNow];
    NSArray *todayArray = [todayDayString componentsSeparatedByString:@"/"];
    NSString *todayDay = [NSString stringWithFormat:@"%@", todayArray[2]];
    NSString *todayMonth = [NSString stringWithFormat:@"%@", todayArray[1]];
    NSString *todayYear = [NSString stringWithFormat:@"%@", todayArray[0]];
    
    todayDay = [todayDay stringByReplacingOccurrencesOfString:@"/" withString:@""];
    todayMonth = [todayMonth stringByReplacingOccurrencesOfString:@"/" withString:@""];
    todayYear = [todayYear stringByReplacingOccurrencesOfString:@"/" withString:@""];
    
    NSString *totalToday = [NSString stringWithFormat:@"%@%@%@", todayYear, todayMonth, todayDay];
    int totalTodayNumber = [totalToday intValue];
    
    NSArray *preDate = [[NSString stringWithFormat:@"%@", date] componentsSeparatedByString:@" "];
    NSString *dateString = [NSString stringWithFormat:@"%@", preDate[0]];
    dateString = [dateString stringByReplacingOccurrencesOfString:@" " withString:@""];
    NSArray *dateArray = [dateString componentsSeparatedByString:@"-"];
    
    NSString *dateDay = [NSString stringWithFormat:@"%@", dateArray[2]];
    NSString *dateMonth = [NSString stringWithFormat:@"%@", dateArray[1]];
    NSString *dateYear = [NSString stringWithFormat:@"%@", dateArray[0]];
    
    dateDay = [dateDay stringByReplacingOccurrencesOfString:@"-" withString:@""];
    dateMonth = [dateMonth stringByReplacingOccurrencesOfString:@"-" withString:@""];
    dateYear = [dateYear stringByReplacingOccurrencesOfString:@"-" withString:@""];
    
    NSString *totalDate = [NSString stringWithFormat:@"%@%@%@", dateYear, dateMonth, dateDay];
    int totalDateNumber = [totalDate intValue];
    
    if ([halfDatesArray containsObject:futureString]) {
        // Medio día sin relleno: texto normal
        return [UIColor colorNamed:@"Text_blanco"];
    } else if ([datesArray containsObject:futureString]) {
        return [UIColor colorNamed:@"Text_blanco_Inverted"];
    } else {
        return [UIColor colorNamed:@"Text_blanco"];
    }
}

- (BOOL)calendar:(FSCalendar *)calendar shouldSelectDate:(NSDate *)date atMonthPosition:(FSCalendarMonthPosition)monthPosition {
    return NO;
}

-(void)changeMonthName {
    FSCalendarCollectionView *collection = _calendar.calendarHeaderView.collectionView;
    NSArray *check = [collection visibleCells];
    for(int i=0;i<check.count;i++) {
        FSCalendarHeaderCell * cell = [check objectAtIndex:i];
        cell.titleLabel.text = [cell.titleLabel.text capitalizedString];
    }
}

// Consulta la prima vacacional del colaborador que se está viendo (NO del gerente logueado).
- (void)loadPrimaVacacionalForWorker {
    if (_workerVO.num_empleado <= 0) return;
    NSString *numEmpleado = [NSString stringWithFormat:@"%d", _workerVO.num_empleado];
    [WorkerHolidayWS holidayBonus:numEmpleado option:@"1" selectedDate:nil successBlock:^(id data) {
        dispatch_async(dispatch_get_main_queue(), ^{
            @try {
                id fec = [[data objectForKey:@"data"] objectForKey:@"response"];
                HolidayBonusVO *bonusVO = [Parser tryParseData:fec toObjectOfClass:[HolidayBonusVO class]];
                NSString *bonusDate = bonusVO.fec_diaprimavacacional;
                if (bonusDate.length > 0) {
                    self->_dateDaysLabel.text = bonusDate;
                }
            } @catch (NSException *e) {
                NSLog(@"[PrimaVacacionalCalendar] Excepcion: %@", e);
            }
        });
    } errorBlock:^(id error) {
        NSLog(@"[PrimaVacacionalCalendar] Error: %@", error);
    }];
}

// Muestra u oculta "Días adicionales por nómina directivo" según employeeCategory del summary y recorre la fecha de prima.
- (void)updateDirectivoRowVisible:(BOOL)isDirectivo {
    _hasDirectivoDays = isDirectivo;
    _dateTopToDirectivoConstraint.active = NO;
    _dateTopToTotalConstraint.active = NO;
    (_hasDirectivoDays ? _dateTopToDirectivoConstraint : _dateTopToTotalConstraint).active = YES;
    BOOL showRow = _checkInfoView && _hasDirectivoDays;
    [_directivoTextLabel setHidden:!showRow];
    [_directivoDaysLabel setHidden:!showRow];
    if (_checkInfoView) {
        _workerViewHeight.constant = [self expandedInfoHeight];
    }
}

// Altura del card expandido; sin row directivo se resta su alto (32) + separación (11).
- (CGFloat)expandedInfoHeight {
    return _hasDirectivoDays ? 320 : 320 - 43;
}

#pragma mark - Tipo de vacaciones (gerente agendando a nombre del colaborador)

// Carga los tipos de vacaciones del colaborador (antigüedad del año en curso, pendiente del año pasado,
// días adicionales) y deja elegir uno antes de continuar, igual que cuando el colaborador agenda.
// Consulta los tipos con los IDs del COLABORADOR (no los del gerente) y deja elegir uno. Se vuelve a consultar
// cada vez porque los saldos cambian después de agendar. Si la consulta falla se abre el calendario como antes
// (18 meses, tipo "año en curso") y la API valida.
- (void)selectVacationTypeForWorkerWithCompletion:(void(^)(NSDictionary * _Nullable type))completion {
    _selectedAbsenceTypeId = nil;
    NSString *personId = _workerVO.personId ?: @"";
    NSString *assignmentId = _workerVO.assignmentId ?: @"";
    NSString *legalEntityId = _workerVO.legalEntityId ?: @"";
    void (^fallback)(void) = ^{
        self->_selectedAbsenceTypeId = @"300004866585228";
        if (completion) completion(nil);
    };
    if (personId.length == 0 || assignmentId.length == 0) {
        fallback();
        return;
    }
    hud = [[YBHud alloc] initWithHudType:DGActivityIndicatorAnimationTypeBallBeat andText:@"Cargando"];
    [hud showInView:self.view animated:YES];
    [WorkerHolidayWS getVacationTypesForPersonId:personId assignmentId:assignmentId legalEntityId:legalEntityId successBlock:^(id data) {
        dispatch_async(dispatch_get_main_queue(), ^{
            [self->hud dismiss];
            NSArray *types = [WorkerHolidayWS vacationTypesFromResponse:data];
            if (types.count == 0) {
                fallback();
                return;
            }
            [self presentVacationTypePicker:types completion:completion];
        });
    } errorBlock:^(id error) {
        dispatch_async(dispatch_get_main_queue(), ^{
            [self->hud dismiss];
            NSLog(@"[VacationTypesGerente] Error cargando tipos: %@", error);
            fallback();
        });
    }];
}

- (void)presentVacationTypePicker:(NSArray *)types completion:(void(^)(NSDictionary * _Nullable type))completion {
    UIAlertController *sheet = [UIAlertController alertControllerWithTitle:@"Tipo de vacaciones"
                                                                   message:nil
                                                            preferredStyle:UIAlertControllerStyleActionSheet];
    for (NSDictionary *type in types) {
        NSString *typeId  = type[@"id"];
        NSString *name    = type[@"name"];
        NSString *diasStr = [WorkerHolidayWS vacationTypeDaysText:type];
        [sheet addAction:[UIAlertAction actionWithTitle:[NSString stringWithFormat:@"%@ (%@)", name, diasStr]
                                                  style:UIAlertActionStyleDefault
                                                handler:^(UIAlertAction *a) {
            if ([type[@"diasDisponibles"] doubleValue] <= 0) {
                NSString *msg = [NSString stringWithFormat:@"El colaborador no tiene días disponibles de %@. Elige otro tipo de vacaciones.", name];
                [self presentViewController:[Alerts showNewAlertWithTitle:@"Atención" andMessage:msg titleButton:@"Aceptar" setAcceptBlock:nil btnCancel:NO andSetCancel:nil errorCode:nil whitFontSize:0] animated:YES completion:nil];
                return;
            }
            self->_selectedAbsenceTypeId = typeId;
            if (completion) completion(type);
        }]];
    }
    [sheet addAction:[UIAlertAction actionWithTitle:@"Cancelar" style:UIAlertActionStyleCancel handler:nil]];
    if (sheet.popoverPresentationController) {
        sheet.popoverPresentationController.sourceView = self.view;
        sheet.popoverPresentationController.sourceRect = CGRectMake(CGRectGetMidX(self.view.bounds), CGRectGetMidY(self.view.bounds), 1, 1);
    }
    [self presentViewController:sheet animated:YES completion:nil];
}


- (void)dealloc {
    [[NSNotificationCenter defaultCenter] removeObserver:self name:HolidaysVacationJobsDidFinishNotification object:nil];
}

- (void)holidayJobsDidFinish:(NSNotification *)notification {
    // Solo si sigue visible y sin un modal encima (selector o comentarios), para no perder una selección en curso.
    if (!self.isViewLoaded || !self.view.window || self.presentedViewController) return;
    [datesItems removeAllObjects];
    [duplicateArray removeAllObjects];
    [_datesTableView reloadData];
    [self startService];
}

@end
