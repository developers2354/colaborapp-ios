//
//  ManagerWorkersDetailDaysViewController.m
//  KokoTemplate
//
//  Created by Sergio on 7/19/19.
//  Copyright © 2019 Kokonut. All rights reserved.
//

#import "ManagerWorkersDetailDaysViewController.h"
#import "ManagerHolidaysWS.h"
#import "WorkerHolidayWS.h"
#import "Colaborador.h"
#import "WorkerHolidayDatesVO.h"
#import "ManagerHolidayVO.h"
#import "WorkerHolidayVO.h"
#import "HolidayBonusVO.h"
#import "ManagerWorkerCalendarViewController.h"
#import "ManagerWorkerSpliceViewController.h"
#import "AdditionalDaysModalViewController.h"
#define CELL_LIST_ID @"HolidaysDatesCell"

@interface ManagerWorkersDetailDaysViewController () <PushNavigationDelegate> {
    YBHud *hud;
    NSMutableArray*datesItems;
    NSMutableArray*selectItems;
    NSMutableDictionary *calendarData;
    NSString *_selectedAbsenceTypeId; // tipo de vacaciones elegido por el gerente para el colaborador
    NSMutableArray *dataArray;
    DeskChatViewController *action;
    AppDelegate *appDel;

}
@property (weak, nonatomic) IBOutlet UIView *headerView;
@property (weak, nonatomic) IBOutlet UIButton *backButton;
@property (weak, nonatomic) IBOutlet UILabel *headerTitleLabel;
@property (weak, nonatomic) IBOutlet UIButton *autorizationButton;
@property (weak, nonatomic) IBOutlet UIButton *rejectButton;

@property (weak, nonatomic) IBOutlet UIView *daysInfoVIew;

@property (weak, nonatomic) IBOutlet UIView *workerInfoView;
@property (weak, nonatomic) IBOutlet NSLayoutConstraint *workerInfoViewHeight;

@property (weak, nonatomic) IBOutlet UIImageView *workerProfileImage;
@property (weak, nonatomic) IBOutlet UILabel *workersNameLabel;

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
@property (strong, nonatomic) UILabel *directivoTextLabel;
@property (strong, nonatomic) UILabel *directivoDaysLabel;

@property (weak, nonatomic) IBOutlet UILabel *spliceLabel;

@property (weak, nonatomic) IBOutlet NSLayoutConstraint *daysPendingHeight;
@property (weak, nonatomic) IBOutlet NSLayoutConstraint *daysPendingTextHeight;
@property (weak, nonatomic) IBOutlet NSLayoutConstraint *daysPendingTextTopConstraint;
@property (weak, nonatomic) IBOutlet NSLayoutConstraint *daysPendingTopConstraint;
@property (strong, nonatomic) NSString *messageService;
@property (strong, nonatomic) NSString *desConfig;
@property (strong, nonatomic) NSString *instructionsMessage;

@property (weak, nonatomic) IBOutlet UITableView *datesTableView;
@property (weak, nonatomic) IBOutlet UILabel *requestDaysLabel;
@property (weak, nonatomic) IBOutlet UILabel *scheduleDaysLabel;
@property (strong, nonatomic) NSString *datesSrings;
@property (weak, nonatomic) IBOutlet UIButton *scheduleButton;
@property (nonatomic) BOOL sendHolidaysOn;
@property (nonatomic) BOOL checkInfoView;
@property (nonatomic) BOOL hasDirectivoDays;
// Autorización automática de lo que agenda el gerente/suplente (approvalJobId / FAILED_TO_START de cada POST)
@property (strong, nonatomic) NSMutableArray<NSString *> *approvalJobIds;
@property (nonatomic) BOOL approvalNotStarted;
@property (strong, nonatomic) NSLayoutConstraint *dateTopToDirectivoConstraint;
@property (strong, nonatomic) NSLayoutConstraint *dateTopToTotalConstraint;
@property (weak, nonatomic) IBOutlet UIButton *chatButton;
@property (weak, nonatomic) IBOutlet UIImageView *notificationBadgeZendesk;

@property (strong, nonatomic) WorkerHolidayVO *infoVO;
@property (strong, nonatomic) NSLayoutConstraint *spliceLabelHeightConstraint;

@end

@implementation ManagerWorkersDetailDaysViewController

- (void)viewDidLoad {
    [super viewDidLoad];
    // Autorizaciones que siguieron en segundo plano: al terminar se recarga la pantalla si sigue visible.
    [[NSNotificationCenter defaultCenter] addObserver:self selector:@selector(holidayJobsDidFinish:) name:HolidaysVacationJobsDidFinishNotification object:nil];
    appDel = (AppDelegate*) [UIApplication sharedApplication].delegate;
    appDel.delegateForNavigation = self;
    action = [[DeskChatViewController alloc]init];
    [_workerInfoView setHidden:YES];
    hud = [[YBHud alloc] initWithHudType:DGActivityIndicatorAnimationTypeBallBeat andText:@"Cargando"];
    [hud showInView:self.view animated:YES];
    datesItems = [[NSMutableArray alloc] init];
    selectItems = [[NSMutableArray alloc] init];
    _datesSrings = [[NSString alloc] init];
    _desConfig = [[NSString alloc] init];
    _instructionsMessage = [[NSString alloc] init];
    _infoVO = [[WorkerHolidayVO alloc] init];
    _datesTableView.delegate = self;
    _datesTableView.dataSource = self;
    _datesTableView.tableFooterView = [[UIView alloc] init];
    _datesTableView.separatorStyle = UITableViewCellSeparatorStyleNone;
    _datesTableView.sectionHeaderHeight = 0;
    _datesTableView.sectionFooterHeight = 0;
    if (@available(iOS 15.0, *)) {
        _datesTableView.sectionHeaderTopPadding = 0;
    }
    _workersNameLabel.text = [_workerVO.nom_empleado capitalizedString];
    calendarData = [[NSMutableDictionary alloc] init];
    dataArray = [[NSMutableArray alloc] init];
    _messageService = [[NSString alloc] init];
    if (IS_IPHONE_5) {
        UIFont *font = _spliceLabel.font;
        _spliceLabel.font = [font fontWithSize:12];
    }
    [_workerProfileImage setImage:[UIImage imageNamed:@"ic_profile"]];
    NSString *workerPersonId = _workerVO.personId ?: @"";
    if (workerPersonId.length > 0) {
        EmployeePhotoCache *cache = [EmployeePhotoCache sharedCache];
        if (_workerVO.fotoperfil.length > 0) {
            [cache storeBase64:_workerVO.fotoperfil forPersonId:workerPersonId];
        }
        UIImage *cached = [cache cachedImageForPersonId:workerPersonId];
        if (cached) {
            [_workerProfileImage setImage:cached];
        } else {
            __weak typeof(self) weakSelf = self;
            [cache imageForPersonId:workerPersonId completion:^(UIImage * _Nullable image) {
                if (!image) return;
                typeof(self) strongSelf = weakSelf;
                if (!strongSelf) return;
                if (![strongSelf->_workerVO.personId isEqualToString:workerPersonId]) return;
                [strongSelf->_workerProfileImage setImage:image];
            }];
        }
    }
    
    [self connected];
    _workerInfoViewHeight.constant = 102;
    _holidaysScheduleDaysHeight.constant = 0;
    _holidaysScheduleHeight.constant = 0;
    _holidaysAutorizationHeight.constant = 0;
    _holidaysAutorizationDaysHeight.constant = 0;
    
    if (IS_IPHONE_5) {
        UIFont *font = _decisionLabel.font;
        _decisionLabel.font = [font fontWithSize:10];
        _pendingLabel.font = [font fontWithSize:10];
        _pendingDaysLabel.font = [font fontWithSize:10];
        _additionalLabel.font = [font fontWithSize:10];
        _additionalDaysLabel.font = [font fontWithSize:10];
        _totalRegisterLabel.font = [font fontWithSize:10];
        _totalDaysLabel.font = [font fontWithSize:10];
        _dateLabel.font = [font fontWithSize:10];
        _dateDaysLabel.font = [font fontWithSize:10];

    }

    // Campo "Días adicionales por nómina directivo" — arriba de la fecha de prima vacacional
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
    [daysParent addSubview:_directivoTextLabel];
    [daysParent addSubview:_directivoDaysLabel];

    // Deactivate XIB constraints that pin dateLabel and dateDaysLabel below totalRegister row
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
        // Directivo row: entre totalRegister y prima vacacional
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

    _spliceLabel.textColor = [UIColor colorWithRed:0.98f green:0.63f blue:0.1f alpha:1.0f];

    // Mantenemos la cadena del XIB (workerInfoView -> spliceLabel -> datesTableView) y togglemos
    // la altura del spliceLabel: 0 cuando está oculto (gap pequeño), 18 cuando muestra el aviso de empalme.
    for (NSLayoutConstraint *c in _spliceLabel.constraints) {
        if (c.firstAttribute == NSLayoutAttributeHeight) { c.active = NO; }
    }
    _spliceLabelHeightConstraint = [_spliceLabel.heightAnchor constraintEqualToConstant:0];
    _spliceLabelHeightConstraint.active = YES;
}

- (void)setSpliceLabelVisible:(BOOL)visible {
    _spliceLabel.hidden = !visible;
    _spliceLabelHeightConstraint.constant = visible ? 18 : 0;
}

-(void)viewWillAppear:(BOOL)animated {
    [super viewWillAppear:YES];
    NSString *checkStatusChat = [NSString stringWithFormat:@"%@", [[NSUserDefaults standardUserDefaults] stringForKey:@"chatActive"]];
    if ([checkStatusChat isEqualToString:@"YES"]) {
        [_chatButton setImage:[UIImage imageNamed:@"iconChatActive"] forState:UIControlStateNormal];
    } else {
        [_chatButton setImage:[UIImage imageNamed:@"iconChat"] forState:UIControlStateNormal];
    }
    int chatOn = (int)[[NSUserDefaults standardUserDefaults] integerForKey:@"chatHome"];
    if (chatOn == 1) {
        [_chatButton setHidden:NO];
    } else {
        [_chatButton setHidden:YES];
    }
    NSString *checkPush = [NSString stringWithFormat:@"%@", [[NSUserDefaults standardUserDefaults] stringForKey:@"PushActive"]];
    if ([checkPush isEqualToString:@"YES"]) {
        [_notificationBadgeZendesk setHidden:NO];
    } else {
        [_notificationBadgeZendesk setHidden:YES];
    }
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
    
    //_workerInfoView.layer.shadowColor = [UIColor colorWithRed:0.0f / 255.0f green:32.0f / 255.0f blue:56.0f / 255.0f alpha:0.60f].CGColor;
    _workerInfoView.layer.shadowOffset = CGSizeMake(1, 2);
    _workerInfoView.layer.shadowOpacity = 1;
    _workerInfoView.layer.shadowRadius = 5;
    
    _workerInfoView.layer.cornerRadius = 5;
    // RF4: solo el colaborador agenda o reagenda sus vacaciones; jefe y suplente no.
    [_scheduleButton setHidden:YES];
    _workerProfileImage.clipsToBounds = YES;
    _workerProfileImage.layer.cornerRadius = _workerProfileImage.frame.size.width/2;
    
    UIBezierPath *shadowPath = [UIBezierPath bezierPathWithRect:CGRectMake(0, 0, _daysInfoVIew.layer.bounds.size.width, -_daysInfoVIew.layer.shadowRadius)];
    _daysInfoVIew.layer.shadowPath = shadowPath.CGPath;
   // _daysInfoVIew.layer.shadowColor = [UIColor colorWithRed:0.0f / 255.0f green:32.0f / 255.0f blue:56.0f / 255.0f alpha:0.60f].CGColor;
    _daysInfoVIew.layer.shadowOffset = CGSizeMake(0, 3);
    _daysInfoVIew.layer.shadowOpacity = 1;
    _daysInfoVIew.layer.shadowRadius = 6;
    
    _autorizationButton.layer.cornerRadius = _autorizationButton.frame.size.height / 2.0;
    _autorizationButton.clipsToBounds = YES;
    _rejectButton.layer.cornerRadius = _rejectButton.frame.size.height / 2.0;
    _rejectButton.clipsToBounds = YES;
}

#pragma mark - IBAction
//ACCIONES DE BOTONES

- (IBAction)holidayScheduleAction:(id)sender {
    // Igual que Android: primero se elige el tipo de vacaciones y el calendario se limita a ese tipo
    // (días disponibles y fecha límite).
    [self selectVacationTypeForWorkerWithCompletion:^(NSDictionary *type) {
        [self openScheduleCalendarForType:type];
    }];
}

- (void)openScheduleCalendarForType:(NSDictionary *)type {
    ManagerWorkerCalendarViewController *calendarNavigation = [[ManagerWorkerCalendarViewController alloc]initWithNibName:@"ManagerWorkerCalendarViewController" bundle:[NSBundle mainBundle]];
    calendarNavigation.instructionMessage = @"";
    calendarNavigation.numberOfDays = _numberOfDaysButton.titleLabel.text;
    calendarNavigation.availableDaysLimit = _infoVO.num_totalvacaciones - _infoVO.num_diasagendados;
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
    calendarNavigation.delegate = self;
    calendarNavigation.messageSend = _messageService;
    calendarNavigation.instructionMessage = _instructionsMessage;
    calendarNavigation.buttonName = _desConfig;
    [self presentViewController:calendarNavigation animated:YES completion:nil];
}

- (IBAction)daysInfoAction:(id)sender {
    if (_checkInfoView != YES) {
        [_decisionLabel setHidden:NO];
        [_decisionDaysLabel setHidden:NO];
        [_pendingLabel setHidden:NO];
        [_pendingDaysLabel setHidden:NO];
        [_additionalLabel setHidden:NO];
        [_additionalDaysLabel setHidden:NO];
        [_totalRegisterLabel setHidden:NO];
        [_totalDaysLabel setHidden:NO];
        [_dateLabel setHidden:NO];
        if (_dateDaysLabel.text.length > 0) {
            [_dateDaysLabel setHidden:NO];
        }
        [_directivoTextLabel setHidden:!_hasDirectivoDays];
        [_directivoDaysLabel setHidden:!_hasDirectivoDays];
        _workerInfoViewHeight.constant = [self expandedInfoHeight];
        _checkInfoView = YES;
        [_numberOfDaysButton setImage:[UIImage imageNamed:@"icnArrowUp"] forState:UIControlStateNormal];
    } else {
        [_decisionLabel setHidden:YES];
        [_decisionDaysLabel setHidden:YES];
        [_pendingLabel setHidden:YES];
        [_pendingDaysLabel setHidden:YES];
        [_additionalLabel setHidden:YES];
        [_additionalDaysLabel setHidden:YES];
        [_totalRegisterLabel setHidden:YES];
        [_totalDaysLabel setHidden:YES];
        [_dateLabel setHidden:YES];
        [_dateDaysLabel setHidden:YES];
        [_directivoTextLabel setHidden:YES];
        [_directivoDaysLabel setHidden:YES];
        _workerInfoViewHeight.constant = [self collapsedInfoHeight];
        [_numberOfDaysButton setImage:[UIImage imageNamed:@"icnArrowDown"] forState:UIControlStateNormal];
        
        _checkInfoView = NO;
    }
}

- (IBAction)backAction:(id)sender {
    if (_sendHolidaysOn != YES) {
        [self.navigationController popViewControllerAnimated:YES];
    } else {
        _sendHolidaysOn = NO;
        [_headerTitleLabel setHidden:NO];
        [_rejectButton setHidden:YES];
        [_autorizationButton setHidden:YES];
        for(int i=0;i<selectItems.count;i++) {
            NSIndexPath *checkIndexpath = selectItems[i];
            HolidayDatesTableViewCell *cell = (HolidayDatesTableViewCell *)[_datesTableView cellForRowAtIndexPath:checkIndexpath];
             cell.selectImage.image = [UIImage imageNamed:@"icnNoSeleccionado"];
        }
        [selectItems removeAllObjects];
        [_backButton setImage:[UIImage imageNamed:@"wv_left_icon"] forState:UIControlStateNormal];
    }
}

- (IBAction)autorizationAction:(id)sender {
    [self showNewAlertWithTitle:@"Atención" andMessage:@"¿Quiere autorizar las vacaciones?" titleButton:@"Sí" setAcceptBlock:^{[self autorizationMethod];} btnCancel:YES andSetCancel:^{[self dismissViewControllerAnimated:YES completion:nil];}];
}

//AUTORIZAR SOLICITUDES

-(void)autorizationMethod {
    NSMutableArray *foliosToAuthorize = [[NSMutableArray alloc] init];
    for(int i=0;i<(int)datesItems.count;i++) {
        WorkerHolidayDatesVO *datesdetailVO = datesItems[i];
        NSNumber *indexNumber = [NSNumber numberWithInt:i];
        if ([dataArray containsObject:indexNumber]) {
            [foliosToAuthorize addObject:[NSString stringWithFormat:@"%lld", datesdetailVO.idu_folio]];
        }
    }
    if (foliosToAuthorize.count == 0) return;
    NSLog(@"[VacationAction] foliosToAuthorize=%@ managerId=%@", foliosToAuthorize, [self holidayManagerPersonId]);
    hud = [[YBHud alloc] initWithHudType:DGActivityIndicatorAnimationTypeBallBeat andText:@"Cargando"];
    [hud showInView:self.view animated:YES];
    [self sendActionForFolios:foliosToAuthorize action:@"APPROVE" comment:nil index:0 jobIds:[NSMutableArray array]];
}

-(void)sendActionForFolios:(NSArray *)folios action:(NSString *)action comment:(NSString *)comment index:(NSInteger)index jobIds:(NSMutableArray<NSString *> *)jobIds {
    NSString *managerId = [self holidayManagerPersonId];
    NSString *folioId = folios[index];
    NSString *employeePersonId = _workerVO.personId ?: @"";
    UserVO *user = [SimplePersistance GetUserInfo];
    NSString *autorizo = user.nombre ?: @"";
    [ManagerHolidaysWS vacationActionWithFolioId:folioId
                                       managerId:managerId
                                employeePersonId:employeePersonId
                                          action:action
                                        comments:comment
                                        autorizo:autorizo
                                    successBlock:^(id data) {
        dispatch_async(dispatch_get_main_queue(), ^{
            NSString *jobId = [ManagerHolidaysWS vacationActionJobIdFromResponse:data];
            if (jobId) [jobIds addObject:jobId];
            if (index < (NSInteger)folios.count - 1) {
                [self sendActionForFolios:folios action:action comment:comment index:index + 1 jobIds:jobIds];
                return;
            }
            // La API responde de inmediato y Oracle aplica el cambio en segundo plano: se espera a que cada
            // job termine para que al refrescar ya se vea el estatus final (igual que Android).
            [ManagerHolidaysWS waitForVacationActionJobs:jobIds completion:^(NSString *failedMessage, BOOL timedOut) {
                if (failedMessage) {
                    [hud dismiss];
                    [self showNewAlertWithTitle:@"Alerta" andMessage:failedMessage titleButton:@"Aceptar" setAcceptBlock:^{} btnCancel:NO andSetCancel:nil];
                    return;
                }
                NSString *msg = timedOut
                    ? @"Tu solicitud fue enviada y se encuentra en proceso. El cambio se reflejará en unos momentos."
                    : ([action isEqualToString:@"APPROVE"] ? @"Vacaciones autorizadas correctamente" : @"Vacaciones rechazadas correctamente");
                [self showVacationActionResult:msg];
            }];
        });
    } errorBlock:^(id error) {
        dispatch_async(dispatch_get_main_queue(), ^{
            [hud dismiss];
            [self showNewAlertWithTitle:@"Alerta" andMessage:@"Servicio no disponible en este momento, intente más tarde" titleButton:@"Aceptar" setAcceptBlock:^{} btnCancel:NO andSetCancel:nil];
        });
    }];
}

-(void)showVacationActionResult:(NSString *)message {
    dispatch_async(dispatch_get_main_queue(), ^(void) {
        AlertWithdrawSavingsViewController *alertPrint = [[AlertWithdrawSavingsViewController alloc] initWithNibName:@"AlertWithdrawSavingsViewController" bundle:[NSBundle mainBundle]];
        [alertPrint restartView];
        alertPrint.modalPresentationStyle = UIModalPresentationFullScreen;
        alertPrint.modalPresentationStyle = UIModalPresentationCustom;
        [self presentViewController:alertPrint animated:YES completion:nil];
        [alertPrint setAcceptBlock:^{
            [self dismissViewControllerAnimated:YES completion:nil];
        }];
        [alertPrint hideTexts];
        alertPrint.messageLabel.text = message;
        [alertPrint.okButton setTitle:@"Aceptar" forState:UIControlStateNormal];
        UIFont *font = alertPrint.messageLabel.font;
        if (IS_IPHONE_5) {
            alertPrint.messageLabel.font = [font fontWithSize:13];
        } else {
            alertPrint.messageLabel.font = [font fontWithSize:15];
        }
        _sendHolidaysOn = NO;
        [_headerTitleLabel setHidden:NO];
        [_rejectButton setHidden:YES];
        [_autorizationButton setHidden:YES];
        for(int i=0;i<(int)selectItems.count;i++) {
            NSIndexPath *checkIndexpath = selectItems[i];
            HolidayDatesTableViewCell *cell = (HolidayDatesTableViewCell *)[_datesTableView cellForRowAtIndexPath:checkIndexpath];
            cell.selectImage.image = [UIImage imageNamed:@"icnNoSeleccionado"];
        }
        [selectItems removeAllObjects];
        [_backButton setImage:[UIImage imageNamed:@"wv_left_icon"] forState:UIControlStateNormal];
        [dataArray removeAllObjects];
        [datesItems removeAllObjects];
        [_datesTableView reloadData];
        [self startService];
        [hud dismiss];
    });
}

- (IBAction)rejectAction:(id)sender {
    [self showNewAlertWithTitle:@"Atención" andMessage:@"¿Quieres rechazar las vacaciones?" titleButton:@"Sí" setAcceptBlock:^{[self rejectShow];} btnCancel:YES andSetCancel:^{[self dismissViewControllerAnimated:YES completion:nil];}];
}

-(void)rejectShow {
    CommentModalViewController *navigation = [[CommentModalViewController alloc]initWithNibName:@"CommentModalViewController" bundle:[NSBundle mainBundle]];
    navigation.modalPresentationStyle = UIModalPresentationFullScreen;
    navigation.modalPresentationStyle = UIModalPresentationCustom;
    navigation.delegate = self;
    [self presentViewController:navigation animated:YES completion:nil];
}

- (void)connected {
    Reachability *reach = [Reachability reachabilityForInternetConnection];
    
    if ([reach currentReachabilityStatus]) {
        [self startService];
    } else {
        //        [self conexionViewError];
        [self presentViewController:[Alerts showNewAlertWithTitle:@"Alerta" andMessage:@"Servicio no disponible en este momento, intente más tarde" titleButton:@"Aceptar" setAcceptBlock:^{
                       [self.navigationController popViewControllerAnimated:YES];
        } btnCancel:NO andSetCancel:nil errorCode:nil whitFontSize:0] animated:YES completion:nil];
    }
}

#pragma mark - TableView Delegates
//DELEGADOS DE TABLEVIEW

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

-(void)tableView:(UITableView *)tableView didSelectRowAtIndexPath:(NSIndexPath *)indexPath {
    WorkerHolidayDatesVO *selectedVO = datesItems[indexPath.section];
    if (![self canAuthorizePeriod:selectedVO]) return;

    HolidayDatesTableViewCell *cell;
    BOOL isTheObjectThere = [selectItems containsObject:indexPath];
    if (isTheObjectThere != YES) {
        cell = (HolidayDatesTableViewCell *)[_datesTableView cellForRowAtIndexPath: indexPath];
        cell.selectImage.image = [UIImage imageNamed:@"icnSeleccionado"];
        [_backButton setImage:[UIImage imageNamed:@"iconEliminar"] forState:UIControlStateNormal];
        [_headerTitleLabel setHidden:YES];
        [_rejectButton setHidden:NO];
        [_autorizationButton setHidden:NO];
        _sendHolidaysOn = YES;
        [_backButton setImage:[UIImage imageNamed:@"iconEliminar"] forState:UIControlStateNormal];
        [selectItems addObject:indexPath];
        NSNumber *indexNumber = [NSNumber numberWithLong:indexPath.section];
        [dataArray addObject: indexNumber];
        
        
    } else {
        cell = (HolidayDatesTableViewCell *)[_datesTableView cellForRowAtIndexPath: indexPath];
        cell.selectImage.image = [UIImage imageNamed:@"icnNoSeleccionado"];
        NSNumber *indexNumber = [NSNumber numberWithLong:indexPath.section];
        [dataArray removeObject: indexNumber];
        [selectItems removeObject:indexPath];
        
        
        if (selectItems.count == 0) {
            _sendHolidaysOn = NO;
            [_backButton setImage:[UIImage imageNamed:@"wv_left_icon"] forState:UIControlStateNormal];
            [_headerTitleLabel setHidden:NO];
            [_rejectButton setHidden:YES];
            [_autorizationButton setHidden:YES];
        }
        
    }
}

- (IBAction)chatButtonAction:(id)sender {
    action.delegate= self;
    [action startZendeskChat:self department:@"Solicitud vacaciones solicitud detalle"];
}

-(void)dissmissModal {
    action.delegate = self;
    [action closeChatWithAnimation:self];
    [action checkChat];
}

- (void)onGoingChat:(BOOL)check {
    if (check == YES) {
        [_chatButton setImage:[UIImage imageNamed:@"iconChatActive"] forState:UIControlStateNormal];
    } else {
        [_chatButton setImage:[UIImage imageNamed:@"iconChat"] forState:UIControlStateNormal];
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

//Configuracion de la celda
-(UITableViewCell *)getCellForTableView:(NSInteger)position withTableView:(UITableView *)tableView {
    [tableView registerNib:[UINib nibWithNibName:@"HolidayDatesTableViewCell" bundle:[NSBundle mainBundle]] forCellReuseIdentifier:CELL_LIST_ID];
    HolidayDatesTableViewCell *listCell = [tableView dequeueReusableCellWithIdentifier:CELL_LIST_ID];
    if(!listCell){
        listCell = [[HolidayDatesTableViewCell alloc]initWithStyle:UITableViewCellStyleDefault reuseIdentifier:CELL_LIST_ID];
        
    }
    listCell.selectionStyle = UITableViewCellSelectionStyleNone;
    listCell.proposeDaysButton.tag = position;
    listCell.delegate = self;
    WorkerHolidayDatesVO *datesdetailVO = datesItems[position];
    [listCell.proposeDaysButton setHidden:![self canAuthorizePeriod:datesdetailVO]];
    NSString *startDate = [NSString stringWithFormat:@"%@", datesdetailVO.fec_ini];
    listCell.startDateLabel.text = [NSString stringWithFormat:@"%@", startDate];
    NSString *endDate = [NSString stringWithFormat:@"%@", datesdetailVO.fec_fin];
    listCell.endDateLabel.text = [NSString stringWithFormat:@"%@", endDate];
    
    if (datesdetailVO.idu_marca == 1) {
        [listCell.markLabel setHidden:NO];
        listCell.markLabel.layer.cornerRadius = 3.5;
        listCell.markLabel.clipsToBounds = YES;
        [self setSpliceLabelVisible:YES];
    } else {
        [listCell.markLabel setHidden:YES];
    }
    
    NSString *numDias = [NSString stringWithFormat:@"%@ días", datesdetailVO.num_dias];
    float preNumDias = [numDias floatValue];
    if ([numDias containsString:@".5"]) {
        numDias = [NSString stringWithFormat:@"%.1f días", preNumDias];
    } else {
        numDias = [NSString stringWithFormat:@"%.f días", preNumDias];
    }
    listCell.holidaysLabel.text = [NSString stringWithFormat:@"%@",numDias];
    
    [listCell.statusLabel setHidden:YES];
    [listCell.infoButton setHidden:YES];

    if ([datesdetailVO.color isEqualToString:@""] || datesdetailVO.color == nil) {
        [listCell.selectImage setHidden:YES];
    } else {
        BOOL canAuthorize = [self canAuthorizePeriod:datesdetailVO];
        [listCell.selectImage setHidden:!canAuthorize];
        if (canAuthorize) {
            NSNumber *checkPosition = [NSNumber numberWithInteger:position];
            listCell.selectImage.image = [dataArray containsObject:checkPosition]
                ? [UIImage imageNamed:@"icnSeleccionado"]
                : [UIImage imageNamed:@"icnNoSeleccionado"];
        }
        listCell.statusLabel.text = datesdetailVO.nom_estatus;
        [listCell.statusLabel setHidden:NO];
        listCell.statusLabel.backgroundColor = [Utils colorWithHexString:datesdetailVO.color];
        listCell.statusLabel.textColor = [Utils colorWithHexString:datesdetailVO.colorletra];
        listCell.statusLabel.clipsToBounds = YES;
        listCell.statusLabel.layer.cornerRadius = listCell.statusLabel.bounds.size.height / 2;
    }
    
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

#pragma mark - WS

-(NSString *)holidayManagerPersonId {
    NSString *v = [[NSUserDefaults standardUserDefaults] stringForKey:@"HOLIDAYS_MANAGER_PERSON_ID"] ?: @"";
    return v.length > 0 ? v : ([[NSUserDefaults standardUserDefaults] stringForKey:@"HOLIDAYS_PERSON_ID"] ?: @"");
}

-(void)startService {
    NSString *personId = _workerVO.personId ?: @"";
    NSString *assignmentId = _workerVO.assignmentId ?: @"";
    NSString *legalEntityId = _workerVO.legalEntityId ?: @"";
    NSString *managerPersonId = [[NSUserDefaults standardUserDefaults] stringForKey:@"HOLIDAYS_MANAGER_PERSON_ID"] ?: @"";
    NSString *managerId = managerPersonId.length > 0 ? managerPersonId : ([[NSUserDefaults standardUserDefaults] stringForKey:@"HOLIDAYS_PERSON_ID"] ?: @"");
    NSString *role = [[NSUserDefaults standardUserDefaults] stringForKey:@"HOLIDAYS_ROLE"] ?: @"";
    [ManagerHolidaysWS getCollaboratorSummaryWithAssignmentId:assignmentId personId:personId legalEntityId:legalEntityId managerId:managerId role:role successBlock:^(id data) {
        dispatch_async(dispatch_get_main_queue(), ^{
            [self handlePeriodsResponse:data];
        });
    } errorBlock:^(id error) {
        dispatch_async(dispatch_get_main_queue(), ^{
            [hud dismiss];
            [self showNewAlertWithTitle:@"Alerta" andMessage:@"Servicio no disponible en este momento, intente más tarde" titleButton:@"Aceptar" setAcceptBlock:^{[self backNavigation];} btnCancel:NO andSetCancel:nil];
        });
    }];
}

-(void)handlePeriodsResponse:(id)data {
    BaseWSResponseVO *responseData = [Parser tryParseData:[data objectForKey:@"meta"] toObjectOfClass:[BaseWSResponseVO class]];
    if ([responseData.status isEqualToString:@"ERROR"]) {
        NSString *errorCode = @"";
        [hud dismiss];
        [self presentViewController:[Alerts showNewAlertWithTitle:@"Alerta" andMessage:@"Servicio no disponible en este momento, intente más tarde" titleButton:@"Aceptar" setAcceptBlock:^{
            if ([errorCode isEqualToString:@"-6"]) {
                LogOutHelper *navigation = [[LogOutHelper alloc] init];
                [navigation logOutNavigation:self.navigationController];
            } else {
                [self.navigationController popViewControllerAnimated:YES];
            }
        } btnCancel:NO andSetCancel:nil errorCode:errorCode whitFontSize:0] animated:YES completion:nil];
        return;
    }

    id resultRaw = [[data objectForKey:@"data"] objectForKey:@"response"];
    NSDictionary *result = nil;
    if ([resultRaw isKindOfClass:[NSArray class]] && [(NSArray *)resultRaw count] > 0) {
        result = ((NSArray *)resultRaw)[0];
    } else if ([resultRaw isKindOfClass:[NSDictionary class]]) {
        result = (NSDictionary *)resultRaw;
    }
    WorkerHolidayVO *holidayVO = [[WorkerHolidayVO alloc] init];
    if (result) {
        holidayVO = [Parser tryParseData:result toObjectOfClass:[WorkerHolidayVO class]];
    }
    _infoVO = holidayVO;
    [_daysInfoVIew setHidden:NO];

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
        _daysPendingHeight.constant = 0;
        _daysPendingTextHeight.constant = 0;
        _daysPendingTextTopConstraint.constant = 0;
        _daysPendingTopConstraint.constant = -18;
    } else {
        float pendingDays = holidayVO.num_decisionanterior;
        NSString *prependingDays = [NSString stringWithFormat:@"%.1f días", pendingDays];
        if ([prependingDays containsString:@".5"]) {
            _pendingDaysLabel.text = [NSString stringWithFormat:@"%.1f días", pendingDays];
        } else {
            _pendingDaysLabel.text = [NSString stringWithFormat:@"%.f días", pendingDays];
        }
    }

    _instructionsMessage = [NSString stringWithFormat:@"%@", holidayVO.des_marca];
    float additionalDays = holidayVO.num_adicionales;
    NSString *preAdditionalDays = [NSString stringWithFormat:@"%.1f días", additionalDays];
    if ([preAdditionalDays containsString:@".5"]) {
        _additionalDaysLabel.text = [NSString stringWithFormat:@"%.1f días", additionalDays];
    } else {
        _additionalDaysLabel.text = [NSString stringWithFormat:@"%.f días", additionalDays];
    }

    _messageService = [NSString stringWithFormat:@"%@", holidayVO.des_mensaje];
    _desConfig = [NSString stringWithFormat:@"%@", holidayVO.des_config];
    float totalDays = holidayVO.num_adicionalesagregadas;
    NSString *preTotalDays = [NSString stringWithFormat:@"%.1f días", totalDays];
    if ([preTotalDays containsString:@".5"]) {
        _totalDaysLabel.text = [NSString stringWithFormat:@"%.1f días", totalDays];
    } else {
        _totalDaysLabel.text = [NSString stringWithFormat:@"%.f días", totalDays];
    }

    NSString *primaDate = holidayVO.fec_primavacacional;
    BOOL hasPrimaDate = primaDate && primaDate.length > 0 && ![primaDate isEqualToString:@"null"] && ![primaDate isEqualToString:@"(null)"];
    _dateDaysLabel.text = hasPrimaDate ? primaDate : @"";
    // El summary del gerente no trae fec_primavacacional; se consulta el endpoint legacy por num_empleado del colaborador.
    [self loadPrimaVacacionalForWorker];

    float directivoDays = holidayVO.num_diasdirectivos;
    NSString *preDirectivoDays = [NSString stringWithFormat:@"%.1f días", directivoDays];
    if ([preDirectivoDays containsString:@".5"]) {
        _directivoDaysLabel.text = [NSString stringWithFormat:@"%.1f días", directivoDays];
    } else {
        _directivoDaysLabel.text = [NSString stringWithFormat:@"%.f días", directivoDays];
    }
    [self updateDirectivoRowVisible:holidayVO.employeeCategory];

    // Días por agendar = num_totalvacaciones - num_diasagendados
    float scheduleDays = holidayVO.num_totalvacaciones - holidayVO.num_diasagendados;
    NSString *preScheduleDays = [NSString stringWithFormat:@"%.1f días", scheduleDays];
    if ([preScheduleDays containsString:@".5"]) {
        _scheduleDaysLabel.text = [NSString stringWithFormat:@"%.1f días", scheduleDays];
    } else {
        _scheduleDaysLabel.text = [NSString stringWithFormat:@"%.f días", scheduleDays];
    }

    [self updateHeaderCountersWithPending:holidayVO.num_diasporautorizar scheduled:holidayVO.num_diasautorizados];

    id opsRaw = [result objectForKey:@"periodos"];
    NSArray *ops = ([opsRaw isKindOfClass:[NSArray class]]) ? (NSArray *)opsRaw : nil;
    NSLog(@"[Empalme] periodos count=%lu", (unsigned long)ops.count);
    if (ops.count > 0) {
        float daysValue = 0;
        [holidayVO.periodos removeAllObjects];
        for(int i=0;i<(int)ops.count;i++) {
            if (![ops[i] isKindOfClass:[NSDictionary class]]) continue;
            NSDictionary *periodoDict = (NSDictionary *)ops[i];
            WorkerHolidayDatesVO *datesVO = [[WorkerHolidayDatesVO alloc] init];
            datesVO.fec_ini = [NSString stringWithFormat:@"%@", [periodoDict valueForKey:@"fec_ini"]];
            datesVO.fec_fin = [NSString stringWithFormat:@"%@", [periodoDict valueForKey:@"fec_fin"]];
            datesVO.color = [NSString stringWithFormat:@"%@", [periodoDict valueForKey:@"color"]];
            datesVO.colorletra = [NSString stringWithFormat:@"%@", [periodoDict valueForKey:@"colorletra"]];
            datesVO.color_marca = [NSString stringWithFormat:@"%@", [periodoDict valueForKey:@"color_marca"]];
            datesVO.num_dias = [NSString stringWithFormat:@"%@", [periodoDict valueForKey:@"num_dias"]];
            id iduStatusRaw = [periodoDict valueForKey:@"idu_estatus"];
            datesVO.idu_estatus = ([iduStatusRaw isKindOfClass:[NSNumber class]]) ? [(NSNumber *)iduStatusRaw intValue] : 0;
            id iduFolioRaw = [periodoDict valueForKey:@"idu_folio"];
            if ([iduFolioRaw isKindOfClass:[NSNumber class]]) {
                datesVO.idu_folio = [(NSNumber *)iduFolioRaw longLongValue];
            } else if ([iduFolioRaw isKindOfClass:[NSString class]]) {
                datesVO.idu_folio = [(NSString *)iduFolioRaw longLongValue];
            } else {
                datesVO.idu_folio = 0;
            }
            NSLog(@"[VacationAction] periodo[%d] idu_folio_raw=%@ class=%@ idu_folio_parsed=%lld keys=%@", i, iduFolioRaw, NSStringFromClass([iduFolioRaw class]), datesVO.idu_folio, [periodoDict allKeys]);
            id iduMarcaRaw = [periodoDict valueForKey:@"idu_marca"];
            datesVO.idu_marca = ([iduMarcaRaw isKindOfClass:[NSNumber class]]) ? [(NSNumber *)iduMarcaRaw intValue] : 0;
            id verMarcaRaw = [periodoDict valueForKey:@"ver_marca"];
            NSArray *verMarca = ([verMarcaRaw isKindOfClass:[NSArray class]]) ? (NSArray *)verMarcaRaw : nil;
            if (!datesVO.idu_marca && verMarca.count > 0) {
                datesVO.idu_marca = 1;
            }
            NSLog(@"[Empalme] periodo[%d] idu_marca=%@ ver_marca_count=%lu idu_marca_parsed=%d", i, iduMarcaRaw, (unsigned long)verMarca.count, datesVO.idu_marca);
            datesVO.nom_estatus = [NSString stringWithFormat:@"%@", [periodoDict valueForKey:@"nom_estatus"]];
            daysValue = daysValue + [datesVO.num_dias floatValue];
            [datesItems addObject:datesVO];
        }
        NSString *totalDays2 = [NSString stringWithFormat:@"%.1f", daysValue];
        if ([totalDays2 containsString:@".5"]) {
            _requestDaysLabel.text = [NSString stringWithFormat:@"%.1f días", daysValue];
        } else {
            _requestDaysLabel.text = [NSString stringWithFormat:@"%.f días", daysValue];
        }

        // Días por agendar = num_totalvacaciones - num_diasagendados
        float scheduleDaysRemaining = holidayVO.num_totalvacaciones - holidayVO.num_diasagendados;
        NSString *preSched = [NSString stringWithFormat:@"%.1f días", scheduleDaysRemaining];
        if ([preSched containsString:@".5"]) {
            _scheduleDaysLabel.text = [NSString stringWithFormat:@"%.1f días", scheduleDaysRemaining];
        } else {
            _scheduleDaysLabel.text = [NSString stringWithFormat:@"%.f días", scheduleDaysRemaining];
        }

        if (IS_IPHONE_5) {
            _requestDaysLabel.textAlignment = NSTextAlignmentCenter;
            _scheduleDaysLabel.textAlignment = NSTextAlignmentCenter;
        }

        BOOL hasEmpalme = NO;
        for (WorkerHolidayDatesVO *vo in datesItems) {
            if (vo.idu_marca == 1) { hasEmpalme = YES; break; }
        }
        [self setSpliceLabelVisible:hasEmpalme];
        [_datesTableView reloadData];
        [_datesTableView setHidden:NO];
    }

    dispatch_after(dispatch_time(DISPATCH_TIME_NOW, (int64_t)(1.0 * NSEC_PER_SEC)), dispatch_get_main_queue(), ^{
        [_workerInfoView setHidden:NO];
        [hud dismiss];
    });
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
            if ([optionNumber isEqualToString:@"8"]) {
                NSMutableArray *result = [[data objectForKey:@"data"] objectForKey:@"response"];
                NSMutableArray *results = [[NSMutableArray alloc] init];
                WorkerHolidayVO *holidayVO = [[WorkerHolidayVO alloc] init];
                holidayVO = [Parser tryParseData:result toObjectOfClass:[WorkerHolidayVO class]];
                _infoVO = holidayVO;
                [_daysInfoVIew setHidden:NO];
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
                                    _daysPendingHeight.constant = 0;
                                    _daysPendingTextHeight.constant = 0;
                                    _daysPendingTextTopConstraint.constant = 0;
                                    _daysPendingTopConstraint.constant = -18;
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
                
                _instructionsMessage = [NSString stringWithFormat:@"%@", holidayVO.des_marca];
                float additionalDays =  holidayVO.num_adicionales;
                NSString *preAdditionalDays = [NSString stringWithFormat:@"%.1f días", additionalDays];
                if ([preAdditionalDays containsString:@".5"]) {
                    _additionalDaysLabel.text = [NSString stringWithFormat:@"%.1f días", additionalDays];
                } else {
                    _additionalDaysLabel.text = [NSString stringWithFormat:@"%.f días", additionalDays];
                }
                
                _messageService = [NSString stringWithFormat:@"%@", holidayVO.des_mensaje];
                _desConfig = [NSString stringWithFormat:@"%@", holidayVO.des_config];
                float totalDays =  holidayVO.num_adicionalesagregadas;
                NSString *preTotalDays = [NSString stringWithFormat:@"%.1f días", totalDays];
                if ([preTotalDays containsString:@".5"]) {
                    _totalDaysLabel.text = [NSString stringWithFormat:@"%.1f días", totalDays];
                } else {
                    _totalDaysLabel.text = [NSString stringWithFormat:@"%.f días", totalDays];
                }
                
                NSString *primaDate2 = holidayVO.fec_primavacacional;
                BOOL hasPrimaDate2 = primaDate2 && primaDate2.length > 0 && ![primaDate2 isEqualToString:@"null"] && ![primaDate2 isEqualToString:@"(null)"];
                _dateDaysLabel.text = hasPrimaDate2 ? primaDate2 : @"";
                // El summary del gerente no trae fec_primavacacional; se consulta el endpoint legacy por num_empleado del colaborador.
                [self loadPrimaVacacionalForWorker];

                float directivoDays = holidayVO.num_diasdirectivos;
                NSString *preDirectivoDays = [NSString stringWithFormat:@"%.1f días", directivoDays];
                if ([preDirectivoDays containsString:@".5"]) {
                    _directivoDaysLabel.text = [NSString stringWithFormat:@"%.1f días", directivoDays];
                } else {
                    _directivoDaysLabel.text = [NSString stringWithFormat:@"%.f días", directivoDays];
                }
                [self updateDirectivoRowVisible:holidayVO.employeeCategory];

                // Días por agendar = num_totalvacaciones - num_diasagendados
                {
                    float scheduleDays2 = holidayVO.num_totalvacaciones - holidayVO.num_diasagendados;
                    NSString *preScheduleDays2 = [NSString stringWithFormat:@"%.1f días", scheduleDays2];
                    if ([preScheduleDays2 containsString:@".5"]) {
                        _scheduleDaysLabel.text = [NSString stringWithFormat:@"%.1f días", scheduleDays2];
                    } else {
                        _scheduleDaysLabel.text = [NSString stringWithFormat:@"%.f días", scheduleDays2];
                    }
                }

                [self updateHeaderCountersWithPending:holidayVO.num_diasporautorizar scheduled:holidayVO.num_diasautorizados];
                
                NSMutableArray *ops = [[[data objectForKey:@"data"] objectForKey:@"response"] objectForKey:@"periodos"];
                if (ops.count > 0) {
                    float daysValue = 0;
                    [holidayVO.periodos removeAllObjects];
                    for(int i=0;i<ops.count;i++) {
                        WorkerHolidayDatesVO *datesVO = [[WorkerHolidayDatesVO alloc] init];
                        datesVO.fec_ini = [NSString stringWithFormat:@"%@", [ops[i] valueForKey:@"fec_ini"]];
                        datesVO.fec_fin = [NSString stringWithFormat:@"%@", [ops[i] valueForKey:@"fec_fin"]];
                        datesVO.color = [NSString stringWithFormat:@"%@", [ops[i] valueForKey:@"color"]];
                        datesVO.colorletra = [NSString stringWithFormat:@"%@", [ops[i] valueForKey:@"colorletra"]];
                        datesVO.color_marca = [NSString stringWithFormat:@"%@", [ops[i] valueForKey:@"color_marca"]];
                        datesVO.num_dias = [NSString stringWithFormat:@"%@", [ops[i] valueForKey:@"num_dias"]];
                        NSNumber *iduStatus = [ops[i] valueForKey:@"idu_estatus"];
                        datesVO.idu_estatus = [iduStatus intValue];
                        NSNumber *iduFolio = [ops[i] valueForKey:@"idu_folio"];
                        datesVO.idu_folio = [iduFolio longLongValue];
                        NSNumber *iduMarca = [ops[i] valueForKey:@"idu_marca"];
                        datesVO.idu_marca = [iduMarca intValue];
                        NSArray *marcaArray = [ops[i] valueForKey:@"ver_marca"];
                        if (!datesVO.idu_marca && [marcaArray isKindOfClass:[NSArray class]] && marcaArray.count > 0) {
                            datesVO.idu_marca = 1;
                        }
                        datesVO.nom_estatus = [NSString stringWithFormat:@"%@", [ops[i] valueForKey:@"nom_estatus"]];
                        datesVO.num_dias = [NSString stringWithFormat:@"%@", [ops[i] valueForKey:@"num_dias"]];
                        daysValue = daysValue + [datesVO.num_dias floatValue];
                        [datesItems addObject: datesVO];
                    }
                    NSString *totalDays = [NSString stringWithFormat:@"%.1f", daysValue];
                    if ([totalDays containsString:@".5"]) {
                        _requestDaysLabel.text = [NSString stringWithFormat:@"%.1f días", daysValue];
                    } else {
                        _requestDaysLabel.text = [NSString stringWithFormat:@"%.f días", daysValue];
                    }

                    // Días por agendar = num_totalvacaciones - num_diasagendados
                    float scheduleDaysRem = holidayVO.num_totalvacaciones - holidayVO.num_diasagendados;
                    NSString *preSchedRem = [NSString stringWithFormat:@"%.1f días", scheduleDaysRem];
                    if ([preSchedRem containsString:@".5"]) {
                        _scheduleDaysLabel.text = [NSString stringWithFormat:@"%.1f días", scheduleDaysRem];
                    } else {
                        _scheduleDaysLabel.text = [NSString stringWithFormat:@"%.f días", scheduleDaysRem];
                    }

                    if (IS_IPHONE_5) {
                        _requestDaysLabel.textAlignment = NSTextAlignmentCenter;
                        _scheduleDaysLabel.textAlignment = NSTextAlignmentCenter;
                    }

                    BOOL hasEmpalme2 = NO;
                    for (WorkerHolidayDatesVO *vo in datesItems) {
                        if (vo.idu_marca == 1) { hasEmpalme2 = YES; break; }
                    }
                    [self setSpliceLabelVisible:hasEmpalme2];
                    [_datesTableView reloadData];
                    [_datesTableView setHidden:NO];
                }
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
                    
                    _sendHolidaysOn = NO;
                    [_headerTitleLabel setHidden:NO];
                    [_rejectButton setHidden:YES];
                    [_autorizationButton setHidden:YES];
                    for(int i=0;i<selectItems.count;i++) {
                        NSIndexPath *checkIndexpath = selectItems[i];
                        HolidayDatesTableViewCell *cell = (HolidayDatesTableViewCell *)[_datesTableView cellForRowAtIndexPath:checkIndexpath];
                        cell.selectImage.image = [UIImage imageNamed:@"icnNoSeleccionado"];
                    }
                    [selectItems removeAllObjects];
                    [_backButton setImage:[UIImage imageNamed:@"wv_left_icon"] forState:UIControlStateNormal];
                    
                    [dataArray removeAllObjects];
                    [datesItems removeAllObjects];
                    [_datesTableView reloadData];
                    [self startService];
                    [hud dismiss];
                });
            }
            dispatch_after(dispatch_time(DISPATCH_TIME_NOW, (int64_t)(1.0 * NSEC_PER_SEC)), dispatch_get_main_queue(), ^{
                [_workerInfoView setHidden:NO];
                [hud dismiss];
            });
        }
    } errorBlock:^(id error) {
        [hud dismiss];
        [self showNewAlertWithTitle:@"Alerta" andMessage:@"Servicio no disponible en este momento, intente más tarde" titleButton:@"Aceptar" setAcceptBlock:^{[self backNavigation];} btnCancel:NO andSetCancel:nil];
    }];
}

#pragma mark - Show new Alert
-(void) showNewAlertWithTitle:(NSString *)title andMessage:(NSString*)message titleButton:(NSString*)titleBtn setAcceptBlock:(void(^)(void))accept btnCancel:(BOOL)btnCancel andSetCancel:(void(^)(void))cancel{
    AlertViewController *alert = [[AlertViewController alloc] initWithNibName:@"AlertViewController" bundle:[NSBundle mainBundle]];
    [alert setAcceptBlock:accept];
    [alert setCancelBlock:cancel];
    [alert restartView];
    alert.modalPresentationStyle = UIModalPresentationFullScreen;
    alert.modalPresentationStyle = UIModalPresentationCustom;
    [self presentViewController:alert animated:YES completion:nil];
    [alert imageHidden];
    if(!btnCancel) {
        [alert buttonCancelHidden];
    } else {
        alert.lblMessageTobtnOk.constant = 0;
        [alert correctSizeFromTwoButton];
        [alert.btnCancel setTitle:@"No" forState:UIControlStateNormal];
    }
    [alert.secondBtnAccept setTitle:titleBtn forState:UIControlStateNormal];
    alert.lblTitle.text = title;
    alert.lblMessage.text = message;
    [alert.btnAccept setTitle:titleBtn forState:UIControlStateNormal];

    _sendHolidaysOn = NO;
    [_headerTitleLabel setHidden:NO];
    [_rejectButton setHidden:YES];
    [_autorizationButton setHidden:YES];
    for(int i=0;i<selectItems.count;i++) {
        NSIndexPath *checkIndexpath = selectItems[i];
        HolidayDatesTableViewCell *cell = (HolidayDatesTableViewCell *)[_datesTableView cellForRowAtIndexPath:checkIndexpath];
         cell.selectImage.image = [UIImage imageNamed:@"icnNoSeleccionado"];
    }
    [selectItems removeAllObjects];
    [_backButton setImage:[UIImage imageNamed:@"wv_left_icon"] forState:UIControlStateNormal];

    [hud dismiss];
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

- (BOOL)canAuthorizePeriod:(WorkerHolidayDatesVO *)datesVO {
    // Misma lógica que Android: solo las solicitudes Pendientes (estatus 1) se pueden seleccionar
    // para autorizar, rechazar o reagendar.
    BOOL isPending = datesVO.idu_estatus == 1 || [[datesVO.nom_estatus lowercaseString] ?: @"" containsString:@"pendiente"];
    if (!isPending) return NO;

    // Ocultar si fec_ini ya pasó o es hoy (solo se puede autorizar si es fecha futura)
    NSString *dateStr = datesVO.fec_ini ?: @"";
    NSRange commaRange = [dateStr rangeOfString:@", "];
    if (commaRange.location != NSNotFound)
        dateStr = [dateStr substringFromIndex:commaRange.location + commaRange.length];
    if (dateStr.length > 10) dateStr = [dateStr substringToIndex:10];

    NSArray *parts = [dateStr componentsSeparatedByString:@"-"];
    if (parts.count < 3) return NO;
    NSString *p0 = [parts[0] stringByTrimmingCharactersInSet:[NSCharacterSet whitespaceCharacterSet]];
    NSString *p1 = [parts[1] stringByTrimmingCharactersInSet:[NSCharacterSet whitespaceCharacterSet]];
    NSString *p2 = [parts[2] stringByTrimmingCharactersInSet:[NSCharacterSet whitespaceCharacterSet]];
    int dateTotalIni = (p0.length == 4)
        ? [[NSString stringWithFormat:@"%@%@%@", p0, p1, p2] intValue]  // YYYY-MM-DD
        : [[NSString stringWithFormat:@"%@%@%@", p2, p1, p0] intValue]; // DD-MM-YYYY

    NSDateFormatter *fmt = [[NSDateFormatter alloc] init];
    [fmt setDateFormat:@"yyyyMMdd"];
    int dateCheck = [[fmt stringFromDate:[NSDate date]] intValue];

    return dateCheck < dateTotalIni;
}

- (void)checkCalendar:(NSString *)indexString {
    WorkerHolidayDatesVO *datesdetailVO = datesItems[[indexString intValue]];
    _datesSrings = [NSString stringWithFormat:@"%@;%@;%@", datesdetailVO.fec_ini, datesdetailVO.fec_fin, datesdetailVO.num_dias];
    ManagerWorkerSpliceViewController *navigation = [[ManagerWorkerSpliceViewController alloc]initWithNibName:@"ManagerWorkerSpliceViewController" bundle:[NSBundle mainBundle]];
    navigation.workerVO = _workerVO;
    navigation.datesString = _datesSrings;
    navigation.infoVO = _infoVO;
    navigation.iduFolio = datesdetailVO.idu_folio;
    if (datesdetailVO.idu_marca == 1) {
        navigation.marcaOn = YES;
    }
    
    [self.navigationController pushViewController:navigation animated:YES];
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

-(void)rejectMessage:(NSString *)comment {
    NSMutableArray *foliosToReject = [[NSMutableArray alloc] init];
    for(int i=0;i<(int)datesItems.count;i++) {
        WorkerHolidayDatesVO *datesdetailVO = datesItems[i];
        NSNumber *indexNumber = [NSNumber numberWithInt:i];
        if ([dataArray containsObject:indexNumber]) {
            [foliosToReject addObject:[NSString stringWithFormat:@"%lld", datesdetailVO.idu_folio]];
        }
    }
    if (foliosToReject.count == 0) return;
    hud = [[YBHud alloc] initWithHudType:DGActivityIndicatorAnimationTypeBallBeat andText:@"Cargando"];
    [hud showInView:self.view animated:YES];
    [self sendActionForFolios:foliosToReject action:@"REJECT" comment:comment index:0 jobIds:[NSMutableArray array]];
}

-(void)calendarAutorization:(NSString *)comment {
    hud = [[YBHud alloc] initWithHudType:DGActivityIndicatorAnimationTypeBallBeat andText:@"Cargando"];
    [hud showInView:self.view animated:YES];

    // 1) Expandir cada periodo (rango) a días individuales con tipo/turno/duration (formato OAS)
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
                // Mismo default que el colaborador (WorkerHolidayDashboardViewController)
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

    // Validación: días solicitados no pueden exceder los disponibles del colaborador (num_totalvacaciones - num_diasagendados)
    float availableDays = _infoVO.num_totalvacaciones - _infoVO.num_diasagendados;
    float requestedDays = 0;
    for (NSDictionary *item in combined) {
        requestedDays += [item[@"duration"] floatValue];
    }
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

    // 3) Agrupar por días consecutivos (igual que el colaborador / Android splitVacationDatesByConsecutiveDays)
    //    Si los días son consecutivos → un solo grupo (un solo request). Si hay gaps → grupos separados.
    NSCalendar *cal = [NSCalendar calendarWithIdentifier:NSCalendarIdentifierGregorian];
    NSMutableArray<NSMutableArray*> *groups = [NSMutableArray array];
    NSMutableArray *currentGroup = [NSMutableArray array];
    NSDate *prevDate = nil;
    for (NSDictionary *item in combined) {
        NSDate *date = item[@"nsdate"];
        if (prevDate != nil) {
            NSDateComponents *diff = [cal components:NSCalendarUnitDay fromDate:prevDate toDate:date options:0];
            if (diff.day > 1) {
                if (currentGroup.count > 0) {
                    [groups addObject:currentGroup];
                    currentGroup = [NSMutableArray array];
                }
            }
        }
        NSDictionary *entry = @{@"date": item[@"date"], @"duration": item[@"duration"],
                                @"tipo": item[@"tipo"], @"turno": item[@"turno"]};
        [currentGroup addObject:entry];
        prevDate = date;
    }
    if (currentGroup.count > 0) [groups addObject:currentGroup];

    if (groups.count == 0) {
        [hud dismiss];
        return;
    }

    // 4) Enviar un request por grupo (igual que el colaborador)
    [self sendManagerVacationGroupsAtIndex:0 fromGroups:groups comment:comment];
}

-(void)sendManagerVacationGroupsAtIndex:(NSUInteger)index fromGroups:(NSArray<NSArray*>*)groups comment:(NSString *)comment {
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

            // Si hay más grupos, encadenar el siguiente request
            BOOL notStarted = NO;
            [ManagerHolidaysWS collectAutoApprovalJobFromResponse:data jobIds:self.approvalJobIds notStarted:&notStarted];
            if (notStarted) self.approvalNotStarted = YES;

            NSUInteger next = index + 1;
            if (next < groups.count) {
                [self sendManagerVacationGroupsAtIndex:next fromGroups:groups comment:comment];
                return;
            }

            // Todos los grupos enviados con éxito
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

// Consulta la prima vacacional del colaborador que se está viendo (NO del gerente logueado).
// El summary no trae fec_primavacacional, por eso usamos el endpoint legacy /v1/primavacacional/consulta.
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
                NSLog(@"[PrimaVacacionalGerente] Excepcion: %@", e);
            }
        });
    } errorBlock:^(id error) {
        NSLog(@"[PrimaVacacionalGerente] Error: %@", error);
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
        _workerInfoViewHeight.constant = [self expandedInfoHeight];
    }
}

// Altura del card expandido; sin row directivo se resta su alto (32) + separación (11).
- (CGFloat)expandedInfoHeight {
    return _hasDirectivoDays ? 365 : 365 - 43;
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


// Contadores del encabezado ("Vacaciones por autorizar" / "Vacaciones agendadas"). Se actualizan u ocultan
// en cada recarga para que no se quede el valor anterior cuando llega a 0 (igual que Android).
- (void)updateHeaderCountersWithPending:(float)pendingDays scheduled:(float)scheduledDays {
    [self setHeaderCounterTitle:_holidaysAutorizationLabel value:_holidaysAutorizationDaysLabel titleHeight:_holidaysAutorizationHeight valueHeight:_holidaysAutorizationDaysHeight days:pendingDays];
    [self setHeaderCounterTitle:_holidaysScheduleLabel value:_holidaysScheduleDaysLabel titleHeight:_holidaysScheduleHeight valueHeight:_holidaysScheduleDaysHeight days:scheduledDays];
    if (!_checkInfoView) {
        _workerInfoViewHeight.constant = [self collapsedInfoHeight];
    }
}

- (void)setHeaderCounterTitle:(UILabel *)titleLabel value:(UILabel *)valueLabel titleHeight:(NSLayoutConstraint *)titleHeight valueHeight:(NSLayoutConstraint *)valueHeight days:(float)days {
    BOOL show = days > 0;
    if (show) {
        NSString *pre = [NSString stringWithFormat:@"%.1f", days];
        NSString *number = [pre hasSuffix:@".0"] ? [NSString stringWithFormat:@"%.f", days] : pre;
        valueLabel.text = [NSString stringWithFormat:@"%@ %@", number, days == 1 ? @"día" : @"días"];
    }
    titleHeight.constant = show ? 15 : 0;
    valueHeight.constant = show ? 15 : 0;
    [titleLabel setHidden:!show];
    [valueLabel setHidden:!show];
}

// Altura del card colapsado: base + 15 por cada contador visible.
- (CGFloat)collapsedInfoHeight {
    CGFloat height = 102;
    if (!_holidaysAutorizationDaysLabel.hidden) height += 15;
    if (!_holidaysScheduleDaysLabel.hidden) height += 15;
    return height;
}


- (void)dealloc {
    [[NSNotificationCenter defaultCenter] removeObserver:self name:HolidaysVacationJobsDidFinishNotification object:nil];
}

- (void)holidayJobsDidFinish:(NSNotification *)notification {
    // Solo si sigue visible y sin un modal encima (selector o comentarios), para no perder una selección en curso.
    if (!self.isViewLoaded || !self.view.window || self.presentedViewController) return;
    [dataArray removeAllObjects];
    [datesItems removeAllObjects];
    [_datesTableView reloadData];
    [self startService];
}

@end
