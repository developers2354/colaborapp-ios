//
//  HolidayStatusViewController.m
//  KokoTemplate
//
//  Created by Sergio on 7/2/19.
//  Copyright © 2019 Kokonut. All rights reserved.
//

#import "HolidayStatusViewController.h"
#import "WorkerHolidayVO.h"
#import "FSCalendarCollectionView.h"
#import "Colaborador.h"
@interface HolidayStatusViewController () <FSCalendarDataSource,FSCalendarDelegate,FSCalendarDelegateAppearance, PushNavigationDelegate> {
    YBHud *hud;
    NSMutableArray *datesArray;
    NSMutableArray *halfDatesArray;
    DeskChatViewController *action;
    AppDelegate *appDel;
}
@property (weak, nonatomic) IBOutlet UIButton *backButton;
@property (weak, nonatomic) IBOutlet UIScrollView *mainScroll;

@property (strong, nonatomic) IBOutlet UIView *cancelView;
@property (weak, nonatomic) IBOutlet UIView *infoCancelView;
@property (weak, nonatomic) IBOutlet UILabel *cancelStatusLabel;
@property (weak, nonatomic) IBOutlet UILabel *cancelStartDateLabel;
@property (weak, nonatomic) IBOutlet UILabel *cancelEndDateLabel;
@property (weak, nonatomic) IBOutlet UILabel *cancelDaysLabel;
@property (weak, nonatomic) IBOutlet UILabel *managerCancelLabel;
@property (weak, nonatomic) IBOutlet UILabel *rejectDayCancelLabel;
@property (weak, nonatomic) IBOutlet UILabel *commentsRejectLabel;

@property (strong, nonatomic) IBOutlet UIView *detailView;
@property (weak, nonatomic) IBOutlet UIView *infoDetailView;
@property (weak, nonatomic) IBOutlet UILabel *infoStatusLabel;
@property (weak, nonatomic) IBOutlet UILabel *infoStartDateLabel;
@property (weak, nonatomic) IBOutlet UILabel *infoEndDateLabel;
@property (weak, nonatomic) IBOutlet UILabel *infoDaysLabel;
@property (weak, nonatomic) IBOutlet UIButton *commentsButton;
@property (weak, nonatomic) IBOutlet UIView *infoManagerView;
@property (weak, nonatomic) IBOutlet UILabel *infoManagerLabel;
@property (weak, nonatomic) IBOutlet UILabel *infoManagerDateLabel;
@property (weak, nonatomic) IBOutlet UILabel *infoManagerCommentsLabel;
@property (weak, nonatomic) IBOutlet FSCalendar *infoCalendarView;

@property (weak, nonatomic) IBOutlet UIButton *cancelHolidaysButton;
@property (weak, nonatomic) IBOutlet UIView *headerView;

@property (strong, nonatomic) NSDateFormatter *dateFormatter1;
@property (nonatomic) BOOL observationsOn;
@property (weak, nonatomic) IBOutlet NSLayoutConstraint *infoViewHeight;
@property (strong, nonatomic) WorkerHolidayVO *workerManagerVO;

@property (weak, nonatomic) IBOutlet UILabel *dateRejectLabel;
@property (weak, nonatomic) IBOutlet UILabel *motiveRejectLabel;
@property (nonatomic, assign) int commentNumber;
@property (weak, nonatomic) IBOutlet UILabel *motiveLabel;
@property (weak, nonatomic) IBOutlet NSLayoutConstraint *cancelViewHeight;
@property (strong, nonatomic) IBOutlet UILabel *fontMediumLabel;
@property (weak, nonatomic) IBOutlet UIButton *chatButton;
@property (weak, nonatomic) IBOutlet UIImageView *notificationBadgeZendesk;

@end

@implementation HolidayStatusViewController

- (void)viewDidLoad {
    [super viewDidLoad];
    appDel = (AppDelegate*) [UIApplication sharedApplication].delegate;
    appDel.delegateForNavigation = self;
    action = [[DeskChatViewController alloc]init];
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
    _commentNumber = 0;
    hud = [[YBHud alloc] initWithHudType:DGActivityIndicatorAnimationTypeBallBeat andText:@"Cargando"];
    [hud showInView:self.view animated:YES];
    datesArray = [[NSMutableArray alloc] init];
    halfDatesArray = [[NSMutableArray alloc] init];
    [_mainScroll setHidden:YES];
    [self connected];
    // Regla (igual que Android): el colaborador solo cancela solicitudes Pendientes que aún no empiezan.
    if (![self canCancelPeriod:_workerVO]) {
        [_cancelHolidaysButton setHidden:YES];
    }
    if (_workerVO.idu_estatus == 4 || _workerVO.idu_estatus == 3) {
        _dateRejectLabel.text = @"Fecha";
        _motiveRejectLabel.text = @"Motivo";
    }
    [_motiveLabel setHidden:YES];
    // Do any additional setup after loading the view from its nib.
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
    
   // _infoCancelView.layer.shadowColor = [UIColor colorWithRed:0.0f / 255.0f green:32.0f / 255.0f blue:56.0f / 255.0f alpha:0.60f].CGColor;
    _infoCancelView.layer.shadowOffset = CGSizeMake(1, 2);
    _infoCancelView.layer.shadowOpacity = 0.5;
    _infoCancelView.layer.shadowRadius = 5;
    _infoCancelView.layer.cornerRadius = 5;
    
   // _infoDetailView.layer.shadowColor = [UIColor colorWithRed:0.0f / 255.0f green:32.0f / 255.0f blue:56.0f / 255.0f alpha:0.60f].CGColor;
    _infoDetailView.layer.shadowOffset = CGSizeMake(1, 2);
    _infoDetailView.layer.shadowOpacity = 0.5;
    _infoDetailView.layer.shadowRadius = 5;
    _infoDetailView.layer.cornerRadius = 5;
    
    _cancelHolidaysButton.layer.cornerRadius = _cancelHolidaysButton.frame.size.height / 2.0;
    _cancelHolidaysButton.clipsToBounds = YES;
    
    //SE AÑADE LA VISTA DE STATUS DEPENDIENDO DE SI ES CANCELADO O RECHAZADO
    
    if (_workerVO.idu_estatus == 1 || _workerVO.idu_estatus == 6 || _workerVO.idu_estatus == 0 || _workerVO.idu_estatus == 0 || _workerVO.idu_estatus == 5) {
        [_mainScroll addSubview:_detailView];
        [_detailView setFrame:CGRectMake(0, 0, self.view.frame.size.width, _detailView.frame.size.height + (_commentNumber / 4))];
        [_mainScroll setContentSize:CGSizeMake(self.view.frame.size.width, self.detailView.frame.size.height)];
    } else {
        [_mainScroll addSubview:_cancelView];
        [_cancelView setFrame:CGRectMake(0, 0, self.view.frame.size.width, _cancelView.frame.size.height + (_commentNumber / 4))];
        [_mainScroll setContentSize:CGSizeMake(self.view.frame.size.width, self.cancelView.frame.size.height)];
        [_mainScroll setScrollEnabled:NO];
        [_cancelHolidaysButton setHidden:YES];
    }
}

- (void)viewDidAppear:(BOOL)animated {
    [super viewDidAppear:YES];
    [self changeMonthName];
}

#pragma mark - IBAction
//ACCIONES DE BOTONES

- (IBAction)cancelHolidaysAction:(id)sender {
    [self presentViewController:[Alerts alertToCloseSessionOrCancelHolidays:@"Atención" andMessage:@"¿Quieres cancelar las vacaciones?" setAcceptBlock:^{
        [self cancelHolidays];
    } andSetCancel:^{
        [self dismissViewControllerAnimated:YES completion:nil];
    } itsCancelAction:YES] animated:YES completion:nil];
}

- (IBAction)chatButtonAction:(id)sender {
    action.delegate = self;
    [action startZendeskChat:self department:@"Solicitud vacaciones calendario detalle colaborador"];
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

-(void)cancelHolidays {
    hud = [[YBHud alloc] initWithHudType:DGActivityIndicatorAnimationTypeBallBeat andText:@"Cargando"];
    [hud showInView:self.view animated:YES];
    NSString *personId = [[NSUserDefaults standardUserDefaults] stringForKey:@"HOLIDAYS_PERSON_ID"] ?: @"";
    NSArray<NSNumber *> *absenceIds = @[@(_workerVO.idu_folio)];
    [WorkerHolidayWS cancelVacationsWithAbsenceIds:absenceIds personId:personId successBlock:^(id data) {
        dispatch_async(dispatch_get_main_queue(), ^{
            @try {
                BaseWSResponseVO *meta = [Parser tryParseData:[data objectForKey:@"meta"] toObjectOfClass:[BaseWSResponseVO class]];
                [hud dismiss];
                if ([meta.status isEqualToString:@"ERROR"]) {
                    NSString *apiMsg = [Utils extractVacationsErrorMessage:data];
                    NSString *finalMsg = (apiMsg.length > 0) ? apiMsg : @"Servicio no disponible en este momento, intente más tarde";
                    [self presentViewController:[Alerts showNewAlertWithTitle:@"Alerta" andMessage:finalMsg titleButton:@"Aceptar" setAcceptBlock:nil btnCancel:NO andSetCancel:nil errorCode:nil whitFontSize:0] animated:YES completion:nil];
                    return;
                }
                // Mensaje fijo, ignoramos lo que regrese la API (que a veces menciona HCM o leyendas extra).
                [self alertSucessImage:@"Atención" andMessage:@"Cancelación realizada correctamente" titleButton:@"Aceptar" setAcceptBlock:^{ [self backNavigation]; } btnCancel:NO andSetCancel:nil];
            } @catch (NSException *e) {
                NSLog(@"[CancelHoliday] Exception: %@", e);
                [hud dismiss];
            }
        });
    } errorBlock:^(id error) {
        dispatch_async(dispatch_get_main_queue(), ^{
            [hud dismiss];
            NSString *apiMsg = [Utils extractVacationsErrorMessage:error];
            NSString *finalMsg = (apiMsg.length > 0) ? apiMsg : @"Servicio no disponible en este momento, intente más tarde";
            [self presentViewController:[Alerts showNewAlertWithTitle:@"Alerta" andMessage:finalMsg titleButton:@"Aceptar" setAcceptBlock:nil btnCancel:NO andSetCancel:nil errorCode:nil whitFontSize:0] animated:YES completion:nil];
        });
    }];
}

- (IBAction)backAction:(id)sender {
    [self.navigationController popViewControllerAnimated:YES];
}
- (IBAction)observationsAction:(id)sender {
    if (_observationsOn != YES) {
        _observationsOn = YES;
        _infoViewHeight.constant = 126 + _commentNumber;
        [_motiveLabel setHidden:NO];
        [_commentsButton setImage:[UIImage imageNamed:@"icnArrowUp"] forState:UIControlStateNormal];
    } else {
        [_motiveLabel setHidden:YES];
        _infoViewHeight.constant = 0;
        _observationsOn = NO;
        [_commentsButton setImage:[UIImage imageNamed:@"icnArrowDown"] forState:UIControlStateNormal];
    }
    [self viewDidLayoutSubviews];
}

- (void)connected {
    //SE REVISA CONEXIÓN A INTERNET
    Reachability *reach = [Reachability reachabilityForInternetConnection];
    
    if ([reach currentReachabilityStatus]) {
        [self startService];
    } else {
        [self presentViewController:[Alerts showNewAlertWithTitle:@"Alerta" andMessage:@"Servicio no disponible en este momento, intente más tarde" titleButton:@"Aceptar" setAcceptBlock:^{
             [self.navigationController popViewControllerAnimated:YES];
        } btnCancel:NO andSetCancel:nil errorCode:nil whitFontSize:0] animated:YES completion:nil];
    }
}

#pragma mark - WS

-(void)startService {
    [WorkerHolidayWS getHolidayDetailsWithAbsenceId:_workerVO.idu_folio successBlock:^(id data) {
        dispatch_async(dispatch_get_main_queue(), ^{
            @try {
                BaseWSResponseVO *meta = [Parser tryParseData:[data objectForKey:@"meta"] toObjectOfClass:[BaseWSResponseVO class]];
                if ([meta.status isEqualToString:@"ERROR"]) {
                    id result = [[data objectForKey:@"data"] objectForKey:@"response"];
                    NSString *errorCode = [NSString stringWithFormat:@"%@", [result valueForKey:@"errorCode"]];
                    [hud dismiss];
                    [self presentViewController:[Alerts showNewAlertWithTitle:@"Alerta" andMessage:@"Servicio no disponible en este momento, intente más tarde" titleButton:@"Aceptar" setAcceptBlock:^{
                        if ([errorCode isEqualToString:@"-6"]) {
                            LogOutHelper *nav = [[LogOutHelper alloc] init];
                            [nav logOutNavigation:self.navigationController];
                        } else {
                            [self.navigationController popViewControllerAnimated:YES];
                        }
                    } btnCancel:NO andSetCancel:nil errorCode:errorCode whitFontSize:0] animated:YES completion:nil];
                } else {
                    NSArray *result = [[data objectForKey:@"data"] objectForKey:@"response"];
                    WorkerHolidayVO *holidayVO = [Parser tryParseData:result[0] toObjectOfClass:[WorkerHolidayVO class]];
                    _workerManagerVO = holidayVO;
                    // Fechas reales y medios días según el desglose "days" del detalle (si no viene se usa el resumen).
                    [WorkerHolidayWS applyRealDatesFromPeriod:result[0] toDatesVO:_workerVO];
                    [self populateDetailUI:holidayVO];
                }
            } @catch (NSException *e) {
                NSLog(@"[HolidayDetail] Exception: %@", e);
                [hud dismiss];
                [self.navigationController popViewControllerAnimated:YES];
            }
        });
    } errorBlock:^(id error) {
        dispatch_async(dispatch_get_main_queue(), ^{
            [hud dismiss];
            [self presentViewController:[Alerts showNewAlertWithTitle:@"Alerta" andMessage:@"Servicio no disponible en este momento, intente más tarde" titleButton:@"Aceptar" setAcceptBlock:^{
                [self backNavigation];
            } btnCancel:NO andSetCancel:nil errorCode:nil whitFontSize:0] animated:YES completion:nil];
        });
    }];
}

-(void)populateDetailUI:(WorkerHolidayVO *)holidayVO {
    NSString *colorletra = (holidayVO.colorletra && holidayVO.colorletra.length > 0) ? holidayVO.colorletra : _workerVO.colorletra;

    _cancelStatusLabel.text = [NSString stringWithFormat:@"%@", holidayVO.des_estatus];
    _infoStatusLabel.text = [NSString stringWithFormat:@"%@", holidayVO.des_estatus];

    _cancelStatusLabel.backgroundColor = [Utils colorWithHexString:holidayVO.color];
    _infoStatusLabel.backgroundColor = [Utils colorWithHexString:holidayVO.color];

    _cancelStatusLabel.textColor = [Utils colorWithHexString:colorletra];
    _infoStatusLabel.textColor = [Utils colorWithHexString:colorletra];

    CGSize yourLabelSize = [_cancelStatusLabel.text sizeWithAttributes:@{NSFontAttributeName : [UIFont fontWithName:_cancelStatusLabel.font.fontName size:_cancelStatusLabel.font.pointSize]}];
    CGRect mainframe = _cancelStatusLabel.frame;
    mainframe.size.width = yourLabelSize.width + 20;
    _cancelStatusLabel.frame = mainframe;
    _cancelStatusLabel.layer.cornerRadius = _cancelStatusLabel.bounds.size.height / 2;
    _cancelStatusLabel.clipsToBounds = YES;

    CGSize yourLabelSizeInfo = [_infoStatusLabel.text sizeWithAttributes:@{NSFontAttributeName : [UIFont fontWithName:_infoStatusLabel.font.fontName size:_infoStatusLabel.font.pointSize]}];
    CGRect mainframeInfo = _infoStatusLabel.frame;
    mainframeInfo.size.width = yourLabelSizeInfo.width + 20;
    _infoStatusLabel.frame = mainframeInfo;
    _infoStatusLabel.layer.cornerRadius = _infoStatusLabel.bounds.size.height / 2;
    _infoStatusLabel.clipsToBounds = YES;

    _cancelStartDateLabel.text = [NSString stringWithFormat:@"%@", holidayVO.fec_ini];
    _infoStartDateLabel.text = [NSString stringWithFormat:@"%@", holidayVO.fec_ini];

    _cancelEndDateLabel.text = [NSString stringWithFormat:@"%@", holidayVO.fec_fin];
    _infoEndDateLabel.text = [NSString stringWithFormat:@"%@", holidayVO.fec_fin];

    NSString *numDias = [NSString stringWithFormat:@"%@", holidayVO.num_dias];
    float preNumDias = [numDias floatValue];
    if ([numDias containsString:@".5"]) {
        numDias = [NSString stringWithFormat:@"%.1f días", preNumDias];
    } else {
        numDias = [NSString stringWithFormat:@"%.f días", preNumDias];
    }
    _cancelDaysLabel.text = numDias;
    _infoDaysLabel.text = numDias;

    _managerCancelLabel.text = [NSString stringWithFormat:@"%@", holidayVO.nom_gerente];
    _managerCancelLabel.textColor = [Utils colorWithHexString:holidayVO.color_gerente];

    _infoManagerLabel.text = [NSString stringWithFormat:@"%@", holidayVO.nom_gerente];
    _infoManagerLabel.textColor = [Utils colorWithHexString:holidayVO.color_gerente];

    _rejectDayCancelLabel.text = [NSString stringWithFormat:@"%@", holidayVO.fec_estatus];
    _infoManagerDateLabel.text = [NSString stringWithFormat:@"%@", holidayVO.fec_estatus];

    _commentsRejectLabel.text = [NSString stringWithFormat:@"%@", holidayVO.des_comentario];
    _infoManagerCommentsLabel.text = [NSString stringWithFormat:@"%@", holidayVO.des_comentario];

    CGSize maximumLabelSize = CGSizeMake(296, FLT_MAX);
    CGSize expectedLabelSize = [_commentsRejectLabel.text sizeWithFont:_commentsRejectLabel.font constrainedToSize:maximumLabelSize lineBreakMode:_infoManagerCommentsLabel.lineBreakMode];
    CGRect newFrame = _infoManagerCommentsLabel.frame;
    newFrame.size.height = expectedLabelSize.height;
    _infoManagerCommentsLabel.frame = newFrame;

    CGSize expectedLabelSizeTwo = [_infoManagerCommentsLabel.text sizeWithFont:_infoManagerCommentsLabel.font constrainedToSize:maximumLabelSize lineBreakMode:_infoManagerCommentsLabel.lineBreakMode];
    CGRect newFrameTwo = _infoManagerCommentsLabel.frame;
    newFrameTwo.size.height = expectedLabelSizeTwo.height;
    _infoManagerCommentsLabel.frame = newFrameTwo;

    if (_workerVO.idu_estatus == 1 || _workerVO.idu_estatus == 6 || _workerVO.idu_estatus == 0 || _workerVO.idu_estatus == 5) {
        _commentNumber = newFrameTwo.size.height;
    } else {
        _commentNumber = newFrame.size.height;
        _cancelViewHeight.constant = 126 + _commentNumber;
    }

    if (_workerVO.idu_estatus == 1 || _workerVO.idu_estatus == 6 || _workerVO.idu_estatus == 0 || _workerVO.idu_estatus == 5) {
        _dateFormatter1 = [[NSDateFormatter alloc] init];
        [self setCalendarInfo];
        [self getDuplicateDates];
    }

    dispatch_after(dispatch_time(DISPATCH_TIME_NOW, (int64_t)(0.5 * NSEC_PER_SEC)), dispatch_get_main_queue(), ^{
        [_mainScroll setHidden:NO];
        [hud dismiss];
    });
}

-(void)workerHoliday:(NSString *)employeNumber option:(NSString *)optionNumber folio:(NSString *)folioID managerNumber:(NSString *)managerNumber substituteNumber:(NSString *)substituteNumber replacementNumber:(NSString *)replacementNumber dates:(NSMutableArray*)dates {
    [WorkerHolidayWS workerHoliday:employeNumber option:optionNumber folio:folioID managerNumber:managerNumber substituteNumber:substituteNumber replacementNumber:replacementNumber dates:dates successBlock:^(id data) {
        dispatch_async(dispatch_get_main_queue(), ^{
            @try {
                BaseWSResponseVO *responseData = [Parser tryParseData:[data objectForKey:@"meta"] toObjectOfClass:[BaseWSResponseVO class]];
                if ([responseData.status isEqualToString:@"ERROR"]) {
                    id result = [[data objectForKey:@"data"] objectForKey:@"response"];
                    NSString *errorCode = [NSString stringWithFormat:@"%@", [result valueForKey:@"errorCode"]];
                    [hud dismiss];
                    [self presentViewController:[Alerts showNewAlertWithTitle:@"Alerta" andMessage:@"Servicio no disponible en este momento, intente más tarde" titleButton:@"Aceptar" setAcceptBlock:^{
                        if ([errorCode isEqualToString:@"-6"]) {
                            LogOutHelper *nav = [[LogOutHelper alloc] init];
                            [nav logOutNavigation:self.navigationController];
                        } else {
                            [self.navigationController popViewControllerAnimated:YES];
                        }
                    } btnCancel:NO andSetCancel:nil errorCode:errorCode whitFontSize:0] animated:YES completion:nil];
                } else {
                    // Cancel (option 5)
                    id resp0 = [[data objectForKey:@"data"] objectForKey:@"response"];
                    if ([resp0 isKindOfClass:[NSArray class]] && [(NSArray*)resp0 count] > 0) {
                        resp0 = ((NSArray*)resp0)[0];
                    }
                    NSString *clv = [NSString stringWithFormat:@"%@", [resp0 valueForKey:@"clv_estado"]];
                    if ([clv isEqualToString:@"1"]) {
                        [hud dismiss];
                        NSString *message = [NSString stringWithFormat:@"%@", [resp0 valueForKey:@"des_mensaje"]];
                        [self alertSucessImage:@"Atención" andMessage:message titleButton:@"Aceptar" setAcceptBlock:^{ [self backNavigation]; } btnCancel:NO andSetCancel:nil];
                    } else {
                        [hud dismiss];
                    }
                }
            } @catch (NSException *e) {
                NSLog(@"[CancelHoliday] Exception: %@", e);
                [hud dismiss];
            }
        });
    } errorBlock:^(id error) {
        dispatch_async(dispatch_get_main_queue(), ^{
            [hud dismiss];
            [self presentViewController:[Alerts showNewAlertWithTitle:@"Alerta" andMessage:@"Servicio no disponible en este momento, intente más tarde" titleButton:@"Aceptar" setAcceptBlock:^{
                [self backNavigation];
            } btnCancel:NO andSetCancel:nil errorCode:nil whitFontSize:0] animated:YES completion:nil];
        });
    }];
}

-(void)alertSucessImage:(NSString *)title andMessage:(NSString*)message titleButton:(NSString*)titleBtn setAcceptBlock:(void(^)(void))accept btnCancel:(BOOL)btnCancel andSetCancel:(void(^)(void))cancel {
    AlertWithdrawSavingsViewController *alertPrint = [[AlertWithdrawSavingsViewController alloc] initWithNibName:@"AlertWithdrawSavingsViewController" bundle:[NSBundle mainBundle]];
    [alertPrint restartView];
    alertPrint.modalPresentationStyle = UIModalPresentationFullScreen;
    alertPrint.modalPresentationStyle = UIModalPresentationCustom;
    [self presentViewController:alertPrint animated:YES completion:nil];
    [alertPrint setAcceptBlock:accept];
    [alertPrint hideTexts];
    alertPrint.messageLabel.text = message;
    [alertPrint.okButton setTitle:@"Aceptar" forState:UIControlStateNormal];
    UIFont *font = alertPrint.messageLabel.font;
 
    alertPrint.messageLabel.font = [font fontWithSize:19];
    
    [hud dismiss];
}

-(void)backNavigation {
    [self.navigationController popViewControllerAnimated:YES];
}

#pragma mark - Calendar
//DELGADOS DE CALENDARIO

-(void)setCalendarInfo {
    NSLocale *locale = [[NSLocale alloc] initWithLocaleIdentifier:@"es_MX"];
    [_infoCalendarView setLocale:locale];
    _infoCalendarView.appearance.caseOptions = FSCalendarCaseOptionsHeaderUsesUpperCase;
    _infoCalendarView.appearance.caseOptions = FSCalendarCaseOptionsWeekdayUsesSingleUpperCase;
    _infoCalendarView.placeholderType = FSCalendarPlaceholderTypeNone;
    _infoCalendarView.clipsToBounds = YES;
    _infoCalendarView.dataSource = self;
    _infoCalendarView.delegate = self;
    _infoCalendarView.layer.cornerRadius = 5;
    _infoCalendarView.today = nil;
    _infoViewHeight.constant = 0; //156
    UIFont *font = _cancelDaysLabel.font;
    UIFont *fontMedium = _fontMediumLabel.font;
    _infoCalendarView.appearance.headerTitleFont = [font fontWithSize:14];
    _infoCalendarView.appearance.weekdayFont = [fontMedium fontWithSize:12];
    _infoCalendarView.appearance.titleFont = [fontMedium fontWithSize:13];
    _infoCalendarView.firstWeekday = 2;
}

// Normalizes "DayName DD-MM-YYYY" or "YYYY-MM-DD" to "dd-MM-yyyy"
- (NSString *)ddMMyyyyFromDateString:(NSString *)dateString {
    if (!dateString || dateString.length == 0) return @"";
    NSArray *spaceParts = [dateString componentsSeparatedByString:@" "];
    NSString *datePart = (spaceParts.count >= 2) ? spaceParts[1] : spaceParts[0];
    datePart = [datePart stringByReplacingOccurrencesOfString:@"," withString:@""];
    NSArray *components = [datePart componentsSeparatedByString:@"-"];
    if (components.count < 3) return @"";
    if (((NSString *)components[0]).length == 4) {
        return [NSString stringWithFormat:@"%@-%@-%@", components[2], components[1], components[0]];
    }
    return datePart;
}

- (NSDate *)minimumDateForCalendar:(FSCalendar *)calendar {
    _dateFormatter1.dateFormat = @"dd-MM-yyyy";
    return [self.dateFormatter1 dateFromString:[self ddMMyyyyFromDateString:_infoStartDateLabel.text]];
}

- (NSDate *)maximumDateForCalendar:(FSCalendar *)calendar {
    _dateFormatter1.dateFormat = @"dd-MM-yyyy";
    return [self.dateFormatter1 dateFromString:[self ddMMyyyyFromDateString:_infoEndDateLabel.text]];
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
    } else if ([datesArray containsObject:futureString]) {
        // Se colorean los que estan marcados cuando se llama desde el icono del calendario en la pantalla de periodo vacacionales
        //return [UIColor colorNamed:@"Dia_seleccionado"];
        return [UIColor colorWithRed:(109/255.f) green:(195/255.f) blue:(16/255.f) alpha:1.0];
    } else {
        return nil;
    }
 
}

// Medio día: círculo solo con borde verde (igual que en el selector de fechas de Android)
- (UIColor *)calendar:(FSCalendar *)calendar appearance:(FSCalendarAppearance *)appearance borderDefaultColorForDate:(NSDate *)date {
    NSDateFormatter *formatter = [[NSDateFormatter alloc] init];
    formatter.locale = [NSLocale localeWithLocaleIdentifier:@"en_US_POSIX"];
    [formatter setDateFormat:@"dd-MM-yyyy"];
    NSString *futureString = [formatter stringFromDate:date];
    if ([halfDatesArray containsObject:futureString] && [datesArray containsObject:futureString]) {
        return [UIColor colorWithRed:(109/255.f) green:(195/255.f) blue:(16/255.f) alpha:1.0];
    }
    return nil;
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
    
    /*if ([datesArray containsObject:futureString]) {
        return [UIColor colorNamed:@"Text_blanco"];
    } else {
        return [UIColor colorNamed:@"Text_blanco"];
    }*/
    return [UIColor colorNamed:@"Text_blanco"];
}

- (BOOL)calendar:(FSCalendar *)calendar shouldSelectDate:(NSDate *)date atMonthPosition:(FSCalendarMonthPosition)monthPosition {
    return NO;
}

-(void)getDuplicateDates {
    // Solo se pintan las fechas reales del periodo (un periodo reagendado puede tener huecos, ej. 13 y 18)
    // y los medios días van solo con borde. Sin fechas reales se pinta todo el rango, incluido el último día.
    WorkerHolidayDatesVO *periodVO = [[WorkerHolidayDatesVO alloc] init];
    periodVO.fec_ini = [WorkerHolidayWS dateFromPeriodString:_infoStartDateLabel.text] ? _infoStartDateLabel.text : _workerVO.fec_ini;
    periodVO.fec_fin = [WorkerHolidayWS dateFromPeriodString:_infoEndDateLabel.text] ? _infoEndDateLabel.text : _workerVO.fec_fin;
    periodVO.num_dias = _infoDaysLabel.text;
    periodVO.absenceDates = _workerVO.absenceDates;
    periodVO.halfDayDates = _workerVO.halfDayDates;

    datesArray = [NSMutableArray arrayWithArray:[WorkerHolidayWS realDaysOfPeriod:periodVO format:@"dd-MM-yyyy"]];
    halfDatesArray = [NSMutableArray arrayWithArray:[WorkerHolidayWS halfDaysOfPeriod:periodVO format:@"dd-MM-yyyy"]];

    [_infoCalendarView reloadData];
}

- (int)parseDateToYYYYMMDD:(NSString *)dateString {
    if (!dateString || dateString.length == 0) return 0;
    NSArray *spaceParts = [dateString componentsSeparatedByString:@" "];
    NSString *datePart = (spaceParts.count >= 2) ? spaceParts[1] : spaceParts[0];
    datePart = [datePart stringByReplacingOccurrencesOfString:@"," withString:@""];
    NSArray *components = [datePart componentsSeparatedByString:@"-"];
    if (components.count < 3) return 0;
    if (((NSString *)components[0]).length == 4) {
        // YYYY-MM-DD
        return [[NSString stringWithFormat:@"%@%@%@", components[0], components[1], components[2]] intValue];
    } else {
        // DD-MM-YYYY
        return [[NSString stringWithFormat:@"%@%@%@", components[2], components[1], components[0]] intValue];
    }
}

-(BOOL)canCancelPeriod:(WorkerHolidayDatesVO *)workerVO {
    BOOL isPending = workerVO.idu_estatus == 1 || [[workerVO.nom_estatus lowercaseString] ?: @"" containsString:@"pendiente"];
    if (!isPending) return NO;
    NSDateFormatter *fmt = [[NSDateFormatter alloc] init];
    fmt.locale = [NSLocale localeWithLocaleIdentifier:@"en_US_POSIX"];
    fmt.calendar = [NSCalendar calendarWithIdentifier:NSCalendarIdentifierGregorian];
    [fmt setDateFormat:@"yyyyMMdd"];
    int today = [[fmt stringFromDate:[NSDate date]] intValue];
    return today < [self parseDateToYYYYMMDD:workerVO.fec_ini];
}

-(void)changeMonthName {
    FSCalendarCollectionView *collection = _infoCalendarView.calendarHeaderView.collectionView;
    NSArray *check = [collection visibleCells];
    for(int i=0;i<check.count;i++) {
        FSCalendarHeaderCell * cell = [check objectAtIndex:i];
        cell.titleLabel.text = [cell.titleLabel.text capitalizedString];
    }
}

@end
