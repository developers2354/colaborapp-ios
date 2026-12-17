//
//  WorkerHolidayDashboardViewController.m
//  KokoTemplate
//
//  Created by Sergio on 6/27/19.
//  Copyright © 2019 Kokonut. All rights reserved.
//

#import "WorkerHolidayDashboardViewController.h"
#import "WorkerHolidayVO.h"
#import "WorkerHolidayDatesVO.h"
#import "HolidayDatesTableViewCell.h"
#import "WorkerCalendarViewController.h"
#import "HolidayStatusViewController.h"
#import "HolidayBonusVO.h"
#import "Colaborador.h"
#import "ManagerWorkerCalendarViewController.h"
#import "CommentModalViewController.h"
#import "Utils.h"
#define CELL_LIST_ID @"HolidaysDatesCell"

@interface WorkerHolidayDashboardViewController () <PushNavigationDelegate, MnagerWorkerCalendarViewControllerDelegate, ManagerCommentModalDelegate> {
    WorkerHolidayDatesVO *_editingPeriodVO;   // periodo pendiente que el colaborador está editando
    NSMutableDictionary  *_editingCalendarData; // fechas que devolvió el selector
    YBHud *hud;
    SWRevealViewController *revealController;
    NSMutableArray*datesItems;
    NSMutableArray*calendarDays;
    NSMutableArray*selectItems;
    NSMutableArray *daysCompleteFromCalendar;
    NSMutableArray *halfDaysFromCalendar;
    AppDelegate *appDel;
    PollsCheck *pollCheck;
    GetSectionIDandImage *getStuff;
    DeskChatViewController *action;
    NSString *seccion;
    NSString *accessWorker;
    WorkerHolidayVO *_currentHolidayVO;
}

@property (weak, nonatomic) IBOutlet UIView *headerView;
@property (weak, nonatomic) IBOutlet UILabel *headerTitleLabel;
@property (weak, nonatomic) IBOutlet UIButton *backButton;
@property (weak, nonatomic) IBOutlet UIButton *daysButton;
@property (weak, nonatomic) IBOutlet UIButton *cancelButton;
@property (weak, nonatomic) IBOutlet UILabel *decisionDaysLabel;
@property (weak, nonatomic) IBOutlet UILabel *pendingDayslabel;
@property (weak, nonatomic) IBOutlet UILabel *addtiionalPendingDaysLabel;
@property (weak, nonatomic) IBOutlet UILabel *totalRegisterDaysLabel;
@property (weak, nonatomic) IBOutlet UILabel *holidayBonusLabel;
@property (weak, nonatomic) IBOutlet UIView *daysView;
@property (weak, nonatomic) IBOutlet NSLayoutConstraint *dasyViewHeight; // Constraint Height de DaysView
@property (weak, nonatomic) IBOutlet UILabel *daysPendingTextLabel;
@property (weak, nonatomic) IBOutlet NSLayoutConstraint *daysPendingTextHeight;
@property (weak, nonatomic) IBOutlet NSLayoutConstraint *daysPendingHeight;
@property (weak, nonatomic) IBOutlet UILabel *pendingDaysLine;
@property (weak, nonatomic) IBOutlet NSLayoutConstraint *pendingDaysTopConstraint; // TopConstraint de pending days
@property (weak, nonatomic) IBOutlet NSLayoutConstraint *pendingAmmountDaysTopConstraint;
@property (weak, nonatomic) IBOutlet UIButton *scheduleHolidaysButton;
@property (weak, nonatomic) IBOutlet UILabel *daysSelectedLabel;
@property (weak, nonatomic) IBOutlet UITableView *datesTableView;
@property (weak, nonatomic) IBOutlet UIView *scheduleView;
@property (weak, nonatomic) IBOutlet UILabel *totalDaysRequestLabel;
@property (weak, nonatomic) IBOutlet UILabel *pendingDaysDayLabel;
@property (weak, nonatomic) IBOutlet UIButton *scheduleMoreHolidaysButton;
@property (weak, nonatomic) IBOutlet UIButton *requestAllButton;
@property (weak, nonatomic) IBOutlet NSLayoutConstraint *scheduleButtonToTableConstraint; // Constraint de scheduleButton a Tabla
@property (weak, nonatomic) IBOutlet NSLayoutConstraint *daysLabelTopConstraint; // Constraint de days label top
@property (weak, nonatomic) IBOutlet NSLayoutConstraint *daysButtonTopConstraint; // Constraint de days button top

@property (weak, nonatomic) IBOutlet UILabel *scheduleHolidaysLabel;
@property (weak, nonatomic) IBOutlet UILabel *scheduleHolidaysDaysLabel;
@property (weak, nonatomic) IBOutlet UILabel *holidaysLabelTitle;

@property (weak, nonatomic) IBOutlet UIButton *pollButton;

@property (weak, nonatomic) IBOutlet UILabel *availabelTextLabel;
@property (weak, nonatomic) IBOutlet UILabel *additionalTextLabel;
@property (weak, nonatomic) IBOutlet UILabel *totalRegisterTextLabel;
@property (weak, nonatomic) IBOutlet UILabel *dateTextLabel;

@property (nonatomic) BOOL displayOn;
@property (nonatomic) BOOL cancelOn;
@property (nonatomic) BOOL sendHolidaysOn;
@property (nonatomic) BOOL calendarDaysOn;
@property (nonatomic, assign) int indexValue;
@property (strong, nonatomic) NSString *instructionsMessage;
@property (strong, nonatomic) NSString *clvMessage;
@property (strong, nonatomic) NSString *messageService;
@property (strong, nonatomic) NSString *clvHalfDay;
@property (strong, nonatomic) NSString *messageHalfDays;
@property (weak, nonatomic) IBOutlet UIImageView *redPointImage;
@property (weak, nonatomic) IBOutlet UIImageView *editIconImage;
@property (weak, nonatomic) IBOutlet NSLayoutConstraint *pencilWidthConstraint;
@property (strong, nonatomic) NSString *desConfig;
@property (weak, nonatomic) IBOutlet UIButton *chatButton;
@property (weak, nonatomic) IBOutlet UIImageView *notificationBadgeZendesk;
@property (weak, nonatomic) IBOutlet NSLayoutConstraint *chatLeadingConstraint;
@property (weak, nonatomic) IBOutlet NSLayoutConstraint *chatBadgeLeadingConstraint;

// Labels programáticos para días adicionales nómina directivo
@property (nonatomic, strong) UILabel *directivoDaysTextLabel;
@property (nonatomic, strong) UILabel *directivoDaysValueLabel;

// Labels programáticos para "Vacaciones por autorizar" (num_diasporautorizar), arriba de "Vacaciones agendadas"
@property (nonatomic, strong) UILabel *pendingAuthTextLabel;
@property (nonatomic, strong) UILabel *pendingAuthValueLabel;
@property (nonatomic) float pendingAuthDays;
// Constraints top del XIB (agendadas, días de vacaciones) que se recorren cuando se muestran ambos contadores
@property (nonatomic, strong) NSArray<NSLayoutConstraint *> *scheduleRowsTopConstraints;
@property (nonatomic, strong) NSArray<NSNumber *> *scheduleRowsTopConstants;

// Selector de tipo de vacaciones (igual que Android dropdown absenceType)
@property (nonatomic, strong) NSMutableArray *vacationTypes;   // NSDictionary {id, name, diasDisponibles, fechaLimite?}
@property (nonatomic, strong) NSString *selectedAbsenceTypeId;
@property (nonatomic, strong) UIView *vacationTypeContainerView;
@property (nonatomic, strong) UIButton *vacationTypeButton;
@property (nonatomic, assign) BOOL isLoadingVacationTypes;

@end

@implementation WorkerHolidayDashboardViewController

- (void)viewDidLoad {
    _indexValue = 0;
    [super viewDidLoad];
    action = [[DeskChatViewController alloc]init];
    [_holidaysLabelTitle setHidden:YES];
    [_daysButton setHidden:YES];
    appDel = (AppDelegate*) [UIApplication sharedApplication].delegate;
    appDel.delegateForNavigation = self;
    appDel.holidaysOn = NO;
    NSString *zero = @"0";
    [[NSUserDefaults standardUserDefaults] setObject:zero forKey:@"HOLIDAY_NUMBER"];
    [[NSUserDefaults standardUserDefaults] synchronize];
    [self hideDaysDetail];
    _clvHalfDay = [[NSString alloc] init];
    datesItems = [[NSMutableArray alloc] init];
    selectItems = [[NSMutableArray alloc] init];
    calendarDays = [[NSMutableArray alloc] init];
    daysCompleteFromCalendar = [[NSMutableArray alloc] init];
    halfDaysFromCalendar = [[NSMutableArray alloc] init];
    [_daysSelectedLabel setHidden:YES];
    [_datesTableView setHidden:YES];
    _datesTableView.delegate = self;
    _datesTableView.dataSource = self;
    _datesTableView.tableFooterView = [[UIView alloc] init];
    _datesTableView.separatorStyle = UITableViewCellSeparatorStyleNone;
    _datesTableView.sectionHeaderHeight = 0;
    _datesTableView.sectionFooterHeight = 0;
    if (@available(iOS 15.0, *)) {
        _datesTableView.sectionHeaderTopPadding = 0;
    }
    _instructionsMessage = [[NSString alloc] init];
    _desConfig = [[NSString alloc] init];
    _clvMessage = [[NSString alloc] init];
    _messageService = [[NSString alloc] init];
    _messageHalfDays = [[NSString alloc] init];
    GeneralTimer *timer = [[GeneralTimer alloc] init];
    seccion = @"10";
    accessWorker =@"1";
    [timer sendVisits:seccion access:accessWorker];
    if (_fromManagerOptions != YES) {
        GeneralTimer *timer = [[GeneralTimer alloc] init];
        [timer startTimer];
        [[NSUserDefaults standardUserDefaults] synchronize];
        pollCheck = [[PollsCheck alloc] init];
        if ([pollCheck checkPolls]) {
            [_redPointImage setHidden:NO];
        }
        [_pollButton setUserInteractionEnabled:YES];
        [_pollButton setHidden:NO];
        _chatLeadingConstraint.constant = 0;
        _chatBadgeLeadingConstraint.constant = 5;
    }
    // RF2: la fecha de prima vacacional es de solo lectura (sin lápiz ni cambio de quincena)
    [_editIconImage setHidden:YES];
    _pencilWidthConstraint.constant = 0;
    getStuff = [[GetSectionIDandImage alloc] init];
    if (IS_IPHONE_5) {
        UIFont *font = _availabelTextLabel.font;
        _availabelTextLabel.font = [font fontWithSize:10];
        _additionalTextLabel.font = [font fontWithSize:10];
        _pendingDayslabel.font = [font fontWithSize:10];
        _totalRegisterTextLabel.font = [font fontWithSize:10];
        _dateTextLabel.font = [font fontWithSize:10];
        _daysPendingTextLabel.font = [font fontWithSize:10];
        _holidayBonusLabel.font = [font fontWithSize:10];
    }

    // Labels programáticos: días adicionales nómina directivo (igual que Android num_diasdirectivos)
    _directivoDaysTextLabel = [[UILabel alloc] init];
    _directivoDaysTextLabel.translatesAutoresizingMaskIntoConstraints = NO;
    _directivoDaysTextLabel.font = _totalRegisterTextLabel.font;
    _directivoDaysTextLabel.textColor = _totalRegisterTextLabel.textColor;
    _directivoDaysTextLabel.text = @"Días adicionales por nómina directivo";
    _directivoDaysTextLabel.numberOfLines = 1;
    _directivoDaysTextLabel.adjustsFontSizeToFitWidth = YES;
    _directivoDaysTextLabel.hidden = YES;
    [_daysView addSubview:_directivoDaysTextLabel];

    _directivoDaysValueLabel = [[UILabel alloc] init];
    _directivoDaysValueLabel.translatesAutoresizingMaskIntoConstraints = NO;
    _directivoDaysValueLabel.font = _totalRegisterDaysLabel.font;
    _directivoDaysValueLabel.textColor = _totalRegisterDaysLabel.textColor;
    _directivoDaysValueLabel.textAlignment = NSTextAlignmentRight;
    _directivoDaysValueLabel.hidden = YES;
    [_daysView addSubview:_directivoDaysValueLabel];

    [NSLayoutConstraint activateConstraints:@[
        [_directivoDaysTextLabel.topAnchor constraintEqualToAnchor:_totalRegisterTextLabel.bottomAnchor constant:6],
        [_directivoDaysTextLabel.leadingAnchor constraintEqualToAnchor:_totalRegisterTextLabel.leadingAnchor],
        [_directivoDaysTextLabel.widthAnchor constraintEqualToAnchor:_totalRegisterTextLabel.widthAnchor],
        [_directivoDaysValueLabel.topAnchor constraintEqualToAnchor:_totalRegisterDaysLabel.bottomAnchor constant:6],
        [_directivoDaysValueLabel.trailingAnchor constraintEqualToAnchor:_totalRegisterDaysLabel.trailingAnchor],
        [_directivoDaysValueLabel.widthAnchor constraintEqualToAnchor:_totalRegisterDaysLabel.widthAnchor],
    ]];

    [self setupPendingAuthRow];

    // Selector tipo de vacaciones — igual que Android dropdown absenceType
    _vacationTypes = [NSMutableArray array];
    _isLoadingVacationTypes = NO;

    _vacationTypeContainerView = [[UIView alloc] init];
    _vacationTypeContainerView.translatesAutoresizingMaskIntoConstraints = NO;
    _vacationTypeContainerView.backgroundColor = [UIColor colorNamed:@"Background body"];
    _vacationTypeContainerView.hidden = YES;
    [_scheduleView.superview addSubview:_vacationTypeContainerView];

    UILabel *typeTitleLabel = [[UILabel alloc] init];
    typeTitleLabel.translatesAutoresizingMaskIntoConstraints = NO;
    typeTitleLabel.text = @"Tipo de vacaciones";
    typeTitleLabel.font = [UIFont systemFontOfSize:12];
    typeTitleLabel.textColor = [UIColor colorNamed:@"Caption_fondoDeAhorro"];
    [_vacationTypeContainerView addSubview:typeTitleLabel];

    _vacationTypeButton = [[UIButton alloc] init];
    _vacationTypeButton.translatesAutoresizingMaskIntoConstraints = NO;
    [_vacationTypeButton setTitle:@"Seleccionar tipo..." forState:UIControlStateNormal];
    [_vacationTypeButton setTitleColor:[UIColor colorNamed:@"Caption_Login"] forState:UIControlStateNormal];
    _vacationTypeButton.contentHorizontalAlignment = UIControlContentHorizontalAlignmentLeft;
    _vacationTypeButton.contentEdgeInsets = UIEdgeInsetsMake(0, 12, 0, 36);
    _vacationTypeButton.layer.borderWidth = 1;
    _vacationTypeButton.layer.borderColor = [UIColor colorWithRed:0.75 green:0.75 blue:0.75 alpha:1].CGColor;
    _vacationTypeButton.layer.cornerRadius = 10;
    _vacationTypeButton.clipsToBounds = YES;

    // Flecha dropdown en el lado derecho
    UIImageView *arrowImageView = [[UIImageView alloc] initWithImage:[UIImage systemImageNamed:@"chevron.down"]];
    if (!arrowImageView.image) {
        // Fallback para iOS < 13: triángulo dibujado
        UIGraphicsBeginImageContextWithOptions(CGSizeMake(12, 8), NO, 0);
        UIBezierPath *arrow = [UIBezierPath bezierPath];
        [arrow moveToPoint:CGPointMake(0, 0)];
        [arrow addLineToPoint:CGPointMake(12, 0)];
        [arrow addLineToPoint:CGPointMake(6, 8)];
        [arrow closePath];
        [[UIColor colorWithRed:0.5 green:0.5 blue:0.5 alpha:1] setFill];
        [arrow fill];
        UIImage *fallbackArrow = UIGraphicsGetImageFromCurrentImageContext();
        UIGraphicsEndImageContext();
        arrowImageView = [[UIImageView alloc] initWithImage:fallbackArrow];
    }
    arrowImageView.translatesAutoresizingMaskIntoConstraints = NO;
    arrowImageView.tintColor = [UIColor colorNamed:@"Caption_Login"];
    arrowImageView.contentMode = UIViewContentModeScaleAspectFit;
    [_vacationTypeButton addSubview:arrowImageView];
    [NSLayoutConstraint activateConstraints:@[
        [arrowImageView.trailingAnchor constraintEqualToAnchor:_vacationTypeButton.trailingAnchor constant:-12],
        [arrowImageView.centerYAnchor constraintEqualToAnchor:_vacationTypeButton.centerYAnchor],
        [arrowImageView.widthAnchor constraintEqualToConstant:14],
        [arrowImageView.heightAnchor constraintEqualToConstant:14],
    ]];

    [_vacationTypeButton addTarget:self action:@selector(showVacationTypePicker) forControlEvents:UIControlEventTouchUpInside];
    [_vacationTypeContainerView addSubview:_vacationTypeButton];

    [NSLayoutConstraint activateConstraints:@[
        [_vacationTypeContainerView.bottomAnchor constraintEqualToAnchor:_scheduleView.topAnchor constant:-4],
        [_vacationTypeContainerView.leadingAnchor constraintEqualToAnchor:_scheduleView.leadingAnchor],
        [_vacationTypeContainerView.trailingAnchor constraintEqualToAnchor:_scheduleView.trailingAnchor],
        [_vacationTypeContainerView.heightAnchor constraintEqualToConstant:62],
        [typeTitleLabel.topAnchor constraintEqualToAnchor:_vacationTypeContainerView.topAnchor constant:4],
        [typeTitleLabel.leadingAnchor constraintEqualToAnchor:_vacationTypeContainerView.leadingAnchor constant:16],
        [typeTitleLabel.trailingAnchor constraintEqualToAnchor:_vacationTypeContainerView.trailingAnchor constant:-16],
        [_vacationTypeButton.topAnchor constraintEqualToAnchor:typeTitleLabel.bottomAnchor constant:4],
        [_vacationTypeButton.leadingAnchor constraintEqualToAnchor:_vacationTypeContainerView.leadingAnchor constant:16],
        [_vacationTypeButton.trailingAnchor constraintEqualToAnchor:_vacationTypeContainerView.trailingAnchor constant:-16],
        [_vacationTypeButton.heightAnchor constraintEqualToConstant:36],
    ]];

    revealController = [self revealViewController];
    int manager = [SimplePersistance GetUserInfo].EsGte;
    int substitute = [SimplePersistance GetUserInfo].EsSuplente;
    if ((manager != 1 && substitute != 1)) {
        pollCheck = [[PollsCheck alloc] init];
        if ([pollCheck checkPolls]) {
            [_redPointImage setHidden:NO];
            [_pollButton setUserInteractionEnabled:YES];
            GeneralTimer *timer = [[GeneralTimer alloc] init];
            [timer startTimer];
            [[NSUserDefaults standardUserDefaults] synchronize];
        }
        if (revealController) {
                revealController.delegate = self;
                [revealController panGestureRecognizer];
                [revealController tapGestureRecognizer];
                //Add an image to your project & set that image here.
                
                [revealController.panGestureRecognizer setEnabled:YES];
                [revealController.tapGestureRecognizer setEnabled:YES];
                
                // Origin Validation
                UserVO *user = [SimplePersistance GetUserInfo];
                if(user.beneficiosDesdeMenu){
                    [_backButton addTarget:revealController action:@selector(revealToggle:) forControlEvents:UIControlEventTouchUpInside];
                }
        }
    }
}

- (void)viewWillAppear:(BOOL)animated {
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
    _sendHolidaysOn = NO;
    _calendarDaysOn = NO;
    [calendarDays removeAllObjects];
    [daysCompleteFromCalendar removeAllObjects];
    [halfDaysFromCalendar removeAllObjects];
    [_cancelButton setHidden:YES];
    _cancelOn = NO;
    [_scheduleHolidaysButton setHidden:YES];
    _scheduleButtonToTableConstraint.constant = 19;
    _daysSelectedLabel.text = @"Períodos seleccionados";
    [_scheduleHolidaysButton setHidden:NO];
    [_daysSelectedLabel setHidden:YES];
    [_scheduleView setHidden:YES];
    _selectedAbsenceTypeId = nil;
    [_vacationTypeButton setTitle:@"Seleccionar tipo..." forState:UIControlStateNormal];
    [_vacationTypeButton setTitleColor:[UIColor colorNamed:@"Caption_Login"] forState:UIControlStateNormal];
    _vacationTypeContainerView.hidden = YES;
    [self updateSendRequestButtonState];
    [_backButton setImage:[UIImage imageNamed:@"wv_left_icon"] forState:UIControlStateNormal];
    [_headerTitleLabel setHidden:NO];
    hud = [[YBHud alloc] initWithHudType:DGActivityIndicatorAnimationTypeBallBeat andText:@"Cargando"];
    [hud showInView:self.view animated:YES];
    [self hideDaysDetail];
    [datesItems removeAllObjects];
    [selectItems removeAllObjects];
    [_datesTableView reloadData];
    _chatLeadingConstraint.constant = -45;
    _chatBadgeLeadingConstraint.constant = -40;
    int manager = [SimplePersistance GetUserInfo].EsGte;
    int substitute = [SimplePersistance GetUserInfo].EsSuplente;
    if ((manager != 1 && substitute !=1)) {
//        AppDelegate *appDel =(AppDelegate*) [UIApplication sharedApplication].delegate;
//        _redPointImage.hidden = appDel.icNotificacionEcuesta;
        [_pollButton setHidden:NO];
        _chatLeadingConstraint.constant = 0;
        _chatBadgeLeadingConstraint.constant = 5;
    }
    [self connected];
    NSString *idUser = [NSString stringWithFormat:@"%d", [SimplePersistance GetUserInfo].cliente];
    [self holidayBonus:idUser option:@"1" selectedDate:nil];
}

-(void)viewDidLayoutSubviews {
   // _headerView.layer.shadowColor = [UIColor colorWithRed:0.0f / 255.0f green:32.0f / 255.0f blue:56.0f / 255.0f alpha:0.60f].CGColor;
    _headerView.layer.shadowOffset = CGSizeMake(1, 2);
    _headerView.layer.shadowOpacity = 0.5;
    _headerView.layer.shadowRadius = 5;
    

    
    _scheduleHolidaysButton.layer.cornerRadius = _scheduleHolidaysButton.frame.size.height / 2.0;
    _scheduleHolidaysButton.clipsToBounds = YES;
    _scheduleMoreHolidaysButton.layer.cornerRadius = _scheduleMoreHolidaysButton.frame.size.height / 2.0;
    _scheduleMoreHolidaysButton.clipsToBounds = YES;
    _requestAllButton.layer.cornerRadius = _requestAllButton.frame.size.height / 2.0;
    _requestAllButton.clipsToBounds = YES;
    _scheduleMoreHolidaysButton.titleLabel.textColor = [UIColor colorNamed:@"Text_blanco_Inverted"];
}

#pragma mark - IBAction

//ACCIONES DE BOTONES pendiente
- (IBAction)backAction:(id)sender {
    if([[ReachabilityManager sharedInstance] isReachable] && ![SimplePersistance GetUserInfo].beneficiosDesdeMenu && (_fromManagerOptions != YES)) {
        NSNumber *timeNumber = [NSNumber numberWithInteger:[[NSUserDefaults standardUserDefaults] integerForKey:@"time"]];
        GeneralTimer *timer = [[GeneralTimer alloc] init];
        
        [timer sendMetrics:seccion seconds:[NSString stringWithFormat:@"%@", timeNumber] access:accessWorker];
    }
    
   // if (_fromPush != YES) {
   //     [self.navigationController popViewControllerAnimated:YES];
   // } else{
        DashboardHolidayModuleViewController *solicitud = [[DashboardHolidayModuleViewController alloc]initWithNibName:@"DashboardHolidayModuleViewController" bundle:[NSBundle mainBundle]];
        [self.navigationController.view.layer addAnimation:[Animations CATransitionMoveIn] forKey:nil];
        [self.navigationController pushViewController:solicitud animated:YES];
    //}
}

- (IBAction)daysDisplayAction:(id)sender {
    if (_displayOn != YES) {
        [_daysButton setImage:[UIImage imageNamed:@"icnArrowUp"] forState:UIControlStateNormal];
        [self showDaysDetail];
        _displayOn = YES;
    } else {
        [_daysButton setImage:[UIImage imageNamed:@"icnArrowDown"] forState:UIControlStateNormal];
        _displayOn = NO;
        [self hideDaysDetail];
    }
}

- (IBAction)scheduleHolidayAction:(id)sender {
    // Agendar es una solicitud nueva: descartar cualquier edición que no se haya enviado.
    [self clearEditingState];
    [selectItems removeAllObjects];
    [_datesTableView reloadData];
    [_cancelButton setHidden:YES];
    [_backButton setImage:[UIImage imageNamed:@"wv_left_icon"] forState:UIControlStateNormal];
    [_headerTitleLabel setHidden:NO];
    if ([_clvMessage isEqualToString:@"1"]) {
        [self presentViewController:[Alerts showNewAlertWithTitle:@"Alerta" andMessage:[Utils messageOrDefault:_messageService fallback:@"No es posible agendar vacaciones en este momento, intente más tarde"] titleButton:@"Aceptar" setAcceptBlock:nil btnCancel:NO andSetCancel:nil errorCode:nil whitFontSize:0] animated:YES completion:nil];
    } else {
        WorkerCalendarViewController *calendarNavigation = [[WorkerCalendarViewController alloc]initWithNibName:@"WorkerCalendarViewController" bundle:[NSBundle mainBundle]];
        calendarNavigation.instructionMessage = _instructionsMessage;
        calendarNavigation.numberOfDays = _daysButton.titleLabel.text;
        calendarNavigation.messageSend = _messageService;
        calendarNavigation.buttonName = _desConfig;
        calendarNavigation.checkHalfDayUser = _clvHalfDay;
        calendarNavigation.messagekHalfDay = _messageHalfDays;
        calendarNavigation.mainNumberOfDays = _daysButton.titleLabel.text;
        calendarNavigation.availableDaysLimit = _currentHolidayVO.num_totalvacaciones - _currentHolidayVO.num_diasagendados;
        if (![self applyVacationLimitToCalendar:calendarNavigation]) return;
        calendarNavigation.modalPresentationStyle = UIModalPresentationFullScreen;
        calendarNavigation.modalPresentationStyle = UIModalPresentationCustom;
        calendarNavigation.delegate = self;
        if (daysCompleteFromCalendar.count > 0) {
            calendarNavigation.completeArray = daysCompleteFromCalendar;
        }

        if (halfDaysFromCalendar.count > 0) {
            calendarNavigation.halfArray = halfDaysFromCalendar;
        }

        [self presentViewController:calendarNavigation animated:YES completion:nil];
    }
}

- (IBAction)pollAction:(id)sender {
    if (![getStuff checkSectionValidation:@"Encuestas"]) {
        NSString *checkModule = [NSString stringWithFormat:@"%@", [[NSUserDefaults standardUserDefaults] stringForKey:@"BLOCK_ENCUESTAS"]];
        if ([checkModule containsString:@"YES"]) {
          [self presentViewController:[Alerts alertForInactiveModule:9] animated:YES completion:nil];
        } else {
            if ([pollCheck checkPolls]) {
                UIStoryboard *main = [UIStoryboard storyboardWithName:@"Main" bundle:nil];
                PollsViewController *vc = (PollsViewController *)[main instantiateViewControllerWithIdentifier:@"pollTypeOneController"];
                vc.modalPresentationStyle = UIModalPresentationFullScreen;
                vc.modalPresentationStyle = UIModalPresentationCustom;
                vc.delegate = self;
                [self presentViewController:vc animated:YES completion:nil];
            } else {
                [self presentViewController:[Alerts showNewAlertWithTitle:@"Alerta" andMessage:@"No hay encuestas nuevas" titleButton:@"Aceptar" setAcceptBlock:nil btnCancel:NO andSetCancel:nil errorCode:nil whitFontSize:0] animated:YES completion:nil];
            };
        }
    } else {
    }
}

- (IBAction)scheduleMoreHolidaysAction:(id)sender {
    // Agendar es una solicitud nueva: descartar cualquier edición que no se haya enviado.
    [self clearEditingState];
    if (selectItems.count == 0) {
        [_cancelButton setHidden:YES];
        [_backButton setImage:[UIImage imageNamed:@"wv_left_icon"] forState:UIControlStateNormal];
        [_headerTitleLabel setHidden:NO];
    }
    if ([_clvMessage isEqualToString:@"1"]) {
        [self presentViewController:[Alerts showNewAlertWithTitle:@"Alerta" andMessage:[Utils messageOrDefault:_messageService fallback:@"No es posible agendar vacaciones en este momento, intente más tarde"] titleButton:@"Aceptar" setAcceptBlock:nil btnCancel:NO andSetCancel:nil errorCode:nil whitFontSize:0] animated:YES completion:nil];
    } else {
        WorkerCalendarViewController *calendarNavigation = [[WorkerCalendarViewController alloc]initWithNibName:@"WorkerCalendarViewController" bundle:[NSBundle mainBundle]];
        calendarNavigation.instructionMessage = _instructionsMessage;
        calendarNavigation.messageSend = _messageService;
        calendarNavigation.buttonName = _desConfig;
        calendarNavigation.checkHalfDayUser = _clvHalfDay;
        calendarNavigation.messagekHalfDay = _messageHalfDays;
        calendarNavigation.numberOfDays = _daysButton.titleLabel.text;
        calendarNavigation.mainNumberOfDays = _daysButton.titleLabel.text;
        calendarNavigation.availableDaysLimit = _currentHolidayVO.num_totalvacaciones - _currentHolidayVO.num_diasagendados;
        if (![self applyVacationLimitToCalendar:calendarNavigation]) return;
        calendarNavigation.modalPresentationStyle = UIModalPresentationFullScreen;
        calendarNavigation.modalPresentationStyle = UIModalPresentationCustom;
        calendarNavigation.delegate = self;
        if (daysCompleteFromCalendar.count > 0) {
            calendarNavigation.completeArray = daysCompleteFromCalendar;
        }
        
        if (halfDaysFromCalendar.count > 0) {
            calendarNavigation.halfArray = halfDaysFromCalendar;
        }
        
        [self presentViewController:calendarNavigation animated:YES completion:nil];
    }
}

- (IBAction)requestAllAction:(id)sender {
    if (!_selectedAbsenceTypeId || _selectedAbsenceTypeId.length == 0) {
        if (_vacationTypes.count > 0) {
            [self showVacationTypePicker];
        } else {
            [self presentViewController:[Alerts showNewAlertWithTitle:@"Atención" andMessage:@"Selecciona el tipo de vacaciones antes de solicitar" titleButton:@"Aceptar" setAcceptBlock:nil btnCancel:NO andSetCancel:nil errorCode:nil whitFontSize:0] animated:YES completion:nil];
        }
        return;
    }

    // Validación: ninguna fecha puede pasar de la fecha límite del tipo elegido.
    if (![self validateSelectedDatesAgainstTypeLimitShowingAlert:YES]) return;

    // Validación: días solicitados no pueden exceder los disponibles (num_totalvacaciones - num_diasagendados)
    float availableDays = _currentHolidayVO.num_totalvacaciones - _currentHolidayVO.num_diasagendados;
    float requestedDays = daysCompleteFromCalendar.count + (halfDaysFromCalendar.count * 0.5);
    if (requestedDays > availableDays) {
        NSString *availStr = [[NSString stringWithFormat:@"%.1f", availableDays] hasSuffix:@".5"]
            ? [NSString stringWithFormat:@"%.1f", availableDays]
            : [NSString stringWithFormat:@"%.0f", availableDays];
        NSString *msg = [NSString stringWithFormat:@"Solo cuentas con %@ días disponibles. No puedes solicitar más.", availStr];
        [self presentViewController:[Alerts showNewAlertWithTitle:@"Atención" andMessage:msg titleButton:@"Aceptar" setAcceptBlock:nil btnCancel:NO andSetCancel:nil errorCode:nil whitFontSize:0] animated:YES completion:nil];
        return;
    }

    hud = [[YBHud alloc] initWithHudType:DGActivityIndicatorAnimationTypeBallBeat andText:@"Cargando"];
    [hud showInView:self.view animated:YES];
    [_requestAllButton setUserInteractionEnabled:NO];
    [_scheduleMoreHolidaysButton setUserInteractionEnabled:NO];
    _sendHolidaysOn = YES;

    NSDateFormatter *formatter = [[NSDateFormatter alloc] init];
    [formatter setDateFormat:@"yyyy-MM-dd"];
    [formatter setLocale:[NSLocale localeWithLocaleIdentifier:@"en_US_POSIX"]];

    // Build combined sorted list (mirrors Android's ordered list before grouping)
    NSMutableArray *combined = [NSMutableArray array];
    for (NSDate *date in daysCompleteFromCalendar) {
        [combined addObject:@{@"nsdate": date, @"date": [formatter stringFromDate:date],
                              @"duration": @(1.0), @"tipo": @"c", @"turno": @"Completo"}];
    }
    for (NSDate *date in halfDaysFromCalendar) {
        [combined addObject:@{@"nsdate": date, @"date": [formatter stringFromDate:date],
                              @"duration": @(0.5), @"tipo": @"v", @"turno": @"Vespertino"}];
    }
    [combined sortUsingComparator:^NSComparisonResult(NSDictionary *a, NSDictionary *b) {
        return [a[@"date"] compare:b[@"date"]];
    }];

    // Group by consecutive days (same logic as Android splitVacationDatesByConsecutiveDays)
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
        groups = [NSMutableArray arrayWithObject:[NSMutableArray array]];
    }

    [self sendVacationGroupsAtIndex:0 fromGroups:groups];
}

// Sends each consecutive-day group sequentially, matching Android's sendHolidayPeriodsGroupedRequest.
-(void)sendVacationGroupsAtIndex:(NSUInteger)index fromGroups:(NSArray<NSArray*>*)groups {
    [WorkerHolidayWS createVacationWithDates:groups[index] absenceTypeId:_selectedAbsenceTypeId successBlock:^(id data) {
        dispatch_async(dispatch_get_main_queue(), ^{
            @try {
                // Parse response: try nested format first (Android: data.response[0]),
                // fall back to flat (data directly) for API variations.
                id responseItem = nil;
                id inner = [data objectForKey:@"data"];
                id responseArray = [inner objectForKey:@"response"];
                if ([responseArray isKindOfClass:[NSArray class]] && [(NSArray*)responseArray count] > 0) {
                    responseItem = ((NSArray*)responseArray)[0];
                } else if ([inner isKindOfClass:[NSDictionary class]]) {
                    responseItem = inner;
                }

                NSString *clvRaw = responseItem ? [NSString stringWithFormat:@"%@", [responseItem valueForKey:@"clv_estado"]] : nil;
                // Android fallback: HTTP 200 but unparseable → treat as success
                BOOL isSuccess = (!clvRaw || [clvRaw isEqualToString:@"(null)"])
                                 ? YES
                                 : [clvRaw isEqualToString:@"1"];

                NSString *message = nil;
                if (responseItem) {
                    id m = [responseItem valueForKey:@"des_mensaje"];
                    if (m && m != [NSNull null]) message = [NSString stringWithFormat:@"%@", m];
                }
                if (!message || message.length == 0 || [message isEqualToString:@"(null)"]) {
                    message = @"Solicitud enviada correctamente";
                }
                // Ignoramos des_otromensaje ("Próximamente te llegará una notificación...") por petición del producto.
                NSString *subMessage = @"";

                if (isSuccess) {
                    if (index < groups.count - 1) {
                        // Send next consecutive group (same as Android chaining next request)
                        [self sendVacationGroupsAtIndex:index + 1 fromGroups:groups];
                    } else {
                        // Last group done — show success
                        [self->hud dismiss];
                        [self updateSendRequestButtonState];
                        [self->_scheduleMoreHolidaysButton setUserInteractionEnabled:YES];
                        self->_sendHolidaysOn = NO;
                        [self messageSucces:message subMessage:subMessage option:@"3"];
                    }
                } else {
                    [self->hud dismiss];
                    [self updateSendRequestButtonState];
                    [self->_scheduleMoreHolidaysButton setUserInteractionEnabled:YES];
                    self->_sendHolidaysOn = NO;
                    NSString *apiMsg = [Utils extractVacationsErrorMessage:data];
                    NSString *finalMsg = (apiMsg.length > 0) ? apiMsg : message;
                    [self presentViewController:[Alerts showNewAlertWithTitle:@"Atención" andMessage:finalMsg titleButton:@"Aceptar" setAcceptBlock:nil btnCancel:NO andSetCancel:nil errorCode:nil whitFontSize:0] animated:YES completion:nil];
                }
            } @catch (NSException *e) {
                NSLog(@"[CreateVacation] Exception: %@", e);
                [self->hud dismiss];
                [self updateSendRequestButtonState];
                [self->_scheduleMoreHolidaysButton setUserInteractionEnabled:YES];
                self->_sendHolidaysOn = NO;
                [self presentViewController:[Alerts showNewAlertWithTitle:@"Alerta" andMessage:@"Servicio no disponible en este momento, intente más tarde" titleButton:@"Aceptar" setAcceptBlock:nil btnCancel:NO andSetCancel:nil errorCode:nil whitFontSize:0] animated:YES completion:nil];
            }
        });
    } errorBlock:^(id error) {
        dispatch_async(dispatch_get_main_queue(), ^{
            [self->hud dismiss];
            [self updateSendRequestButtonState];
            [self->_scheduleMoreHolidaysButton setUserInteractionEnabled:YES];
            self->_sendHolidaysOn = NO;
            NSString *apiMsg = [Utils extractVacationsErrorMessage:error];
            NSString *finalMsg = (apiMsg.length > 0) ? apiMsg : @"Servicio no disponible en este momento, intente más tarde";
            // Igual que Android (showWarningDialog): solo se cierra la alerta y el colaborador sigue en la pantalla
            // con sus fechas para corregirlas. Antes hacía pop y lo sacaba del módulo hasta el menú principal.
            [self presentViewController:[Alerts showNewAlertWithTitle:@"Atención" andMessage:finalMsg titleButton:@"Aceptar" setAcceptBlock:nil btnCancel:NO andSetCancel:nil errorCode:nil whitFontSize:0] animated:YES completion:nil];
        });
    }];
}

- (IBAction)leftNavButtonAction:(id)sender {
    if (_cancelOn != YES) {
        if (calendarDays.count > 0) {
            [calendarDays removeAllObjects];
            [self loadStatusScreen];
        } else {
            if ([_daysSelectedLabel.text isEqualToString:@"Fechas seleccionadas"]) {
                [self loadStatusScreen];
            } else {
                UserVO *user = [SimplePersistance GetUserInfo];
                if([[ReachabilityManager sharedInstance] isReachable] && !user.beneficiosDesdeMenu && (_fromManagerOptions != YES)) {
                    NSNumber *timeNumber = [NSNumber numberWithInteger:[[NSUserDefaults standardUserDefaults] integerForKey:@"time"]];
                    GeneralTimer *timer = [[GeneralTimer alloc] init];
                    [timer sendMetrics:seccion seconds:[NSString stringWithFormat:@"%@", timeNumber] access:nil];
                }
                [self.navigationController popViewControllerAnimated:YES];
            }
        }
    } else {
        [_cancelButton setHidden:YES];
        _cancelOn = NO;
        [selectItems removeAllObjects];
        [_headerTitleLabel setHidden:NO];
        [_backButton setImage:[UIImage imageNamed:@"wv_left_icon"] forState:UIControlStateNormal];
        [_datesTableView reloadData];
        int manager = [SimplePersistance GetUserInfo].EsGte;
        int substitute = [SimplePersistance GetUserInfo].EsSuplente;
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
        if ((manager != 1 && substitute !=1)) {
            [_pollButton setHidden:NO];
            if ([pollCheck checkPolls]) {
                [_redPointImage setHidden:NO];
            }
        }
    }
    
}
- (IBAction)cancelAction:(id)sender {
    if (_calendarDaysOn == YES) {
        [self presentViewController:[Alerts alertToCloseSessionOrCancelHolidays:@"Atención" andMessage:@"¿Quieres eliminar estas fechas?" setAcceptBlock:^{
            [self deleteCalendarDates];
        } andSetCancel:^{
            [self dismissViewControllerAnimated:YES completion:nil];
        } itsCancelAction:YES] animated:YES completion:nil];
        
    [_headerTitleLabel setHidden:NO];
    } else {
        [self presentViewController:[Alerts alertToCloseSessionOrCancelHolidays:@"Atención" andMessage:@"¿Quieres cancelar las vacaciones?" setAcceptBlock:^{
            [self cancelHolidays];
        } andSetCancel:^{
            [self dismissViewControllerAnimated:YES completion:nil];
        } itsCancelAction:YES] animated:YES completion:nil];
    }
}

- (IBAction)chatButtonAction:(id)sender {
    action.delegate = self;
    int manager = [SimplePersistance GetUserInfo].EsGte;
    int substitute = [SimplePersistance GetUserInfo].EsSuplente;
    if ((manager != 1 && substitute !=1)) {
        [action startZendeskChat:self department:@"Vacaciones gerente"];
    } else {
        [action startZendeskChat:self department:@"Vacaciones colaborador"];
    }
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

//BORRADO DE FECHAS EN LISTADO
-(void)deleteCalendarDates {
    float value = 0;
    NSArray *datesCopy = [daysCompleteFromCalendar copy];
    NSDateFormatter *dateFormatter = [[NSDateFormatter alloc] init];
    [dateFormatter setDateFormat:@"yyyy-MM-dd"];
    for(int i=0;i<selectItems.count;i++) {
        WorkerHolidayDatesVO *datesVO = selectItems[i];
        if ([calendarDays containsObject:datesVO]) {
            value = value - [datesVO.num_dias floatValue];
            int dateIniValue = [self dateStringToYYYYMMDD:datesVO.fec_ini];
            int dateFinValue = [self dateStringToYYYYMMDD:datesVO.fec_fin];

            if (dateIniValue == dateFinValue) {
                // Período de un solo día
                NSString *isoIni = [self isoStringFromYYYYMMDD:dateIniValue];
                NSDate *date = [dateFormatter dateFromString:isoIni];
                if ([daysCompleteFromCalendar containsObject:date]) {
                    [daysCompleteFromCalendar removeObject:date];
                } else if ([halfDaysFromCalendar containsObject:date]) {
                    [halfDaysFromCalendar removeObject:date];
                }
            } else {
                for(int j=0;j<datesCopy.count;j++) {
                    NSString *dateString = [NSString stringWithFormat:@"%@", datesCopy[j]];
                    if (dateString.length < 10) continue;
                    NSString *checkDate = [dateString substringToIndex:10];
                    NSString *year  = [checkDate substringToIndex:4];
                    NSString *month = [NSString stringWithFormat:@"%c%c", [checkDate characterAtIndex:5], [checkDate characterAtIndex:6]];
                    NSString *day   = [NSString stringWithFormat:@"%c%c", [checkDate characterAtIndex:8], [checkDate characterAtIndex:9]];
                    int completeValue = [[NSString stringWithFormat:@"%@%@%@", year, month, day] intValue];
                    if ((completeValue >= dateIniValue) && (completeValue <= dateFinValue)) {
                        NSString *text = [NSString stringWithFormat:@"%@-%@-%@", year, month, day];
                        NSDate *date = [dateFormatter dateFromString:text];
                        [daysCompleteFromCalendar removeObject:date];
                    }
                }
            }
            [_backButton setImage:[UIImage imageNamed:@"wv_left_icon"] forState:UIControlStateNormal];
            [calendarDays removeObject:datesVO];
        }
        if (calendarDays.count == 0) {
            _vacationTypeContainerView.hidden = YES;
            [self updateSendRequestButtonState];
        }
    }
    [selectItems removeAllObjects];
    [_datesTableView reloadData];
    float pendingDaysNumber = [_pendingDaysDayLabel.text floatValue];
    NSString *pending = [NSString stringWithFormat:@"%f", (pendingDaysNumber - value)];
    if ([pending containsString:@".5"]) {
        _pendingDaysDayLabel.text = [NSString stringWithFormat:@"%.1f días", (pendingDaysNumber - value)];
    } else {
        _pendingDaysDayLabel.text = [NSString stringWithFormat:@"%.f días", (pendingDaysNumber - value)];
    }

    NSString *total = [NSString stringWithFormat:@"%.1f días",value];
    if ([total containsString:@".5"] || [_totalDaysRequestLabel.text containsString:@".5"]) {
        _totalDaysRequestLabel.text = [NSString stringWithFormat:@"%.1f días", ([_totalDaysRequestLabel.text floatValue] + value)];
    } else {
        _totalDaysRequestLabel.text = [NSString stringWithFormat:@"%.f días",([_totalDaysRequestLabel.text floatValue] + value)];
    }
    if (selectItems.count == 0) {
        [_cancelButton setHidden:YES];
        _cancelOn = NO;
    }
    int manager = [SimplePersistance GetUserInfo].EsGte;
    int substitute = [SimplePersistance GetUserInfo].EsSuplente;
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
    if ((manager != 1 && substitute !=1)) {
        [_pollButton setHidden:NO];
        if ([pollCheck checkPolls]) {
            [_redPointImage setHidden:NO];
        }
    }
    [self messageSucces:@"Solicitud eliminada correctamente" subMessage:nil option:@"0"];
}

//CANCELADO DE FECHAS
-(void)cancelHolidays{
    _sendHolidaysOn = YES;
    hud = [[YBHud alloc] initWithHudType:DGActivityIndicatorAnimationTypeBallBeat andText:@"Cargando"];
    [hud showInView:self.view animated:YES];
    NSString *personId = [[NSUserDefaults standardUserDefaults] stringForKey:@"HOLIDAYS_PERSON_ID"] ?: @"";
    NSMutableArray<NSNumber *> *absenceIds = [[NSMutableArray alloc] init];
    for (WorkerHolidayDatesVO *datesVO in selectItems) {
        [absenceIds addObject:@(datesVO.idu_folio)];
    }
    [WorkerHolidayWS cancelVacationsWithAbsenceIds:absenceIds personId:personId successBlock:^(id data) {
        dispatch_async(dispatch_get_main_queue(), ^{
            BaseWSResponseVO *meta = [Parser tryParseData:[data objectForKey:@"meta"] toObjectOfClass:[BaseWSResponseVO class]];
            if ([meta.status isEqualToString:@"ERROR"]) {
                NSString *errorCode = [NSString stringWithFormat:@"%@", [[[data objectForKey:@"data"] objectForKey:@"response"] valueForKey:@"errorCode"]];
                [self->hud dismiss];
                NSString *apiMsg = [Utils extractVacationsErrorMessage:data];
                NSString *finalMsg = (apiMsg.length > 0) ? apiMsg : @"Servicio no disponible en este momento, intente más tarde";
                [self presentViewController:[Alerts showNewAlertWithTitle:@"Alerta" andMessage:finalMsg titleButton:@"Aceptar" setAcceptBlock:nil btnCancel:NO andSetCancel:nil errorCode:errorCode whitFontSize:0] animated:YES completion:nil];
            } else {
                [self->hud dismiss];
                // Mensaje fijo, ignoramos lo que regrese la API (que a veces menciona HCM o leyendas de notificación).
                [self messageSucces:@"Cancelación realizada correctamente" subMessage:@"" option:@"5"];
            }
        });
    } errorBlock:^(id error) {
        dispatch_async(dispatch_get_main_queue(), ^{
            [self->hud dismiss];
            NSString *apiMsg = [Utils extractVacationsErrorMessage:error];
            NSString *finalMsg = (apiMsg.length > 0) ? apiMsg : @"Servicio no disponible en este momento, intente más tarde";
            [self presentViewController:[Alerts showNewAlertWithTitle:@"Alerta" andMessage:finalMsg titleButton:@"Aceptar" setAcceptBlock:nil btnCancel:NO andSetCancel:nil errorCode:nil whitFontSize:0] animated:YES completion:nil];
        });
    }];
}

-(void)hideDaysDetail {
    _dasyViewHeight.constant = 0;
    [_daysView setHidden:YES];
}

-(void)showDaysDetail {
    [_daysView setHidden:NO];
    // La fila "Días adicionales por nómina directivo" solo existe para directivos (employeeCategory).
    _dasyViewHeight.constant = (_directivoDaysValueLabel && !_directivoDaysValueLabel.hidden) ? 143 : 115;
}

- (void)connected {
    Reachability *reach = [Reachability reachabilityForInternetConnection];
    
    if ([reach currentReachabilityStatus]) {
        [self startService];
    } else {
        [self presentViewController:[Alerts showNewAlertWithTitle:@"Alerta" andMessage:@"Error, por favor verifica tu conexión a internet" titleButton:@"Aceptar" setAcceptBlock:^{
            [self.navigationController popViewControllerAnimated:YES];
        } btnCancel:NO andSetCancel:nil errorCode:nil whitFontSize:0] animated:YES completion:nil];
    }
}

#pragma mark - WS

//LLAMADO A SERVICIO
-(void)startService {
    [WorkerHolidayWS getHolidaysSummaryWithSuccessBlock:^(id data) {
        dispatch_async(dispatch_get_main_queue(), ^{
            [self handleSummaryData:data];
        });
    } errorBlock:^(id error) {
        dispatch_async(dispatch_get_main_queue(), ^{
            NSLog(@"[HolidaySummary] Error de red: %@", error);
            [self->hud dismiss];
            [self presentViewController:[Alerts showNewAlertWithTitle:@"Alerta" andMessage:@"Servicio no disponible en este momento, intente más tarde" titleButton:@"Aceptar" setAcceptBlock:^{
                [self backNavigation];
            } btnCancel:NO andSetCancel:nil errorCode:nil whitFontSize:0] animated:YES completion:nil];
        });
    }];
    [self loadVacationTypes];
}

-(void)loadVacationTypes {
    _isLoadingVacationTypes = YES;
    [WorkerHolidayWS getVacationTypesWithSuccessBlock:^(id data) {
        dispatch_async(dispatch_get_main_queue(), ^{
            [self handleVacationTypesResponse:data];
        });
    } errorBlock:^(id error) {
        dispatch_async(dispatch_get_main_queue(), ^{
            self->_isLoadingVacationTypes = NO;
            NSLog(@"[VacationTypes] Error cargando tipos: %@", error);
        });
    }];
}

-(void)handleVacationTypesResponse:(id)data {
    _isLoadingVacationTypes = NO;
    @try {
        id responseRaw = [data objectForKey:@"data"];
        if (!responseRaw || responseRaw == [NSNull null]) responseRaw = data;
        id typesList = nil;
        if ([responseRaw isKindOfClass:[NSDictionary class]]) {
            typesList = [(NSDictionary *)responseRaw objectForKey:@"response"];
        }
        if (![typesList isKindOfClass:[NSArray class]]) return;
        [_vacationTypes removeAllObjects];
        [_vacationTypes addObjectsFromArray:[WorkerHolidayWS vacationTypesFromResponse:data]];
    } @catch (NSException *e) {
        NSLog(@"[VacationTypes] Excepcion: %@", e);
    }
    [self updateSendRequestButtonState];
}

-(void)updateSendRequestButtonState {
    BOOL hasType  = _selectedAbsenceTypeId && _selectedAbsenceTypeId.length > 0;
    BOOL hasDates = calendarDays.count > 0 || daysCompleteFromCalendar.count > 0 || halfDaysFromCalendar.count > 0;
    BOOL enable = hasType && hasDates && !_isLoadingVacationTypes;
    [_requestAllButton setUserInteractionEnabled:enable];
    UIColor *enabledColor  = [UIColor colorWithRed:(109/255.f) green:(195/255.f) blue:(16/255.f) alpha:1];
    UIColor *disabledColor = [UIColor colorWithRed:(155/255.f) green:(155/255.f) blue:(155/255.f) alpha:1];
    [_requestAllButton setBackgroundColor:enable ? enabledColor : disabledColor];
}

-(void)showVacationTypePicker {
    if (_vacationTypes.count == 0) return;
    UIAlertController *sheet = [UIAlertController alertControllerWithTitle:@"Tipo de vacaciones"
                                                                   message:nil
                                                            preferredStyle:UIAlertControllerStyleActionSheet];
    for (NSDictionary *type in _vacationTypes) {
        NSString *typeId   = type[@"id"];
        NSString *name     = type[@"name"];
        NSString *diasStr  = [WorkerHolidayWS vacationTypeDaysText:type];
        UIAlertAction *action = [UIAlertAction actionWithTitle:[NSString stringWithFormat:@"%@ (%@)", name, diasStr]
                                                         style:UIAlertActionStyleDefault
                                                       handler:^(UIAlertAction *a) {
            self->_selectedAbsenceTypeId = typeId;
            [self->_vacationTypeButton setTitle:name forState:UIControlStateNormal];
            [self->_vacationTypeButton setTitleColor:[UIColor colorNamed:@"Labels"] forState:UIControlStateNormal];
            [self updateSendRequestButtonState];
            [self validateSelectedDatesAgainstTypeLimitShowingAlert:YES];
        }];
        [sheet addAction:action];
    }
    [sheet addAction:[UIAlertAction actionWithTitle:@"Cancelar" style:UIAlertActionStyleCancel handler:nil]];
    if (sheet.popoverPresentationController) {
        sheet.popoverPresentationController.sourceView = _vacationTypeButton;
        sheet.popoverPresentationController.sourceRect = _vacationTypeButton.bounds;
    }
    [self presentViewController:sheet animated:YES completion:nil];
}

-(void)handleSummaryData:(id)data {
    @try {
        BaseWSResponseVO *meta = [Parser tryParseData:[data objectForKey:@"meta"] toObjectOfClass:[BaseWSResponseVO class]];
        if (meta == nil || meta.status == nil || [meta.status isEqualToString:@"ERROR"]) {
            id resultRaw = [[data objectForKey:@"data"] objectForKey:@"response"];
            NSString *errorCode = @"";
            NSString *errorMsg = @"Servicio no disponible en este momento, intente más tarde";
            if (resultRaw && resultRaw != [NSNull null] && [resultRaw isKindOfClass:[NSDictionary class]]) {
                id ec = [(NSDictionary *)resultRaw valueForKey:@"errorCode"];
                if (ec && ec != [NSNull null]) errorCode = [NSString stringWithFormat:@"%@", ec];
                id msg = [(NSDictionary *)resultRaw valueForKey:@"des_mensaje"];
                if (msg && msg != [NSNull null]) errorMsg = [NSString stringWithFormat:@"%@", msg];
            }
            [self->hud dismiss];
            [self presentViewController:[Alerts showNewAlertWithTitle:@"Alerta" andMessage:errorMsg titleButton:@"Aceptar" setAcceptBlock:^{
                if ([errorCode isEqualToString:@"-6"]) {
                    LogOutHelper *navigation = [[LogOutHelper alloc] init];
                    [navigation logOutNavigation:self.navigationController];
                }
            } btnCancel:NO andSetCancel:nil errorCode:errorCode whitFontSize:0] animated:YES completion:nil];
        } else {
            [self handleHolidaySummaryResponse:data];
        }
    } @catch (NSException *e) {
        NSLog(@"[HolidaySummary] Excepcion parseando respuesta: %@", e);
        [self->hud dismiss];
        [self presentViewController:[Alerts showNewAlertWithTitle:@"Alerta" andMessage:@"Servicio no disponible en este momento, intente más tarde" titleButton:@"Aceptar" setAcceptBlock:nil btnCancel:NO andSetCancel:nil errorCode:nil whitFontSize:0] animated:YES completion:nil];
    }
}

// Extrae un string seguro de un valor JSON que puede ser NSNull, NSString o NSNumber
- (NSString *)safeString:(id)value {
    if (!value || value == [NSNull null]) return @"";
    return [NSString stringWithFormat:@"%@", value];
}

-(void)handleHolidaySummaryResponse:(id)data {
    [self updateSendRequestButtonState];
    [_scheduleMoreHolidaysButton setUserInteractionEnabled:YES];

    id responseObj = [[data objectForKey:@"data"] objectForKey:@"response"];
    if (!responseObj || responseObj == [NSNull null]) {
        responseObj = [data objectForKey:@"response"];
    }
    NSDictionary *responseDict = ([responseObj isKindOfClass:[NSDictionary class]]) ? responseObj : nil;

    WorkerHolidayVO *holidayVO = [[WorkerHolidayVO alloc] init];
    holidayVO = [Parser tryParseData:responseDict toObjectOfClass:[WorkerHolidayVO class]];
    _currentHolidayVO = holidayVO;

    float decisionDays = holidayVO.num_decision;
    if ([[NSString stringWithFormat:@"%.1f días", decisionDays] containsString:@".5"]) {
        _decisionDaysLabel.text = [NSString stringWithFormat:@"%.1f días", decisionDays];
    } else {
        _decisionDaysLabel.text = [NSString stringWithFormat:@"%.f días", decisionDays];
    }

    float numberOfDays = holidayVO.num_decision + holidayVO.num_decisionanterior + holidayVO.num_adicionales + holidayVO.num_diasdirectivos;
    if ([[NSString stringWithFormat:@"%.1f días", numberOfDays] containsString:@".5"]) {
        [_daysButton setTitle:[NSString stringWithFormat:@"%.1f días", numberOfDays] forState:UIControlStateNormal];
    } else {
        [_daysButton setTitle:[NSString stringWithFormat:@"%.f días", numberOfDays] forState:UIControlStateNormal];
    }

    // La leyenda "Días pendientes año anterior" se muestra SIEMPRE (aunque sea 0), para que
    // el colaborador vea el rubro dentro del listado de vacaciones.
    [_pendingDayslabel setHidden:NO];
    [_daysPendingTextLabel setHidden:NO];
    [_pendingDaysLine setHidden:NO];
    float pendingDays = holidayVO.num_decisionanterior;
    if ([[NSString stringWithFormat:@"%.1f días", pendingDays] containsString:@".5"]) {
        _pendingDayslabel.text = [NSString stringWithFormat:@"%.1f días", pendingDays];
    } else {
        _pendingDayslabel.text = [NSString stringWithFormat:@"%.f días", pendingDays];
    }

    _instructionsMessage = [self safeString:holidayVO.des_marca];

    float additionalDays = holidayVO.num_adicionales;
    if ([[NSString stringWithFormat:@"%.1f días", additionalDays] containsString:@".5"]) {
        _addtiionalPendingDaysLabel.text = [NSString stringWithFormat:@"%.1f días", additionalDays];
    } else {
        _addtiionalPendingDaysLabel.text = [NSString stringWithFormat:@"%.f días", additionalDays];
    }

    float totalDays = holidayVO.num_adicionalesagregadas;
    if ([[NSString stringWithFormat:@"%.1f días", totalDays] containsString:@".5"]) {
        _totalRegisterDaysLabel.text = [NSString stringWithFormat:@"%.1f días", totalDays];
    } else {
        _totalRegisterDaysLabel.text = [NSString stringWithFormat:@"%.f días", totalDays];
    }

    if (holidayVO.num_diasautorizados > 0) {
        [_scheduleHolidaysLabel setHidden:NO];
        [_scheduleHolidaysDaysLabel setHidden:NO];
        float scheduleDays = holidayVO.num_diasautorizados;
        if ([[NSString stringWithFormat:@"%.1f días", scheduleDays] containsString:@".5"]) {
            _scheduleHolidaysDaysLabel.text = [NSString stringWithFormat:@"%.1f días", scheduleDays];
        } else {
            _scheduleHolidaysDaysLabel.text = [NSString stringWithFormat:@"%.f días", scheduleDays];
        }
    }

    // Por autorizar = días pendientes de aprobación (igual que Android num_diasporautorizar).
    _pendingAuthDays = holidayVO.num_diasporautorizar;
    [self refreshPendingAuthRowForceHidden:NO];

    // clv_mensaje puede llegar como int o string según el endpoint
    id clvMensajeRaw = [responseDict objectForKey:@"clv_mensaje"];
    _clvMessage = (clvMensajeRaw && clvMensajeRaw != [NSNull null])
        ? [NSString stringWithFormat:@"%@", clvMensajeRaw] : @"0";
    _messageService  = [self safeString:holidayVO.des_mensaje];
    _desConfig       = [self safeString:holidayVO.des_config];
    _clvHalfDay      = [NSString stringWithFormat:@"%d", holidayVO.clv_mediodia];
    _messageHalfDays = [self safeString:holidayVO.des_mensaje];
    [_holidaysLabelTitle setHidden:NO];
    [_daysButton setHidden:NO];

    // Días adicionales por nómina directivo: solo para colaboradores directivos (employeeCategory, igual que Android).
    float directivoDays = holidayVO.num_diasdirectivos;
    NSString *preDirectivo = [NSString stringWithFormat:@"%.1f días", directivoDays];
    if ([preDirectivo containsString:@".5"]) {
        _directivoDaysValueLabel.text = [NSString stringWithFormat:@"%.1f días", directivoDays];
    } else {
        _directivoDaysValueLabel.text = [NSString stringWithFormat:@"%.f días", directivoDays];
    }
    _directivoDaysTextLabel.hidden = !holidayVO.employeeCategory;
    _directivoDaysValueLabel.hidden = !holidayVO.employeeCategory;
    if (!_daysView.hidden) {
        [self showDaysDetail];
    }

    // Prima vacacional desde el summary endpoint (igual que Android: response.getFec_primavacacional())
    NSString *bonusDate = [self safeString:holidayVO.fec_primavacacional];
    if (bonusDate.length > 0) {
        _holidayBonusLabel.text = bonusDate;
        [_holidayBonusLabel setHidden:NO];
    }

    id periodsRaw = [responseDict objectForKey:@"periodos"];
    NSArray *ops = nil;
    if (periodsRaw && periodsRaw != [NSNull null] && [periodsRaw isKindOfClass:[NSArray class]]) {
        ops = (NSArray *)periodsRaw;
    }
    // Limpieza defensiva para evitar duplicar periodos si el summary se llama varias veces.
    [datesItems removeAllObjects];
    NSLog(@"[HolidayDashboard] periodos.count=%lu (%@)", (unsigned long)ops.count,
          periodsRaw ? NSStringFromClass([periodsRaw class]) : @"nil");

    if (ops.count > 0) {
        for (int i = 0; i < (int)ops.count; i++) {
            NSDictionary *item = ops[i];
            if (!item || item == (id)[NSNull null] || ![item isKindOfClass:[NSDictionary class]]) continue;
            WorkerHolidayDatesVO *datesVO = [[WorkerHolidayDatesVO alloc] init];
            datesVO.fec_ini     = [self safeString:[item valueForKey:@"fec_ini"]];
            datesVO.fec_fin     = [self safeString:[item valueForKey:@"fec_fin"]];
            datesVO.color       = [self safeString:[item valueForKey:@"color"]];
            datesVO.colorletra  = [self safeString:[item valueForKey:@"colorletra"]];
            datesVO.num_dias    = [self safeString:[item valueForKey:@"num_dias"]];
            datesVO.nom_estatus = [self safeString:[item valueForKey:@"nom_estatus"]];
            id iduStatus = [item valueForKey:@"idu_estatus"];
            datesVO.idu_estatus = (iduStatus && iduStatus != [NSNull null]) ? [iduStatus intValue] : 0;
            id iduFolioRaw = [item valueForKey:@"idu_folio"];
            if (!iduFolioRaw || iduFolioRaw == [NSNull null] || [iduFolioRaw longLongValue] == 0) {
                id absenceIdRaw = [item valueForKey:@"absenceId"];
                if (absenceIdRaw && absenceIdRaw != [NSNull null]) {
                    iduFolioRaw = absenceIdRaw;
                }
            }
            datesVO.idu_folio = (iduFolioRaw && iduFolioRaw != [NSNull null]) ? [iduFolioRaw longLongValue] : 0;
            // Fechas reales y medios días del periodo (absenceDates / halfDayDates del resumen).
            [WorkerHolidayWS applyRealDatesFromPeriod:item toDatesVO:datesVO];
            [datesItems addObject:datesVO];
        }
        [_datesTableView reloadData];
        [_datesTableView setHidden:NO];
        // "Períodos de vacaciones" en azul (#1C42E8), igual que Android tituloSolicitudes
        _daysSelectedLabel.text = @"Períodos de vacaciones";
        _daysSelectedLabel.textColor = [UIColor colorNamed:@"Labels_primary_blue_white"];
        [_daysSelectedLabel setHidden:NO];
    }

    dispatch_after(dispatch_time(DISPATCH_TIME_NOW, (int64_t)(0.5 * NSEC_PER_SEC)), dispatch_get_main_queue(), ^{
        [self->hud dismiss];
    });
}

-(void)workerHoliday:(NSString *)employeNumber option:(NSString *)optionNumber folio:(NSString *)folioID managerNumber:(NSString *)managerNumber substituteNumber:(NSString *)substituteNumber replacementNumber:(NSString *)replacementNumber dates:(NSMutableArray*)dates {
    [WorkerHolidayWS workerHoliday:employeNumber option:optionNumber folio:folioID managerNumber:managerNumber substituteNumber:substituteNumber replacementNumber:replacementNumber dates:dates successBlock:^(id data) {
        BaseWSResponseVO *responseData = [Parser tryParseData:[data objectForKey:@"meta"] toObjectOfClass:[BaseWSResponseVO class]];
        if([responseData.status isEqualToString:@"ERROR"]){
            // ERROR
            GeneralTimer *timer = [[GeneralTimer alloc] init];
            [timer stopTimer];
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
            if ([optionNumber isEqualToString:@"5"]) {
                // Cancel: Android checks meta.status == "SUCCESS" (already verified above),
                // then shows des_mensaje from data.response[0].
                id resp0 = [[data objectForKey:@"data"] objectForKey:@"response"];
                if ([resp0 isKindOfClass:[NSArray class]] && [(NSArray*)resp0 count] > 0) {
                    resp0 = ((NSArray*)resp0)[0];
                }
                NSString *message = [NSString stringWithFormat:@"%@", [resp0 valueForKey:@"des_mensaje"] ?: @"Vacaciones canceladas correctamente"];
                if (!message || [message isEqualToString:@"(null)"] || message.length == 0) {
                    message = @"Vacaciones canceladas correctamente";
                }
                NSString *subMessage = [NSString stringWithFormat:@"%@", [resp0 valueForKey:@"des_otromensaje"] ?: @""];
                if ([subMessage isEqualToString:@"(null)"]) subMessage = @"";
                [hud dismiss];
                [self messageSucces:message subMessage:subMessage option:@"5"];
            } else {
                [self updateSendRequestButtonState];
                [_scheduleMoreHolidaysButton setUserInteractionEnabled:YES];
                if (_sendHolidaysOn == YES) {

                    _sendHolidaysOn = NO;
                    NSString *title = [NSString stringWithFormat:@"%@",  [[[data objectForKey:@"data"] objectForKey:@"response"] objectForKey:@"des_mensaje"]];
                    NSString *message = [NSString stringWithFormat:@"%@",  [[[data objectForKey:@"data"] objectForKey:@"response"] objectForKey:@"des_otromensaje"]];
                    [self presentViewController:[Alerts showNewAlertWithTitle:title andMessage:message titleButton:@"Aceptar" setAcceptBlock:nil btnCancel:NO andSetCancel:nil errorCode:nil whitFontSize:0] animated:YES completion:nil];
                } else {
                    WorkerHolidayVO *holidayVO = [[WorkerHolidayVO alloc] init];
                    holidayVO = [Parser tryParseData:result toObjectOfClass:[WorkerHolidayVO class]];
                    
                    float decisionDays =  holidayVO.num_decision;
                    NSString *preDecisionDays = [NSString stringWithFormat:@"%.1f días", decisionDays];
                    if ([preDecisionDays containsString:@".5"]) {
                        _decisionDaysLabel.text = [NSString stringWithFormat:@"%.1f días", decisionDays];
                    } else {
                        _decisionDaysLabel.text = [NSString stringWithFormat:@"%.f días", decisionDays];
                    }
                    
                    float numberOfDays =  holidayVO.num_decision + holidayVO.num_decisionanterior +  holidayVO.num_adicionales + holidayVO.num_diasdirectivos;
                    NSString *preNumberOfDays = [NSString stringWithFormat:@"%.1f días", numberOfDays];
                    if ([preNumberOfDays containsString:@".5"]) {
                        [_daysButton setTitle:[NSString stringWithFormat:@"%.1f días", numberOfDays] forState:UIControlStateNormal];
                    } else {
                        [_daysButton setTitle:[NSString stringWithFormat:@"%.f días", numberOfDays] forState:UIControlStateNormal];
                    }
                    
                    if (holidayVO.num_decisionanterior == 0) {
                        [_pendingDayslabel setHidden:YES];
                        _daysPendingHeight.constant = 0;
                        _daysPendingTextHeight.constant = 0;
                        _pendingDaysTopConstraint.constant = -6;
                        _pendingAmmountDaysTopConstraint.constant = - 6;
                        [_pendingDaysLine setHidden:YES];
                    } else {
                        float pendingDays =  holidayVO.num_decisionanterior;
                        NSString *prependingDays = [NSString stringWithFormat:@"%.1f días", pendingDays];
                        if ([prependingDays containsString:@".5"]) {
                            _pendingDayslabel.text = [NSString stringWithFormat:@"%.1f días", pendingDays];
                        } else {
                            _pendingDayslabel.text = [NSString stringWithFormat:@"%.f días", pendingDays];
                        }
                    }
                    
                    _instructionsMessage = [NSString stringWithFormat:@"%@", holidayVO.des_marca];
                    
                    float additionalDays =  holidayVO.num_adicionales;
                    NSString *preAdditionalDays = [NSString stringWithFormat:@"%.1f días", additionalDays];
                    if ([preAdditionalDays containsString:@".5"]) {
                        _addtiionalPendingDaysLabel.text = [NSString stringWithFormat:@"%.1f días", additionalDays];
                    } else {
                        _addtiionalPendingDaysLabel.text = [NSString stringWithFormat:@"%.f días", additionalDays];
                    }
                    
                    float totalDays =  holidayVO.num_adicionalesagregadas;
                    NSString *preTotalDays = [NSString stringWithFormat:@"%.1f días", totalDays];
                    if ([preTotalDays containsString:@".5"]) {
                        _totalRegisterDaysLabel.text = [NSString stringWithFormat:@"%.1f días", totalDays];
                    } else {
                        _totalRegisterDaysLabel.text = [NSString stringWithFormat:@"%.f días", totalDays];
                    }
                    
//                    _holidayBonusLabel.text = [NSString stringWithFormat:@"%@", holidayVO.fec_primavacacional];
                    
                    if (holidayVO.num_diasautorizados > 0) {
                        [_scheduleHolidaysLabel setHidden:NO];
                        [_scheduleHolidaysDaysLabel setHidden:NO];
                        float scheduleDays =  holidayVO.num_diasautorizados;
                        NSString *prescheduleDays = [NSString stringWithFormat:@"%.1f días", scheduleDays];
                        if ([prescheduleDays containsString:@".5"]) {
                            _scheduleHolidaysDaysLabel.text = [NSString stringWithFormat:@"%.1f días", scheduleDays];
                        } else {
                            _scheduleHolidaysDaysLabel.text = [NSString stringWithFormat:@"%.f días", scheduleDays];
                        }
                    }
                    
                    
                    self->_clvMessage = [NSString stringWithFormat:@"%@", holidayVO.clv_mensaje];
                    self->_messageService = [NSString stringWithFormat:@"%@", holidayVO.des_mensaje];
                    self->_desConfig = [NSString stringWithFormat:@"%@", holidayVO.des_config];
                    self->_clvHalfDay = [NSString stringWithFormat:@"%d", holidayVO.clv_mediodia];
                    self->_messageHalfDays = [NSString stringWithFormat:@"%@", holidayVO.des_mensaje];
                    [self->_holidaysLabelTitle setHidden:NO];
                    [self->_daysButton setHidden:NO];
                    id opsRaw = [[[data objectForKey:@"data"] objectForKey:@"response"] objectForKey:@"periodos"];
                    NSArray *ops = (opsRaw && opsRaw != [NSNull null] && [opsRaw isKindOfClass:[NSArray class]]) ? opsRaw : nil;
                    if (ops.count > 0) {
                        float daysValue = 0;
                        [holidayVO.periodos removeAllObjects];
                        for(int i=0;i<(int)ops.count;i++) {
                            id item = ops[i];
                            if (!item || item == [NSNull null] || ![item isKindOfClass:[NSDictionary class]]) continue;
                            NSDictionary *opDict = (NSDictionary *)item;
                            WorkerHolidayDatesVO *datesVO = [[WorkerHolidayDatesVO alloc] init];
                            datesVO.fec_ini = [self safeString:[opDict valueForKey:@"fec_ini"]];
                            datesVO.fec_fin = [self safeString:[opDict valueForKey:@"fec_fin"]];
                            datesVO.color = [self safeString:[opDict valueForKey:@"color"]];
                            datesVO.colorletra = [self safeString:[opDict valueForKey:@"colorletra"]];
                            datesVO.num_dias = [self safeString:[opDict valueForKey:@"num_dias"]];
                            id iduStatusRaw = [opDict valueForKey:@"idu_estatus"];
                            datesVO.idu_estatus = (iduStatusRaw && iduStatusRaw != [NSNull null]) ? [iduStatusRaw intValue] : 0;
                            id iduFolioRaw = [opDict valueForKey:@"idu_folio"];
                            datesVO.idu_folio = (iduFolioRaw && iduFolioRaw != [NSNull null]) ? [iduFolioRaw longLongValue] : 0;
                            datesVO.nom_estatus = [self safeString:[opDict valueForKey:@"nom_estatus"]];
                            [WorkerHolidayWS applyRealDatesFromPeriod:opDict toDatesVO:datesVO];
                            daysValue = daysValue + [datesVO.num_dias floatValue];
                            [datesItems addObject: datesVO];
                        }
                        [_datesTableView reloadData];
                        [_datesTableView setHidden:NO];
                    }
                }
            }
 
           
            dispatch_after(dispatch_time(DISPATCH_TIME_NOW, (int64_t)(0.5 * NSEC_PER_SEC)), dispatch_get_main_queue(), ^{
                [hud dismiss];
            });
        }
    } errorBlock:^(id error) {
        [hud dismiss];
        GeneralTimer *timer = [[GeneralTimer alloc] init];
        [timer stopTimer];
        [self presentViewController:[Alerts showNewAlertWithTitle:@"Alerta" andMessage:@"Servicio no disponible en este momento, intente más tarde" titleButton:@"Aceptar" setAcceptBlock:^{
            [self backNavigation];
        } btnCancel:NO andSetCancel:nil errorCode:nil whitFontSize:0] animated:YES completion:nil];
    }];
}

- (NSString *)formatHolidayDateWithDay:(NSString *)dateString {
    if (!dateString || dateString.length < 10) return dateString;
    NSString *clean = [dateString length] > 10 ? [dateString substringToIndex:10] : dateString;
    NSArray *parts = [clean componentsSeparatedByString:@"-"];
    if (parts.count < 3) return dateString;
    NSString *formatted = [NSString stringWithFormat:@"%@-%@-%@", parts[2], parts[1], parts[0]];
    NSDateFormatter *inputFormatter = [[NSDateFormatter alloc] init];
    [inputFormatter setDateFormat:@"dd-MM-yyyy"];
    [inputFormatter setLocale:[[NSLocale alloc] initWithLocaleIdentifier:@"es_MX"]];
    NSDate *date = [inputFormatter dateFromString:formatted];
    if (!date) return formatted;
    NSDateFormatter *dayFormatter = [[NSDateFormatter alloc] init];
    [dayFormatter setDateFormat:@"EEEE"];
    [dayFormatter setLocale:[[NSLocale alloc] initWithLocaleIdentifier:@"es_MX"]];
    NSString *dayName = [dayFormatter stringFromDate:date];
    NSString *capitalizedDay = [dayName stringByReplacingCharactersInRange:NSMakeRange(0,1)
                                                                withString:[[dayName substringToIndex:1] uppercaseString]];
    return [NSString stringWithFormat:@"%@, %@", capitalizedDay, formatted];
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
//DELEGADOS DE TABLEVIEW

- (NSInteger)tableView:(nonnull UITableView *)tableView numberOfRowsInSection:(NSInteger)section {
    return 1;
}

-(NSInteger)numberOfSectionsInTableView:(UITableView *)tableView {
    if (_calendarDaysOn != YES) {
        return datesItems.count;
    } else {
        return calendarDays.count;
    }
}

-(CGFloat)tableView:(UITableView *)tableView heightForRowAtIndexPath:(NSIndexPath *)indexPath {
    if (_calendarDaysOn == YES) {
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
    WorkerHolidayDatesVO *datesdetailVO;
    if (_calendarDaysOn != YES) {
        datesdetailVO = datesItems[position];
    } else {
       datesdetailVO = calendarDays[position];
    }
    
    NSString *startDate = [self formatHolidayDateWithDay:[NSString stringWithFormat:@"%@", datesdetailVO.fec_ini]];
    listCell.startDateLabel.text = startDate;
    NSString *endDate = [self formatHolidayDateWithDay:[NSString stringWithFormat:@"%@", datesdetailVO.fec_fin]];
    listCell.endDateLabel.text = endDate;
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
    
    // Limpiar botón "editar periodo" agregado previamente en el reuso.
    for (UIView *v in [listCell.contentView.subviews copy]) {
        if ([v.accessibilityIdentifier isEqualToString:@"editPeriodBtn"]) [v removeFromSuperview];
    }
    // Solo periodos PENDIENTES muestran el ícono de editar (reagendar).
    NSString *statusLower = [datesdetailVO.nom_estatus lowercaseString] ?: @"";
    // Oracle no permite reagendar periodos que ya empezaron: solo pendientes con inicio posterior a hoy.
    if ([statusLower containsString:@"pendiente"] && [self checkDate:datesdetailVO] && _calendarDaysOn != YES) {
        UIButton *editBtn = [UIButton buttonWithType:UIButtonTypeCustom];
        editBtn.accessibilityIdentifier = @"editPeriodBtn";
        editBtn.tag = position;
        editBtn.translatesAutoresizingMaskIntoConstraints = NO;
        // Fondo circular azul + lápiz blanco (icnEditBlanco ya es blanco puro con transparencia).
        editBtn.backgroundColor = [Utils colorWithHexString:@"#004695"];
        editBtn.layer.cornerRadius = 11.5;
        editBtn.layer.masksToBounds = YES;
        UIImage *editImg = [[UIImage imageNamed:@"icnEditBlanco"] imageWithRenderingMode:UIImageRenderingModeAlwaysTemplate];
        [editBtn setImage:editImg forState:UIControlStateNormal];
        editBtn.tintColor = [UIColor whiteColor];
        editBtn.imageView.contentMode = UIViewContentModeScaleAspectFit;
        editBtn.contentEdgeInsets = UIEdgeInsetsMake(5, 5, 5, 5);
        [editBtn addTarget:self action:@selector(editPeriodButtonTapped:) forControlEvents:UIControlEventTouchUpInside];
        [listCell.contentView addSubview:editBtn];
        [NSLayoutConstraint activateConstraints:@[
            [editBtn.widthAnchor    constraintEqualToConstant:23],
            [editBtn.heightAnchor   constraintEqualToConstant:23],
            [editBtn.trailingAnchor constraintEqualToAnchor:listCell.infoButton.leadingAnchor constant:-6],
            [editBtn.centerYAnchor  constraintEqualToAnchor:listCell.infoButton.centerYAnchor],
        ]];
    }

    if ([datesdetailVO.color isEqualToString:@""] || datesdetailVO.color == nil) {
        [_daysSelectedLabel setHidden:NO];
        _daysSelectedLabel.text = @"Fechas seleccionadas";
        [listCell.selectImage setHidden:NO];
        BOOL isTheObjectThere = [selectItems containsObject:calendarDays[position]];
        if (isTheObjectThere != YES) {
            listCell.selectImage.image = [UIImage imageNamed:@"icnNoSeleccionado"];
        } else {
            listCell.selectImage.image = [UIImage imageNamed:@"inpt_check_selected"];
        }
        
    } else {
        [_daysSelectedLabel setHidden:NO];
        listCell.statusLabel.text = datesdetailVO.nom_estatus;
        [listCell.statusLabel setHidden:NO];
        listCell.statusLabel.backgroundColor = [Utils colorWithHexString:datesdetailVO.color];
        listCell.statusLabel.textColor = [Utils colorWithHexString:datesdetailVO.colorletra];
        listCell.statusLabel.clipsToBounds = YES;
        listCell.statusLabel.layer.cornerRadius = listCell.statusLabel.bounds.size.height / 2;
        [listCell.infoButton setHidden:NO];
        listCell.infoButton.tag = position;
        listCell.delegate = self;
        if (datesdetailVO.idu_estatus == 1 || datesdetailVO.idu_estatus == 6 || datesdetailVO.idu_estatus == 0 || datesdetailVO.idu_estatus == 5) {
            [listCell.infoButton setImage:[UIImage imageNamed:@"icn_calendar"] forState:UIControlStateNormal];
            [listCell.selectImage setHidden:NO];
            BOOL isTheObjectThere = [selectItems containsObject:datesItems[position]];
            if (isTheObjectThere != YES) {
                listCell.selectImage.image = [UIImage imageNamed:@"icnNoSeleccionado"];
                if (![self isPendingPeriod:datesdetailVO] || ![self checkDate:datesdetailVO]) {
                    [listCell.selectImage setHidden:YES];
                }
            } else {
                listCell.selectImage.image = [UIImage imageNamed:@"inpt_check_selected"];
            }
        } else {
            [listCell.infoButton setImage:[UIImage imageNamed:@"icn_masInfo"] forState:UIControlStateNormal];
            [listCell.selectImage setHidden:YES];
        }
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

- (void)tableView:(UITableView *)tableView didSelectRowAtIndexPath:(NSIndexPath *)indexPath {
    if (_calendarDaysOn != YES) {
        WorkerHolidayDatesVO *datesdetailVO = datesdetailVO = datesItems[indexPath.section];
        if ([self isPendingPeriod:datesdetailVO] && [self checkDate:datesdetailVO]) {
            HolidayDatesTableViewCell *cell;
            [_headerTitleLabel setHidden:YES];
            BOOL isTheObjectThere = [selectItems containsObject:datesItems[indexPath.section]];
            if (isTheObjectThere != YES) {
                [_pollButton setHidden:YES];
                [_chatButton setHidden:YES];
                [_notificationBadgeZendesk setHidden:YES];
                [_redPointImage setHidden:YES];
                cell = (HolidayDatesTableViewCell *)[_datesTableView cellForRowAtIndexPath: indexPath];
                cell.selectImage.image = [UIImage imageNamed:@"inpt_check_selected"];
                [_backButton setImage:[UIImage imageNamed:@"iconEliminar"] forState:UIControlStateNormal];
                [_cancelButton setHidden:NO];
                [_cancelButton setTitle:@"Cancelar vacaciones" forState:UIControlStateNormal];
                if (IS_IPHONE_5) {
                    [_headerTitleLabel setHidden:YES];
                }
                _sendHolidaysOn = YES;
                _cancelOn = YES;
                [_backButton setImage:[UIImage imageNamed:@"iconEliminar"] forState:UIControlStateNormal];
                [selectItems addObject:datesItems[indexPath.section]];
            } else {
//                [_cancelButton setHidden:YES];
                cell = (HolidayDatesTableViewCell *)[_datesTableView cellForRowAtIndexPath: indexPath];
                cell.selectImage.image = [UIImage imageNamed:@"icnNoSeleccionado"];
                [_backButton setImage:[UIImage imageNamed:@"wv_left_icon"] forState:UIControlStateNormal];
                _sendHolidaysOn = NO;
                [selectItems removeObject:datesItems[indexPath.section]];
                int manager = [SimplePersistance GetUserInfo].EsGte;
                int substitute = [SimplePersistance GetUserInfo].EsSuplente;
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
                if ((manager != 1 && substitute !=1)) {
                    [_pollButton setHidden:NO];
                    if ([pollCheck checkPolls]) {
                        [_redPointImage setHidden:NO];
                    }
                }
                if (selectItems.count == 0) {
                    if (IS_IPHONE_5) {
                        [_headerTitleLabel setHidden:NO];
                    }
                    [_cancelButton setHidden:YES];
                    _cancelOn = NO;
                    [_headerTitleLabel setHidden:NO];
                }
            }
        }
    } else {
        HolidayDatesTableViewCell *cell;
        [_headerTitleLabel setHidden:YES];
        BOOL isTheObjectThere = [selectItems containsObject:calendarDays[indexPath.section]];
        if (isTheObjectThere != YES) {
            [_pollButton setHidden:YES];
            [_redPointImage setHidden:YES];
            [_chatButton setHidden:YES];
            [_notificationBadgeZendesk setHidden:YES];
            cell = (HolidayDatesTableViewCell *)[_datesTableView cellForRowAtIndexPath: indexPath];
            cell.selectImage.image = [UIImage imageNamed:@"inpt_check_selected"];
            [_backButton setImage:[UIImage imageNamed:@"iconEliminar"] forState:UIControlStateNormal];
            [_cancelButton setHidden:NO];
            _sendHolidaysOn = YES;
            _cancelOn = YES;
            if (IS_IPHONE_5) {
                [_headerTitleLabel setHidden:YES];
            }
            [_backButton setImage:[UIImage imageNamed:@"iconEliminar"] forState:UIControlStateNormal];
            [selectItems addObject:calendarDays[indexPath.section]];
            [_cancelButton setTitle:@"Eliminar" forState:UIControlStateNormal];
        } else {
            cell = (HolidayDatesTableViewCell *)[_datesTableView cellForRowAtIndexPath: indexPath];
            cell.selectImage.image = [UIImage imageNamed:@"icnNoSeleccionado"];
            [_backButton setImage:[UIImage imageNamed:@"wv_left_icon"] forState:UIControlStateNormal];
            _sendHolidaysOn = NO;
            [selectItems removeObject:calendarDays[indexPath.section]];
            if (selectItems.count == 0) {
                if (IS_IPHONE_5) {
                    [_headerTitleLabel setHidden:NO];
                }
                [_cancelButton setHidden:YES];
                _cancelOn = NO;
                int manager = [SimplePersistance GetUserInfo].EsGte;
                int substitute = [SimplePersistance GetUserInfo].EsSuplente;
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
                if ((manager != 1 && substitute !=1)) {
                    [_pollButton setHidden:NO];
                    if ([pollCheck checkPolls]) {
                        [_redPointImage setHidden:NO];
                    }
                }
            }
        }
    }
}

//SELECCIÓN DE FECHAS A ENVIAR A SERVICIO

- (void)selectedDates:(NSMutableDictionary *)dates {
    // Si estamos en modo edición de un periodo pendiente, ir por la rama de PATCH /vacations.
    if (_editingPeriodVO != nil) {
        [self handleEditedDatesFromSelector:dates];
        return;
    }
    [_scheduleHolidaysLabel setHidden:YES];
    [_scheduleHolidaysDaysLabel setHidden:YES];
    [self refreshPendingAuthRowForceHidden:YES];
    NSMutableArray *ops = [dates objectForKey:@"periodos"];
    float daysValue = 0;
    [calendarDays removeAllObjects];
    [_datesTableView reloadData];
    _calendarDaysOn = YES;
    _vacationTypeContainerView.hidden = NO;
    [self updateSendRequestButtonState];
    dispatch_async(dispatch_get_main_queue(), ^{
        [self validateSelectedDatesAgainstTypeLimitShowingAlert:YES];
    });
    for(int i=0;i<ops.count;i++) {
        WorkerHolidayDatesVO *datesVO = [[WorkerHolidayDatesVO alloc] init];
        
        NSString *preDateIni = [NSString stringWithFormat:@"%@", [ops[i] valueForKey:@"fec_ini"]];
        NSArray *predateIniArray = [preDateIni componentsSeparatedByString:@","];
        NSString *datesIni = [NSString stringWithFormat:@"%@", predateIniArray[1]];
        
        NSString *year = [datesIni substringToIndex:4];
        datesIni = [datesIni stringByReplacingOccurrencesOfString:year withString:@""];
        NSString *month = [NSString stringWithFormat:@"%c%c", [datesIni characterAtIndex:0], [datesIni characterAtIndex:1]];
        NSString *day = [NSString stringWithFormat:@"%c%c", [datesIni characterAtIndex:2], [datesIni characterAtIndex:3]];
        NSString *totalDate = [NSString stringWithFormat:@"%@, %@-%@-%@", [predateIniArray[0] capitalizedString], day, month, year];
        datesVO.fec_ini = totalDate;
        
        NSString *preDateFin = [NSString stringWithFormat:@"%@", [ops[i] valueForKey:@"fec_fin"]];
        NSArray *predateFinArray = [preDateFin componentsSeparatedByString:@","];
        NSString *datesFin = [NSString stringWithFormat:@"%@", predateFinArray[1]];
        
        NSString *yearFin = [datesFin substringToIndex:4];
        datesFin = [datesFin stringByReplacingOccurrencesOfString:yearFin withString:@""];
        NSString *monthFin = [NSString stringWithFormat:@"%c%c", [datesFin characterAtIndex:0], [datesFin characterAtIndex:1]];
        NSString *dayFin = [NSString stringWithFormat:@"%c%c", [datesFin characterAtIndex:2], [datesFin characterAtIndex:3]];
        NSString *totalDateFin = [NSString stringWithFormat:@"%@, %@-%@-%@", [predateFinArray[0] capitalizedString], dayFin, monthFin, yearFin];
        datesVO.fec_fin = totalDateFin;
        
        datesVO.num_dias = [NSString stringWithFormat:@"%@", [ops[i] valueForKey:@"num_dias"]];
        daysValue = daysValue + [datesVO.num_dias floatValue];
        [calendarDays addObject: datesVO];
    }
    [_datesTableView reloadData];
    [_datesTableView setHidden:NO];
    [_scheduleHolidaysButton setHidden:YES];
    _scheduleButtonToTableConstraint.constant = 60;
    _daysSelectedLabel.text = @"Fechas seleccionadas";
    NSString *pendingDaysValue = _daysButton.titleLabel.text;
    pendingDaysValue = [pendingDaysValue stringByReplacingOccurrencesOfString:@" " withString:@""];
    pendingDaysValue = [pendingDaysValue stringByReplacingOccurrencesOfString:@"días" withString:@""];
    float pendingDaysFloat = 0;
    pendingDaysFloat = [pendingDaysValue floatValue];
    
    NSString *pending = [NSString stringWithFormat:@"%f", (pendingDaysFloat - daysValue)];
    if ([pending containsString:@".5"]) {
        _pendingDaysDayLabel.text = [NSString stringWithFormat:@"%.1f días", (pendingDaysFloat - daysValue)];
    } else {
        _pendingDaysDayLabel.text = [NSString stringWithFormat:@"%.f días", (pendingDaysFloat - daysValue)];
    }
    
    NSString *total = [NSString stringWithFormat:@"%.1f días",daysValue];
    if ([total containsString:@".5"]) {
        _totalDaysRequestLabel.text = [NSString stringWithFormat:@"%.1f días",daysValue];
    } else {
        _totalDaysRequestLabel.text = [NSString stringWithFormat:@"%.f días",daysValue];
    }
    
    
    [_daysSelectedLabel setHidden:NO];
    [_scheduleView setHidden:NO];
    [_cancelButton setHidden:YES];
    [_backButton setImage:[UIImage imageNamed:@"wv_left_icon"] forState:UIControlStateNormal];
    [_headerTitleLabel setHidden:NO];
    [selectItems removeAllObjects];
    int manager = [SimplePersistance GetUserInfo].EsGte;
    int substitute = [SimplePersistance GetUserInfo].EsSuplente;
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
    if ((manager != 1 && substitute !=1)) {
        [_pollButton setHidden:NO];
        if ([pollCheck checkPolls]) {
            [_redPointImage setHidden:NO];
        }
    }
}

#pragma mark - Fecha límite por tipo de vacaciones (igual que Android)

-(NSDictionary *)selectedVacationType {
    for (NSDictionary *type in _vacationTypes) {
        if ([type[@"id"] isEqualToString:_selectedAbsenceTypeId ?: @""]) return type;
    }
    return nil;
}

// Calendario: máximo = menor entre (mañana + 18 meses) y la fecha límite del tipo elegido o, si aún no elige,
// la más lejana de los tipos con días. Si ese límite es anterior a mañana no se abre el calendario.
-(BOOL)applyVacationLimitToCalendar:(WorkerCalendarViewController *)calendar {
    NSString *limit = [WorkerHolidayWS vacationLimitForTypeId:_selectedAbsenceTypeId inTypes:_vacationTypes];
    NSDate *limitDate = [WorkerHolidayWS dateFromIsoDay:limit];
    if (!limitDate) return YES;
    NSDate *tomorrow = [[NSCalendar currentCalendar] dateByAddingUnit:NSCalendarUnitDay value:1 toDate:[[NSCalendar currentCalendar] startOfDayForDate:[NSDate date]] options:0];
    if ([limitDate compare:tomorrow] == NSOrderedAscending) {
        [self presentViewController:[Alerts showNewAlertWithTitle:@"Atención" andMessage:@"Por ahora no tienes días de vacaciones que puedas agendar a partir de mañana." titleButton:@"Aceptar" setAcceptBlock:nil btnCancel:NO andSetCancel:nil errorCode:nil whitFontSize:0] animated:YES completion:nil];
        return NO;
    }
    calendar.maxLimitDate = limitDate;
    return YES;
}

// Si alguna fecha elegida pasa de la fecha límite del tipo elegido se marca el tipo con error y no se deja enviar.
-(BOOL)validateSelectedDatesAgainstTypeLimitShowingAlert:(BOOL)showAlert {
    NSDictionary *type = [self selectedVacationType];
    NSString *limit = type[@"fechaLimite"];
    BOOL exceeds = NO;
    if (limit) {
        NSMutableArray *dates = [NSMutableArray arrayWithArray:daysCompleteFromCalendar ?: @[]];
        [dates addObjectsFromArray:halfDaysFromCalendar ?: @[]];
        for (id date in dates) {
            if ([date isKindOfClass:[NSDate class]] && [[WorkerHolidayWS isoDayFromDate:date] compare:limit] == NSOrderedDescending) {
                exceeds = YES;
                break;
            }
        }
    }
    _vacationTypeButton.layer.borderColor = exceeds ? [UIColor redColor].CGColor
                                                    : [UIColor colorWithRed:0.75 green:0.75 blue:0.75 alpha:1].CGColor;
    if (exceeds && showAlert) {
        [self presentViewController:[Alerts showNewAlertWithTitle:@"Atención" andMessage:[WorkerHolidayWS vacationLimitMessageForType:type] titleButton:@"Aceptar" setAcceptBlock:nil btnCancel:NO andSetCancel:nil errorCode:nil whitFontSize:0] animated:YES completion:nil];
    }
    return !exceeds;
}

-(void)completeDays:(NSMutableArray *)days {
    daysCompleteFromCalendar = days;
}

-(void)halfDays:(NSMutableArray *)days {
    halfDaysFromCalendar = days;
}

#pragma mark - Cell Delegate

-(void)calendarNavigation:(NSString *)indexString {
    int indexNumber = [indexString intValue];
    WorkerHolidayDatesVO *datesdetailVO = datesItems[indexNumber];
    HolidayStatusViewController *navigation = [[HolidayStatusViewController alloc]initWithNibName:@"HolidayStatusViewController" bundle:[NSBundle mainBundle]];
    navigation.workerVO = datesdetailVO;
    [self.navigationController pushViewController:navigation animated:YES];
}

#pragma mark - Reagendar periodo (colaborador → PATCH /vacations)

-(void)editPeriodButtonTapped:(UIButton *)sender {
    NSInteger idx = sender.tag;
    if (idx < 0 || idx >= (NSInteger)datesItems.count) return;
    WorkerHolidayDatesVO *periodVO = datesItems[idx];
    [self openEditPeriodSelector:periodVO];
}

-(void)openEditPeriodSelector:(WorkerHolidayDatesVO *)periodVO {
    _editingPeriodVO = periodVO;

    // Construir el array de fechas del periodo actual (formato "dd-MM-yyyy" que espera el selector).
    // Solo las fechas reales del periodo (un periodo reagendado puede tener huecos, ej. 13 y 18).
    NSMutableArray *sendArray = [NSMutableArray arrayWithArray:[WorkerHolidayWS realDaysOfPeriod:periodVO format:@"dd-MM-yyyy"]];

    ManagerWorkerCalendarViewController *calendarNav = [[ManagerWorkerCalendarViewController alloc]
                                                       initWithNibName:@"ManagerWorkerCalendarViewController"
                                                                bundle:[NSBundle mainBundle]];
    calendarNav.fromEdit         = YES;
    calendarNav.datesArrayfromEdit = sendArray;
    calendarNav.delegate         = self;
    calendarNav.iduFolio         = [NSString stringWithFormat:@"%lld", periodVO.idu_folio];
    calendarNav.instructionMessage = @"";

    if ([periodVO.num_dias containsString:@".5"]) calendarNav.halfDay = YES;
    // Se precargan como medio día solo los días que el periodo trae como medio día (igual que Android).
    // Sin ese dato (periodo de varios días sin halfDayDates) el selector usa halfDay como antes.
    NSArray<NSString *> *halfDays = [WorkerHolidayWS halfDaysOfPeriod:periodVO format:@"dd-MM-yyyy"];
    if (periodVO.halfDayDates != nil || halfDays.count > 0) calendarNav.halfDayDatesFromEdit = halfDays;

    // Al reagendar el límite son los días del periodo original (reducir sí se permite), igual que Android.
    float available = [periodVO.num_dias floatValue];
    calendarNav.availableDaysLimit = available;
    calendarNav.exceedDaysMessage = @"No es posible exceder los días del periodo original. Ajusta las fechas seleccionadas para continuar.";

    NSString *availableFmt = ([[NSString stringWithFormat:@"%.1f", available] containsString:@".5"])
        ? [NSString stringWithFormat:@"%.1f días", available]
        : [NSString stringWithFormat:@"%.f días", available];
    calendarNav.numberOfDays = availableFmt;

    calendarNav.modalPresentationStyle = UIModalPresentationCustom;

    // No se sabe el tipo de la ausencia: el calendario no pasa de la fecha límite más lejana de los tipos.
    // Si la consulta falla se abre como antes y la API rechaza con 409.
    hud = [[YBHud alloc] initWithHudType:DGActivityIndicatorAnimationTypeBallBeat andText:@"Cargando"];
    [hud showInView:self.view animated:YES];
    [WorkerHolidayWS getVacationTypesWithSuccessBlock:^(id data) {
        dispatch_async(dispatch_get_main_queue(), ^{
            [self->hud dismiss];
            NSArray *types = [WorkerHolidayWS vacationTypesFromResponse:data];
            calendarNav.maxLimitDate = [WorkerHolidayWS dateFromIsoDay:[WorkerHolidayWS latestVacationLimitInTypes:types]];
            [self presentViewController:calendarNav animated:YES completion:nil];
        });
    } errorBlock:^(id error) {
        dispatch_async(dispatch_get_main_queue(), ^{
            [self->hud dismiss];
            [self presentViewController:calendarNav animated:YES completion:nil];
        });
    }];
}

#pragma mark - Callback de edición (branch del selectedDates: original)

// Limpia el periodo en edición para que selectedDates: vuelva al flujo normal de solicitud.
-(void)clearEditingState {
    _editingPeriodVO = nil;
    _editingCalendarData = nil;
}

-(void)handleEditedDatesFromSelector:(NSMutableDictionary *)dates {
    _editingCalendarData = dates;
    // El colaborador vio el selector, seleccionó nuevas fechas y confirmó. Pedimos un comentario
    // igual que el flujo del gerente y hacemos el PATCH.
    dispatch_after(dispatch_time(DISPATCH_TIME_NOW, (int64_t)(0.4 * NSEC_PER_SEC)), dispatch_get_main_queue(), ^{
        CommentModalViewController *modal = [[CommentModalViewController alloc]
                                             initWithNibName:@"CommentModalViewController"
                                                      bundle:[NSBundle mainBundle]];
        modal.modalPresentationStyle = UIModalPresentationCustom;
        modal.delegate = self;
        modal.fromEdit = YES;
        modal.type = @"1";
        [self presentViewController:modal animated:YES completion:nil];
    });
}

#pragma mark - ManagerCommentModalDelegate

-(void)calendarAutorization:(NSString *)comment {
    [self sendEditVacationWithComment:comment];
}

// Ignoramos rechazo — el colaborador no rechaza sus propias vacaciones.
-(void)rejectMessage:(NSString *)comment { /* no-op para colaborador */ }

#pragma mark - Envío del PATCH (un solo PATCH con todas las fechas)

-(void)sendEditVacationWithComment:(NSString *)comment {
    long long absenceId = _editingPeriodVO.idu_folio;
    NSString *personId  = [[NSUserDefaults standardUserDefaults] stringForKey:@"HOLIDAYS_PERSON_ID"] ?: @"";
    if (absenceId <= 0 || personId.length == 0) { [self clearEditingState]; return; }

    // Convertir el diccionario recibido (periodos con fec_ini/fec_fin) a días individuales OAS.
    NSMutableArray *combined = [NSMutableArray array];
    NSArray *ops = [_editingCalendarData objectForKey:@"periodos"];
    NSDateFormatter *f = [[NSDateFormatter alloc] init];
    f.dateFormat = @"yyyy-MM-dd";
    f.locale = [NSLocale localeWithLocaleIdentifier:@"en_US_POSIX"];
    NSCalendar *cal = [NSCalendar calendarWithIdentifier:NSCalendarIdentifierGregorian];

    for (NSDictionary *p in ops) {
        if (![p isKindOfClass:[NSDictionary class]]) continue;
        NSString *fecIni = [NSString stringWithFormat:@"%@", p[@"fec_ini"] ?: @""];
        NSString *fecFin = [NSString stringWithFormat:@"%@", p[@"fec_fin"] ?: @""];
        NSNumber *numDiasNum = p[@"num_dias"];
        double numDias = [numDiasNum isKindOfClass:[NSNumber class]] ? [numDiasNum doubleValue] : 0;
        if (fecIni.length < 8 || fecFin.length < 8) continue;
        NSString *startStr = [NSString stringWithFormat:@"%@-%@-%@", [fecIni substringWithRange:NSMakeRange(0,4)], [fecIni substringWithRange:NSMakeRange(4,2)], [fecIni substringWithRange:NSMakeRange(6,2)]];
        NSString *endStr   = [NSString stringWithFormat:@"%@-%@-%@", [fecFin substringWithRange:NSMakeRange(0,4)], [fecFin substringWithRange:NSMakeRange(4,2)], [fecFin substringWithRange:NSMakeRange(6,2)]];
        NSDate *start = [f dateFromString:startStr];
        NSDate *end   = [f dateFromString:endStr];
        if (!start || !end) continue;
        NSDate *cursor = start;
        while ([cursor compare:end] != NSOrderedDescending) {
            NSString *dateStr = [f stringFromDate:cursor];
            NSDictionary *entry = (numDias == 0.5 && [cursor isEqualToDate:start] && [start isEqualToDate:end])
                ? @{ @"date": dateStr, @"duration": @(0.5), @"tipo": @"v", @"turno": @"Vespertino", @"nsdate": cursor }
                : @{ @"date": dateStr, @"duration": @(1.0), @"tipo": @"c", @"turno": @"Completo", @"nsdate": cursor };
            [combined addObject:entry];
            cursor = [cal dateByAddingUnit:NSCalendarUnitDay value:1 toDate:cursor options:0];
        }
    }

    if (combined.count == 0) { [self clearEditingState]; return; }

    // Ordenar por fecha.
    [combined sortUsingComparator:^NSComparisonResult(NSDictionary *a, NSDictionary *b) {
        return [(NSDate *)a[@"nsdate"] compare:(NSDate *)b[@"nsdate"]];
    }];

    // Al reagendar el máximo son los días del periodo original (reducir sí se permite).
    float requestedDays = 0;
    NSMutableArray *dates = [NSMutableArray array];
    for (NSDictionary *item in combined) {
        requestedDays += [item[@"duration"] floatValue];
        [dates addObject:@{ @"date": item[@"date"], @"duration": item[@"duration"],
                            @"tipo": item[@"tipo"], @"turno": item[@"turno"] }];
    }
    if (requestedDays > [_editingPeriodVO.num_dias floatValue]) {
        [self clearEditingState];
        [self presentViewController:[Alerts showNewAlertWithTitle:@"Atención" andMessage:@"No es posible exceder los días del periodo original. Ajusta las fechas seleccionadas para continuar." titleButton:@"Aceptar" setAcceptBlock:nil btnCancel:NO andSetCancel:nil errorCode:nil whitFontSize:0] animated:YES completion:nil];
        return;
    }

    hud = [[YBHud alloc] initWithHudType:DGActivityIndicatorAnimationTypeBallBeat andText:@"Cargando"];
    [hud showInView:self.view animated:YES];

    [self sendEditWithDates:dates absenceId:absenceId personId:personId comment:comment];
}

// Un solo PATCH /vacations con TODAS las fechas (igual que Android): la API reemplaza las fechas de la ausencia
// y acepta días no consecutivos. Antes los grupos extra se mandaban como POST nuevos sin tipo.
- (void)sendEditWithDates:(NSArray *)dates absenceId:(long long)absenceId personId:(NSString *)personId comment:(NSString *)comment {
    ResponseBlock successHandler = ^(id data) {
        BaseWSResponseVO *meta = [Parser tryParseData:[data objectForKey:@"meta"] toObjectOfClass:[BaseWSResponseVO class]];
        dispatch_async(dispatch_get_main_queue(), ^{
            [hud dismiss];
            self->_editingPeriodVO = nil;
            self->_editingCalendarData = nil;
            if ([meta.status isEqualToString:@"ERROR"]) {
                NSString *apiMsg = [Utils extractVacationsErrorMessage:data];
                NSString *errMsg = (apiMsg.length > 0) ? apiMsg : @"No se pudo actualizar el periodo, intente más tarde";
                [self presentViewController:[Alerts showNewAlertWithTitle:@"Alerta" andMessage:errMsg titleButton:@"Aceptar" setAcceptBlock:nil btnCancel:NO andSetCancel:nil errorCode:nil whitFontSize:0] animated:YES completion:nil];
                return;
            }
            [self presentViewController:[Alerts showNewAlertWithTitle:@"Atención" andMessage:@"Solicitud de vacaciones actualizada correctamente" titleButton:@"Aceptar" setAcceptBlock:^{
                [self startService];
            } btnCancel:NO andSetCancel:nil errorCode:nil whitFontSize:0] animated:YES completion:nil];
        });
    };

    ResponseBlock errorHandler = ^(id error) {
        dispatch_async(dispatch_get_main_queue(), ^{
            [hud dismiss];
            self->_editingPeriodVO = nil;
            self->_editingCalendarData = nil;
            // 409: fechas después de la fecha límite del tipo; se muestra la descripción de la API.
            NSString *apiMsg = [Utils extractVacationsErrorMessage:error];
            NSString *errMsg = (apiMsg.length > 0) ? apiMsg : @"Servicio no disponible en este momento, intente más tarde";
            [self presentViewController:[Alerts showNewAlertWithTitle:@"Alerta" andMessage:errMsg titleButton:@"Aceptar" setAcceptBlock:nil btnCancel:NO andSetCancel:nil errorCode:nil whitFontSize:0] animated:YES completion:nil];
        });
    };

    [WorkerHolidayWS editVacationWithAbsenceId:absenceId personId:personId dates:dates comments:comment successBlock:successHandler errorBlock:errorHandler];
}

// Convierte cualquier formato de fecha a int YYYYMMDD para comparación.
// Soporta: "YYYY-MM-DD", "DD-MM-YYYY", "DayName DD-MM-YYYY", "DayName, DD-MM-YYYY"
- (int)dateStringToYYYYMMDD:(NSString *)dateString {
    if (!dateString || dateString.length == 0) return 0;
    // Tomar solo los primeros 10 chars útiles (puede tener "T..." o espacios extra)
    NSString *clean = dateString;
    // Quitar prefijo de nombre de día si existe (ej: "Lunes, " o "Lunes ")
    NSRange commaRange = [clean rangeOfString:@", "];
    if (commaRange.location != NSNotFound) {
        clean = [clean substringFromIndex:commaRange.location + commaRange.length];
    } else {
        NSArray *parts = [clean componentsSeparatedByString:@" "];
        if (parts.count >= 2) {
            // Detectar si [0] es nombre de día (no numérico)
            NSString *first = parts[0];
            if ([first intValue] == 0 && ![first isEqualToString:@"0"]) {
                clean = parts[1];
            }
        }
    }
    // Tomar solo 10 chars (maneja "YYYY-MM-DDTHH:mm:ss")
    if (clean.length > 10) clean = [clean substringToIndex:10];
    NSArray *parts = [clean componentsSeparatedByString:@"-"];
    if (parts.count < 3) return 0;
    NSString *p0 = [Utils cleanCharacters:parts[0]];
    NSString *p1 = [Utils cleanCharacters:parts[1]];
    NSString *p2 = [Utils cleanCharacters:parts[2]];
    // Detectar si es YYYY-MM-DD (p0 tiene 4 chars) o DD-MM-YYYY (p2 tiene 4 chars)
    if (p0.length == 4) {
        return [[NSString stringWithFormat:@"%@%@%@", p0, p1, p2] intValue]; // YYYYMMDD
    } else {
        return [[NSString stringWithFormat:@"%@%@%@", p2, p1, p0] intValue]; // YYYYMMDD desde DD-MM-YYYY
    }
}

// Convierte int YYYYMMDD a string "YYYY-MM-DD"
- (NSString *)isoStringFromYYYYMMDD:(int)yyyymmdd {
    NSString *s = [NSString stringWithFormat:@"%08d", yyyymmdd];
    return [NSString stringWithFormat:@"%@-%@-%@",
            [s substringToIndex:4],
            [s substringWithRange:NSMakeRange(4,2)],
            [s substringWithRange:NSMakeRange(6,2)]];
}

// Regla (igual que Android y la API): solo las solicitudes Pendientes (idu_estatus 1) se pueden
// seleccionar para cancelar o reagendar; las autorizadas, rechazadas o canceladas no.
-(BOOL)isPendingPeriod:(WorkerHolidayDatesVO *)period {
    if (period.idu_estatus == 1) return YES;
    return [[period.nom_estatus lowercaseString] ?: @"" containsString:@"pendiente"];
}

-(BOOL)checkDate:(WorkerHolidayDatesVO*)workerVO {
    int dateTotalIni = [self dateStringToYYYYMMDD:workerVO.fec_ini];

    NSDateFormatter *formatterCheck = [[NSDateFormatter alloc] init];
    [formatterCheck setDateFormat:@"yyyyMMdd"];
    int dateCheck = [[formatterCheck stringFromDate:[NSDate date]] intValue];

    // Mostrar cancelar solo si fec_ini es estrictamente futura (igual que Android)
    return dateCheck < dateTotalIni;
}

-(void)messageSucces:(NSString*)message subMessage:(NSString*)subMessage option:(NSString*)option{
    [selectItems removeAllObjects];
    [self updateSendRequestButtonState];
    [_scheduleMoreHolidaysButton setUserInteractionEnabled:YES];
    dispatch_async(dispatch_get_main_queue(), ^(void) {
        
        if (([option isEqualToString:@"5"] && (subMessage != nil || [subMessage isEqualToString:(@"(null)")])) || [option isEqualToString:@"0"]) {
            AlertWithdrawSavingsViewController *alertPrint = [[AlertWithdrawSavingsViewController alloc] initWithNibName:@"AlertWithdrawSavingsViewController" bundle:[NSBundle mainBundle]];
            [alertPrint restartView];
            alertPrint.modalPresentationStyle = UIModalPresentationFullScreen;
            alertPrint.modalPresentationStyle = UIModalPresentationCustom;
            [self presentViewController:alertPrint animated:YES completion:nil];
            
            //                [alertPrint.alertImage setImage:[UIImage imageNamed: @"icnEnviado"]];
            if ([option isEqualToString:@"5"]) {
                [alertPrint setAcceptBlock:^{
                    [self loadStatusScreen];
                }];
            }
            
            if ([option isEqualToString:@"3"]) {
                [alertPrint setAcceptBlock:^{
                    [self loadStatusScreen];
                }];
            }
            
            [alertPrint hideTexts];
            alertPrint.messageLabel.text = message;
            
            [alertPrint.okButton setTitle:@"Aceptar" forState:UIControlStateNormal];
            UIFont *font = alertPrint.messageLabel.font;
            if (IS_IPHONE_5) {
                alertPrint.messageLabel.font = [font fontWithSize:11];
            } else {
                alertPrint.messageLabel.font = [font fontWithSize:19];
            }
            [hud dismiss];
        } else {
            AlertViewController *alert = [[AlertViewController alloc] initWithNibName:@"AlertViewController" bundle:[NSBundle mainBundle]];
            [alert restartView];
            alert.newStyle = YES;
            [alert setAcceptBlock:^{
                [self loadStatusScreen];
            }];
            alert.modalPresentationStyle = UIModalPresentationFullScreen;
            alert.modalPresentationStyle = UIModalPresentationCustom;
            [self presentViewController:alert animated:YES completion:nil];
            [alert buttonCancelHidden];
            //        [alert letterSendDownloadImage];
            UIFont *font = alert.lblMessage.font;
            alert.lblMessageHeightCheck.constant = 51;
            if (IS_IPHONE_5) {
                alert.lblMessage.font = [font fontWithSize:11];
            } else {
                alert.lblMessage.font = [font fontWithSize:14];
            }
            
            UIFont *fontTitle = alert.lblTitle.font;
            alert.lblTitle.font = [fontTitle fontWithSize:14];
            
            //        alert.lblMessage.text = message;
            if (subMessage == nil || [subMessage isEqualToString:@""]) {
                [alert titleHidden];
                alert.lblMessage.text = message;
            } else {
                alert.lblTitle.text = message;
                alert.lblMessage.text = subMessage;
            }
            
            [alert.alertImage setImage:[UIImage imageNamed: @"icnEnviado"]];
            [alert letterSendDownloadImage];
            [hud dismiss];
        }
    });
}

//SE REGRESA A VISTA ORIGINAL

-(void)loadStatusScreen {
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
    _sendHolidaysOn = NO;
    _calendarDaysOn = NO;
    if (![_scheduleHolidaysDaysLabel.text isEqualToString:@"190.5 días"]) {
        [_scheduleHolidaysLabel setHidden:NO];
        [_scheduleHolidaysDaysLabel setHidden:NO];
    }
    [self refreshPendingAuthRowForceHidden:NO];
    int manager = [SimplePersistance GetUserInfo].EsGte;
    int substitute = [SimplePersistance GetUserInfo].EsSuplente;
    if ((manager != 1 && substitute !=1)) {
        [_pollButton setHidden:NO];
        if ([pollCheck checkPolls]) {
            [_redPointImage setHidden:NO];
        }
    }
    [calendarDays removeAllObjects];
    [daysCompleteFromCalendar removeAllObjects];
    [halfDaysFromCalendar removeAllObjects];
    [_cancelButton setHidden:YES];
    _cancelOn = NO;
    [_scheduleHolidaysButton setHidden:YES];
    _scheduleButtonToTableConstraint.constant = 19;
    _daysSelectedLabel.text = @"Períodos seleccionados";
    [_scheduleHolidaysButton setHidden:NO];
    [_daysSelectedLabel setHidden:YES];
    [_scheduleView setHidden:YES];
    _selectedAbsenceTypeId = nil;
    [_vacationTypeButton setTitle:@"Seleccionar tipo..." forState:UIControlStateNormal];
    [_vacationTypeButton setTitleColor:[UIColor colorNamed:@"Caption_Login"] forState:UIControlStateNormal];
    _vacationTypeContainerView.hidden = YES;
    [_backButton setImage:[UIImage imageNamed:@"wv_left_icon"] forState:UIControlStateNormal];
    [_headerTitleLabel setHidden:NO];
    hud = [[YBHud alloc] initWithHudType:DGActivityIndicatorAnimationTypeBallBeat andText:@"Cargando"];
    [hud showInView:self.view animated:YES];
    [self hideDaysDetail];
    [datesItems removeAllObjects];
    [_datesTableView reloadData];
    [self startService];
}

- (void)changePollUI {
    [_redPointImage setHidden:YES];
}


-(void)holidayBonus:(NSString *)employeNumber option:(NSString *)optionNumber selectedDate:(NSString *)selectedDate {
    [WorkerHolidayWS holidayBonus:employeNumber option:optionNumber selectedDate:selectedDate successBlock:^(id data) {
        // El hud lo maneja startService; aquí no lo tocamos para no interferir con la carga principal
        dispatch_async(dispatch_get_main_queue(), ^{
            @try {
                BaseWSResponseVO *responseData = [Parser tryParseData:[data objectForKey:@"meta"] toObjectOfClass:[BaseWSResponseVO class]];
                if ([responseData.status isEqualToString:@"ERROR"]) {
                    id resultRaw = [[data objectForKey:@"data"] objectForKey:@"response"];
                    NSString *errorCode = (resultRaw && resultRaw != [NSNull null])
                        ? [NSString stringWithFormat:@"%@", [resultRaw valueForKey:@"errorCode"]] : @"";
                    if ([errorCode isEqualToString:@"-6"]) {
                        LogOutHelper *navigation = [[LogOutHelper alloc] init];
                        [navigation logOutNavigation:self.navigationController];
                    }
                    // No cerrar pantalla ni tocar hud para otros errores
                } else {
                    id fec = [[data objectForKey:@"data"] objectForKey:@"response"];

                    HolidayBonusVO *holidayBonusVO = [[HolidayBonusVO alloc] init];
                    holidayBonusVO = [Parser tryParseData:fec toObjectOfClass:[holidayBonusVO class]];
                    NSString *bonusDate = holidayBonusVO.fec_diaprimavacacional;
                    if (bonusDate && bonusDate.length > 0) {
                        _holidayBonusLabel.text = bonusDate;
                        [_holidayBonusLabel setHidden:NO];
                    }
                }
            } @catch (NSException *e) {
                NSLog(@"[HolidayBonus] Excepción en success block: %@", e);
            }
        });
    } errorBlock:^(id error) {
        NSLog(@"[HolidayBonus] Error: %@", error);
        // No tocar hud ni navegar; la pantalla principal sigue cargando
    }];
}

#pragma mark - Vacaciones por autorizar

// Crea "Vacaciones por autorizar" en el mismo renglón que "Vacaciones agendadas" (debajo del header)
// y guarda los constraints del XIB que se recorren cuando se muestran ambos contadores.
- (void)setupPendingAuthRow {
    UIView *parent = _scheduleHolidaysLabel.superview;
    if (!parent) return;

    _pendingAuthTextLabel = [[UILabel alloc] init];
    _pendingAuthTextLabel.translatesAutoresizingMaskIntoConstraints = NO;
    _pendingAuthTextLabel.font = _scheduleHolidaysLabel.font;
    _pendingAuthTextLabel.textColor = _scheduleHolidaysLabel.textColor;
    _pendingAuthTextLabel.text = @"Vacaciones por autorizar";
    _pendingAuthTextLabel.hidden = YES;
    [parent addSubview:_pendingAuthTextLabel];

    _pendingAuthValueLabel = [[UILabel alloc] init];
    _pendingAuthValueLabel.translatesAutoresizingMaskIntoConstraints = NO;
    _pendingAuthValueLabel.font = _scheduleHolidaysDaysLabel.font;
    _pendingAuthValueLabel.textColor = _scheduleHolidaysDaysLabel.textColor;
    _pendingAuthValueLabel.textAlignment = NSTextAlignmentRight;
    _pendingAuthValueLabel.hidden = YES;
    [parent addSubview:_pendingAuthValueLabel];

    [NSLayoutConstraint activateConstraints:@[
        [_pendingAuthTextLabel.topAnchor constraintEqualToAnchor:_headerView.bottomAnchor constant:12],
        [_pendingAuthTextLabel.leadingAnchor constraintEqualToAnchor:_scheduleHolidaysLabel.leadingAnchor],
        [_pendingAuthTextLabel.heightAnchor constraintEqualToConstant:15],
        [_pendingAuthValueLabel.centerYAnchor constraintEqualToAnchor:_pendingAuthTextLabel.centerYAnchor],
        [_pendingAuthValueLabel.trailingAnchor constraintEqualToAnchor:_scheduleHolidaysDaysLabel.trailingAnchor],
        [_pendingAuthValueLabel.leadingAnchor constraintGreaterThanOrEqualToAnchor:_pendingAuthTextLabel.trailingAnchor constant:8],
    ]];

    NSArray *shiftedViews = @[_scheduleHolidaysLabel, _scheduleHolidaysDaysLabel, _holidaysLabelTitle, _daysButton];
    NSMutableArray *constraints = [NSMutableArray array];
    NSMutableArray *constants = [NSMutableArray array];
    for (NSLayoutConstraint *c in parent.constraints) {
        if (c.secondItem == _headerView && c.secondAttribute == NSLayoutAttributeBottom &&
            c.firstAttribute == NSLayoutAttributeTop && [shiftedViews containsObject:c.firstItem]) {
            [constraints addObject:c];
            [constants addObject:@(c.constant)];
        }
    }
    _scheduleRowsTopConstraints = constraints;
    _scheduleRowsTopConstants = constants;
}

// Muestra el contador si hay días por autorizar. Cuando "agendadas" también está visible,
// recorre agendadas y "Días de vacaciones" un renglón hacia abajo.
- (void)refreshPendingAuthRowForceHidden:(BOOL)forceHidden {
    BOOL show = !forceHidden && _pendingAuthDays > 0;
    if (show) {
        NSString *pre = [NSString stringWithFormat:@"%.1f", _pendingAuthDays];
        NSString *days = [pre hasSuffix:@".5"] ? pre : [NSString stringWithFormat:@"%.f", _pendingAuthDays];
        _pendingAuthValueLabel.text = [NSString stringWithFormat:@"%@ %@", days, _pendingAuthDays > 1 ? @"días" : @"día"];
    }
    _pendingAuthTextLabel.hidden = !show;
    _pendingAuthValueLabel.hidden = !show;

    CGFloat offset = (show && !_scheduleHolidaysLabel.hidden) ? 19 : 0;
    for (NSUInteger i = 0; i < _scheduleRowsTopConstraints.count; i++) {
        _scheduleRowsTopConstraints[i].constant = [_scheduleRowsTopConstants[i] floatValue] + offset;
    }
}

@end
