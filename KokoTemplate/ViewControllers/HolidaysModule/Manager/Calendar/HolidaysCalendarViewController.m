//
//  HolidaysCalendarViewController.m
//  KokoTemplate
//
//  Created by SNAKE on 7/31/19.
//  Copyright © 2019 Kokonut. All rights reserved.
//

#import "HolidaysCalendarViewController.h"

#import "ManagerHolidaysWS.h"
#import "WorkerHolidayWS.h"
#import "Colaborador.h"
#import "ManagerWorkerCalendarViewController.h"
#import "FSCalendarCollectionView.h"
#import "ManagerHolidayVO.h"
#import "WorkersListTableViewCell.h"
#import <SDWebImage/SDWebImageDownloader.h>
#import <SDWebImage/SDImageCache.h>

#define CELL_LIST_ID @"WorkerListCell"

@interface HolidaysCalendarViewController () <FSCalendarDataSource,FSCalendarDelegate,FSCalendarDelegateAppearance, PushNavigationDelegate> {
    YBHud *hud;
    NSMutableDictionary *calendarData;
    NSMutableArray *datesArray;
    NSMutableArray *halfDatesArray;
    NSMutableArray*workersItems;
    DeskChatViewController *action;
    AppDelegate *appDel;
    SDWebImageDownloader *manager;
}
@property (weak, nonatomic) IBOutlet UIView *headerView;
@property (weak, nonatomic) IBOutlet UIView *infoView;

@property (weak, nonatomic) IBOutlet UILabel *statusLabel;
@property (weak, nonatomic) IBOutlet UILabel *dateIniLabel;
@property (weak, nonatomic) IBOutlet UILabel *dateEndLabel;
@property (weak, nonatomic) IBOutlet UILabel *holidaysLabel;

@property (weak, nonatomic) IBOutlet UIButton *observationsBuTTON;

@property (weak, nonatomic) IBOutlet UITableView *workerTableView;

@property (weak, nonatomic) IBOutlet FSCalendar *calendar;

@property (weak, nonatomic) IBOutlet UIButton *cancelButton;
@property (weak, nonatomic) IBOutlet UIButton *okButton;

@property (weak, nonatomic) IBOutlet UIButton *listViewButton;
@property (weak, nonatomic) IBOutlet UIButton *calendarViewButton;

@property (strong, nonatomic) NSDateFormatter *dateFormatter1;
@property (nonatomic) BOOL observationsOn;
@property (weak, nonatomic) IBOutlet UILabel *empalmeLabel;
@property (weak, nonatomic) IBOutlet UIScrollView *mainScroll;
@property (weak, nonatomic) IBOutlet UIView *commentView;
@property (weak, nonatomic) IBOutlet NSLayoutConstraint *commentViewHeight; // Valor: 64 abierto
@property (weak, nonatomic) IBOutlet UILabel *commentLabel;
@property (strong, nonatomic) IBOutlet UIView *contentView;

@property (weak, nonatomic) IBOutlet UILabel *monthLabel;
@property (weak, nonatomic) IBOutlet UILabel *yearLabel;
@property (nonatomic, assign) int commentNumber;

@property (weak, nonatomic) IBOutlet UILabel *fontMediumLabel;
@property (weak, nonatomic) IBOutlet UILabel *fontBoldLabel;
@property (weak, nonatomic) IBOutlet UIButton *chatButton;
@property (weak, nonatomic) IBOutlet UIImageView *notificationBadgeZendesk;

@end

@implementation HolidaysCalendarViewController

//DETALLE DE FECHA SELECCIONADA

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
    calendarData = [[NSMutableDictionary alloc] init];
    _dateFormatter1 = [[NSDateFormatter alloc] init];
    datesArray = [[NSMutableArray alloc] init];
    halfDatesArray = [[NSMutableArray alloc] init];
    workersItems = [[NSMutableArray alloc] init];
    _workerTableView.delegate = self;
    _workerTableView.dataSource = self;
    _workerTableView.tableFooterView = [[UIView alloc] init];
    _statusLabel.text = _workerVO.nom_estatus;
    _dateIniLabel.text = _workerVO.fec_ini;
    _dateEndLabel.text = _workerVO.fec_fin;
    _statusLabel.backgroundColor = [Utils colorWithHexString:_workerVO.color];
    _statusLabel.textColor = [Utils colorWithHexString:_workerVO.colorletra];
    UIFont *font = _fontBoldLabel.font;
    UIFont *fontMedium = _fontMediumLabel.font;
    _calendar.appearance.headerTitleFont = [font fontWithSize:14];
    _calendar.appearance.weekdayFont = [fontMedium fontWithSize:12];
    _calendar.appearance.titleFont = [fontMedium fontWithSize:13];
    _calendar.firstWeekday = 2;
    [ self getDuplicateDates];
    NSString *numDias = [NSString stringWithFormat:@"%@ días", _workerVO.num_dias];
    float preNumDias = [numDias floatValue];
    if ([numDias containsString:@".5"]) {
        numDias = [NSString stringWithFormat:@"%.1f días", preNumDias];
    } else {
        numDias = [NSString stringWithFormat:@"%.f días", preNumDias];
    }
    _holidaysLabel.text = [NSString stringWithFormat:@"%@",numDias];
    CGSize yourLabelSize = [_statusLabel.text sizeWithAttributes:@{NSFontAttributeName : [UIFont fontWithName:_statusLabel.font.fontName size:_statusLabel.font.pointSize]}];
    CGRect mainframe = _statusLabel.frame;
    mainframe.size.width =  yourLabelSize.width + 20;
    _statusLabel.frame = mainframe;
    _statusLabel.layer.cornerRadius = _statusLabel.bounds.size.height / 2;
    _statusLabel.clipsToBounds = YES;
    [self setCalendarInfo];
    if (IS_IPHONE_5) {
        UIFont *font = _empalmeLabel.font;
        _empalmeLabel.font = [font fontWithSize:12];
    }
    _commentViewHeight.constant = 0;
    [_commentView setHidden:YES];
    if (_workerVO.idu_marca == 1) {
        [_empalmeLabel setHidden: NO];
    }
    
    workersItems = _workerVO.periodos;
    _commentLabel.text = _workerVO.des_comentario;
    CGSize maximumLabelSize = CGSizeMake(296, FLT_MAX);

    CGSize expectedLabelSize = [_commentLabel.text sizeWithFont:_commentLabel.font constrainedToSize:maximumLabelSize lineBreakMode:_commentLabel.lineBreakMode];

    //adjust the label the the new height.
    CGRect newFrame = _commentLabel.frame;
    newFrame.size.height = expectedLabelSize.height;
    _commentLabel.frame = newFrame;

    _commentNumber = newFrame.size.height;

    // Igual que Android: consultar /vacations/details con el idu_folio para tener los datos completos
    // del periodo (incluyendo observaciones actualizadas)
    [self loadPeriodDetails];
    
    if (workersItems.count > 0) {
        [_workerTableView setHidden:NO];
        [_calendar setHidden:YES];
        [_listViewButton setImage:[UIImage imageNamed:@"icn_list_active"] forState:UIControlStateNormal];
        [_calendarViewButton setImage:[UIImage imageNamed:@"noun_Calendar_1585321"] forState:UIControlStateNormal];
    }
    _calendar.appearance.caseOptions = FSCalendarCaseOptionsHeaderUsesUpperCase;
    _calendar.appearance.caseOptions = FSCalendarCaseOptionsWeekdayUsesSingleUpperCase;
    // Do any additional setup after loading the view from its nib.
}

-(void)viewDidLayoutSubviews {
    [super viewDidLayoutSubviews];
    [self setStyles];
}

- (void)viewDidAppear:(BOOL)animated {
    [super viewDidAppear:YES];
    [self changeMonthName];
}

// Llama a GET /vacations/details para traer los datos completos del periodo seleccionado
// (igual que Android cuando entra al detalle: vuelve a consultar y carga observaciones reales)
-(void)loadPeriodDetails {
    long long absenceId = _workerVO.idu_folio;
    if (absenceId <= 0) return;

    NSString *personId = _workerNumberVO.personId ?: @"";
    NSString *assignmentId = _workerNumberVO.assignmentId ?: @"";
    NSString *legalEntityId = _workerNumberVO.legalEntityId ?: @"";
    NSString *managerPersonId = [[NSUserDefaults standardUserDefaults] stringForKey:@"HOLIDAYS_MANAGER_PERSON_ID"] ?: @"";
    NSString *managerId = managerPersonId.length > 0 ? managerPersonId : ([[NSUserDefaults standardUserDefaults] stringForKey:@"HOLIDAYS_PERSON_ID"] ?: @"");

    [ManagerHolidaysWS getHolidayDetailsForManagerWithAbsenceId:absenceId personId:personId assignmentId:assignmentId legalEntityId:legalEntityId managerId:managerId successBlock:^(id data) {
        dispatch_async(dispatch_get_main_queue(), ^{
            @try {
                BaseWSResponseVO *meta = [Parser tryParseData:[data objectForKey:@"meta"] toObjectOfClass:[BaseWSResponseVO class]];
                if (![meta.status isEqualToString:@"SUCCESS"]) return;

                id resultRaw = [[data objectForKey:@"data"] objectForKey:@"response"];
                NSDictionary *result = nil;
                if ([resultRaw isKindOfClass:[NSArray class]] && [(NSArray *)resultRaw count] > 0) {
                    result = ((NSArray *)resultRaw)[0];
                } else if ([resultRaw isKindOfClass:[NSDictionary class]]) {
                    result = (NSDictionary *)resultRaw;
                }
                if (!result) return;

                // Fechas reales y medios días según el desglose "days" del detalle: se repinta el calendario.
                id daysRaw = result[@"days"];
                if ([daysRaw isKindOfClass:[NSArray class]] && [(NSArray *)daysRaw count] > 0) {
                    [WorkerHolidayWS applyRealDatesFromPeriod:result toDatesVO:_workerVO];
                    [self getDuplicateDates];
                }

                // Buscar el comentario en el detalle del periodo (puede venir directo o dentro de detalle[0])
                NSString *comment = @"";
                id directComment = result[@"comments"] ?: result[@"des_comentario"];
                if ([directComment isKindOfClass:[NSString class]] && [(NSString *)directComment length] > 0) {
                    comment = (NSString *)directComment;
                } else {
                    NSArray *detalle = result[@"detalle"];
                    if ([detalle isKindOfClass:[NSArray class]] && detalle.count > 0) {
                        NSDictionary *first = detalle[0];
                        id c = first[@"comments"] ?: first[@"des_comentario"];
                        if ([c isKindOfClass:[NSString class]]) comment = (NSString *)c;
                    }
                }

                if (comment.length > 0) {
                    _commentLabel.text = comment;
                    // Recalcular alto del label para que el card se ajuste al expandir observaciones
                    CGSize maximumLabelSize = CGSizeMake(296, FLT_MAX);
                    CGSize expectedLabelSize = [_commentLabel.text sizeWithFont:_commentLabel.font constrainedToSize:maximumLabelSize lineBreakMode:_commentLabel.lineBreakMode];
                    CGRect newFrame = _commentLabel.frame;
                    newFrame.size.height = expectedLabelSize.height;
                    _commentLabel.frame = newFrame;
                    _commentNumber = newFrame.size.height;
                    [self.view setNeedsLayout];
                }
            } @catch (NSException *ignored) {}
        });
    } errorBlock:^(id error) {}];
}

-(void)setStyles {
    // Sin sombras: las sombras sobre el header se proyectaban sobre los textos del card de info
    _headerView.layer.shadowOpacity = 0;
    _infoView.layer.shadowOpacity = 0;

    _infoView.layer.cornerRadius = 5;
    _cancelButton.layer.cornerRadius = _cancelButton.frame.size.height / 2.0;
    _cancelButton.clipsToBounds = YES;
    // RF4: solo el colaborador agenda o reagenda sus vacaciones; jefe y suplente no.
    [_okButton setHidden:YES];

    // Agregar contentView al scroll (no está en el XIB como subview del scroll)
    if (_contentView.superview != _mainScroll) {
        [_mainScroll addSubview:_contentView];
    }

    // Calcular alto base del contentView UNA sola vez para no acumular en cada layout pass
    static CGFloat baseHeight = 0;
    if (baseHeight == 0) baseHeight = _contentView.frame.size.height;

    CGFloat extra = (_commentNumber > 0) ? _commentNumber : 0;
    [_contentView setFrame:CGRectMake(0, 0, self.view.frame.size.width, baseHeight + extra)];

    // Inset inferior = altura de la zona de botones (~110pt) para que el calendario
    // pueda hacer scroll completo arriba de los botones sin quedar oculto
    CGFloat buttonsAreaHeight = 110.0;
    _mainScroll.contentInset = UIEdgeInsetsMake(0, 0, buttonsAreaHeight, 0);
    [_mainScroll setContentSize:CGSizeMake(self.view.frame.size.width, _contentView.frame.size.height + 62)];

    // Sin sombra en el card de observaciones (se proyectaba sobre el texto)
    _commentView.layer.shadowOpacity = 0;
    _commentView.layer.cornerRadius = 6;
}

//ACCIONES DE BOTONES

- (IBAction)listViewAction:(id)sender {
    if (workersItems.count > 0) {
        [_workerTableView setHidden:NO];
        [_calendar setHidden:YES];
        [_listViewButton setImage:[UIImage imageNamed:@"icn_list_active"] forState:UIControlStateNormal];
        [_calendarViewButton setImage:[UIImage imageNamed:@"noun_Calendar_1585321"] forState:UIControlStateNormal];
    }
}

- (IBAction)calendarViewAction:(id)sender {
    [_workerTableView setHidden:YES];
    [_calendar setHidden:NO];
    [_listViewButton setImage:[UIImage imageNamed:@"icn_list_inactive"] forState:UIControlStateNormal];
    [_calendarViewButton setImage:[UIImage imageNamed:@"icn_calendar"] forState:UIControlStateNormal];
}

- (IBAction)backAction:(id)sender {
    [self.navigationController popViewControllerAnimated:YES];
}

- (IBAction)observationsAction:(id)sender {
    if (_observationsOn != YES) {
        _observationsOn = YES;
//        [_calendar setHidden:YES];
        if (_commentNumber < 0) {
            _commentNumber = _commentNumber * (-1);
        }
        _commentViewHeight.constant = 64 + _commentNumber;
        [_commentView setHidden:NO];
        [_observationsBuTTON setImage:[UIImage imageNamed:@"icnArrowUp"] forState:UIControlStateNormal];
    } else {
        _observationsOn = NO;
//        [_calendar setHidden:NO];
        [_commentView setHidden:YES];
        _commentViewHeight.constant = 0;
        _commentNumber = _commentNumber * (-1);
        [_observationsBuTTON setImage:[UIImage imageNamed:@"icnArrowDown"] forState:UIControlStateNormal];
    }
    [self viewDidLayoutSubviews];
}

- (IBAction)cancelAction:(id)sender {
    // RF6: el botón solo se habilita para una solicitud Pendiente que no ha iniciado (una Autorizada no se rechaza)
    [self presentViewController:[Alerts alertToCloseSessionOrCancelHolidays:@"Atención" andMessage:@"¿Quieres rechazar las vacaciones del colaborador?" setAcceptBlock:^{
        [self showCancelModal];
    } andSetCancel:^{
        [self dismissViewControllerAnimated:YES completion:nil];
    } itsCancelAction:YES] animated:YES completion:nil];
}

- (IBAction)chatButtonAction:(id)sender {
    action.delegate = self;
    [action startZendeskChat:self department:@"Solicitud vacaciones calendario dia"];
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


-(void)showCancelModal {
    CommentModalViewController *navigation = [[CommentModalViewController alloc]initWithNibName:@"CommentModalViewController" bundle:[NSBundle mainBundle]];
    navigation.modalPresentationStyle = UIModalPresentationFullScreen;
    navigation.modalPresentationStyle = UIModalPresentationCustom;
    navigation.delegate = self;
    [self presentViewController:navigation animated:YES completion:nil];
}

- (IBAction)editAction:(id)sender {
    // Solo las fechas reales del periodo (un periodo reagendado puede tener huecos, ej. 13 y 18).
    // Sin fechas reales se toma todo el rango fec_ini–fec_fin (lo que antes hacía datesArrayFull:dateFin:).
    NSMutableArray *sendArray = [NSMutableArray arrayWithArray:[WorkerHolidayWS realDaysOfPeriod:_workerVO format:@"dd-MM-yyyy"]];
    ManagerWorkerCalendarViewController *calendarNavigation = [[ManagerWorkerCalendarViewController alloc]initWithNibName:@"ManagerWorkerCalendarViewController" bundle:[NSBundle mainBundle]];
    calendarNavigation.instructionMessage = @"";
    calendarNavigation.fromEdit = YES;
    if ([_holidaysLabel.text containsString:@".5"]) {
        calendarNavigation.halfDay = YES;
    }
    // Se precargan como medio día solo los días que el periodo trae como medio día (igual que Android).
    // Sin ese dato (periodo de varios días sin desglose) el selector usa halfDay como antes.
    NSArray<NSString *> *halfDays = [WorkerHolidayWS halfDaysOfPeriod:_workerVO format:@"dd-MM-yyyy"];
    if (_workerVO.halfDayDates != nil || halfDays.count > 0) {
        calendarNavigation.halfDayDatesFromEdit = halfDays;
    }
    calendarNavigation.datesArrayfromEdit = sendArray;
    
    float numberOfDays =  _completeWorkerVO.num_decision + _completeWorkerVO.num_decisionanterior +  _completeWorkerVO.num_adicionales;
    NSString *preNumberOfDays = [NSString stringWithFormat:@"%.1f días", numberOfDays];
    
    if ([preNumberOfDays containsString:@".5"]) {
        calendarNavigation.numberOfDays = [NSString stringWithFormat:@"%.1f días", numberOfDays];
    } else {
        calendarNavigation.numberOfDays = [NSString stringWithFormat:@"%.f días", numberOfDays];
    }

    // Al reagendar el máximo son los días del periodo original (reducir sí se permite), igual que Android.
    calendarNavigation.availableDaysLimit = [_workerVO.num_dias floatValue];
    calendarNavigation.exceedDaysMessage = @"No es posible exceder los días del periodo original. Ajusta las fechas seleccionadas para continuar.";

    calendarNavigation.modalPresentationStyle = UIModalPresentationFullScreen;
    calendarNavigation.modalPresentationStyle = UIModalPresentationCustom;
    calendarNavigation.delegate = self;
    calendarNavigation.iduFolio = [NSString stringWithFormat:@"%d", _workerVO.idu_folio];
    calendarNavigation.messageSend = _messageSend;
    calendarNavigation.instructionMessage = _instructionsMessage;
    calendarNavigation.buttonName = _desConfig;

    // No se sabe el tipo de la ausencia: el calendario no pasa de la fecha límite más lejana de los tipos del
    // COLABORADOR. Si la consulta falla se abre como antes y la API rechaza con 409.
    NSString *personId = _workerNumberVO.personId ?: @"";
    NSString *assignmentId = _workerNumberVO.assignmentId ?: @"";
    NSString *legalEntityId = _workerNumberVO.legalEntityId ?: @"";
    if (personId.length == 0 || assignmentId.length == 0) {
        [self presentViewController:calendarNavigation animated:YES completion:nil];
        return;
    }
    hud = [[YBHud alloc] initWithHudType:DGActivityIndicatorAnimationTypeBallBeat andText:@"Cargando"];
    [hud showInView:self.view animated:YES];
    [WorkerHolidayWS getVacationTypesForPersonId:personId assignmentId:assignmentId legalEntityId:legalEntityId successBlock:^(id data) {
        dispatch_async(dispatch_get_main_queue(), ^{
            [hud dismiss];
            NSArray *types = [WorkerHolidayWS vacationTypesFromResponse:data];
            calendarNavigation.maxLimitDate = [WorkerHolidayWS dateFromIsoDay:[WorkerHolidayWS latestVacationLimitInTypes:types]];
            [self presentViewController:calendarNavigation animated:YES completion:nil];
        });
    } errorBlock:^(id error) {
        dispatch_async(dispatch_get_main_queue(), ^{
            [hud dismiss];
            [self presentViewController:calendarNavigation animated:YES completion:nil];
        });
    }];
}

//LLAMADO DE SERVICIO PARA RECHAZO (PATCH /vacations/action - OAS v2)

-(void)rejectMessage:(NSString *)comment {
    NSString *folioId = [NSString stringWithFormat:@"%lld", _workerVO.idu_folio];
    NSString *managerPersonId = [[NSUserDefaults standardUserDefaults] stringForKey:@"HOLIDAYS_MANAGER_PERSON_ID"] ?: @"";
    NSString *managerId = managerPersonId.length > 0 ? managerPersonId : ([[NSUserDefaults standardUserDefaults] stringForKey:@"HOLIDAYS_PERSON_ID"] ?: @"");
    NSString *employeePersonId = _workerNumberVO.personId ?: @"";
    UserVO *user = [SimplePersistance GetUserInfo];
    NSString *autorizo = user.nombre ?: @"";

    hud = [[YBHud alloc] initWithHudType:DGActivityIndicatorAnimationTypeBallBeat andText:@"Cargando"];
    [hud showInView:self.view animated:YES];

    [ManagerHolidaysWS vacationActionWithFolioId:folioId managerId:managerId employeePersonId:employeePersonId action:@"REJECT" comments:comment autorizo:autorizo successBlock:^(id data) {
        dispatch_async(dispatch_get_main_queue(), ^{
            BaseWSResponseVO *meta = [Parser tryParseData:[data objectForKey:@"meta"] toObjectOfClass:[BaseWSResponseVO class]];
            if ([meta.status isEqualToString:@"ERROR"]) {
                [hud dismiss];
                [self presentViewController:[Alerts showNewAlertWithTitle:@"Alerta" andMessage:@"No se pudo rechazar la solicitud, intente más tarde" titleButton:@"Aceptar" setAcceptBlock:nil btnCancel:NO andSetCancel:nil errorCode:nil whitFontSize:0] animated:YES completion:nil];
                return;
            }
            // Se espera a que Oracle aplique el rechazo antes de regresar a la lista (igual que Android).
            NSString *jobId = [ManagerHolidaysWS vacationActionJobIdFromResponse:data];
            [ManagerHolidaysWS waitForVacationActionJobs:(jobId ? @[jobId] : @[]) completion:^(NSString *failedMessage, BOOL timedOut) {
                [hud dismiss];
                if (failedMessage) {
                    [self presentViewController:[Alerts showNewAlertWithTitle:@"Alerta" andMessage:failedMessage titleButton:@"Aceptar" setAcceptBlock:nil btnCancel:NO andSetCancel:nil errorCode:nil whitFontSize:0] animated:YES completion:nil];
                    return;
                }
                NSString *msg = timedOut
                    ? @"Tu solicitud fue enviada y se encuentra en proceso. El cambio se reflejará en unos momentos."
                    : @"Solicitud de rechazo enviada correctamente.";
                [self presentViewController:[Alerts showNewAlertWithTitle:@"Atención" andMessage:msg titleButton:@"Aceptar" setAcceptBlock:^{
                    [self.navigationController popViewControllerAnimated:YES];
                } btnCancel:NO andSetCancel:nil errorCode:nil whitFontSize:0] animated:YES completion:nil];
            }];
        });
    } errorBlock:^(id error) {
        dispatch_async(dispatch_get_main_queue(), ^{
            [hud dismiss];
            [self presentViewController:[Alerts showNewAlertWithTitle:@"Alerta" andMessage:@"Servicio no disponible en este momento, intente más tarde" titleButton:@"Aceptar" setAcceptBlock:nil btnCancel:NO andSetCancel:nil errorCode:nil whitFontSize:0] animated:YES completion:nil];
        });
    }];
}

//LLAMADO DE SERVICIO PARA FECHAS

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
                } else {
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
                if ([optionNumber isEqualToString:@"12"] || [optionNumber isEqualToString:@"9"]) {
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
                    alertPrint.messageLabel.font = [font fontWithSize:19];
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

-(void)backNavigation {
    UserVO *user = [SimplePersistance GetUserInfo];
    if(user.beneficiosDesdeMenu) {
        LogOutHelper *navigation = [[LogOutHelper alloc] init];
        [navigation backNavigationForMenu:self.navigationController];
    } else {
        [self.navigationController popViewControllerAnimated:YES];
    }
}

-(NSMutableArray*)datesArrayFull:(NSString*)dateIni dateFin:(NSString*)dateFin {

    // Normalizar los formatos posibles (con o sin nombre del día, ISO o dd-MM-yyyy).
    NSString *stringIni = [self extractDDMMYYYYFrom:dateIni];
    NSString *stringFin = [self extractDDMMYYYYFrom:dateFin];
    NSArray *datesComponentsIniComp = [stringIni componentsSeparatedByString:@"-"];
    NSArray *datesComponentsFinComp = [stringFin componentsSeparatedByString:@"-"];
    if (datesComponentsIniComp.count != 3 || datesComponentsFinComp.count != 3) {
        return [NSMutableArray array];
    }
    NSString *yearIni  = [Utils cleanCharacters:datesComponentsIniComp[2]];
    NSString *monthIni = [Utils cleanCharacters:datesComponentsIniComp[1]];
    NSString *dayIni   = [Utils cleanCharacters:datesComponentsIniComp[0]];

    NSString *yearFin  = [Utils cleanCharacters:datesComponentsFinComp[2]];
    NSString *monthFin = [Utils cleanCharacters:datesComponentsFinComp[1]];
    NSString *dayFin   = [Utils cleanCharacters:datesComponentsFinComp[0]];
    
    NSMutableArray *datesToSend = [[NSMutableArray alloc] init];
    
    NSString *dateIniCheck = [NSString stringWithFormat:@"%@-%@-%@", dayIni, monthIni, yearIni];
    NSString *dateFinCheck = [NSString stringWithFormat:@"%@-%@-%@", dayFin, monthFin, yearFin];
     
    NSDateFormatter *f = [[NSDateFormatter alloc] init];
    [f setDateFormat:@"dd-MM-yyyy"];
    NSDate *startDate = [f dateFromString:dateIniCheck];
    NSDate *endDate = [f dateFromString:dateFinCheck];

    NSMutableArray *dates = [@[startDate] mutableCopy];

    NSCalendar *gregorianCalendar = [[NSCalendar alloc] initWithCalendarIdentifier:NSCalendarIdentifierGregorian];
    NSDateComponents *components = [gregorianCalendar components:NSCalendarUnitDay
                                                         fromDate:startDate
                                                           toDate:endDate
                                                          options:0];

     for (int i = 1; i < components.day; ++i) {
         NSDateComponents *newComponents = [NSDateComponents new];
         newComponents.day = i;

         NSDate *date = [gregorianCalendar dateByAddingComponents:newComponents
                                                           toDate:startDate
                                                          options:0];
         [dates addObject:date];
         
     }

     [dates addObject:endDate];
     
     for (int i = 0; i < dates.count; ++i) {
         [f setDateFormat:@"dd-MM-yyyy"];
         NSString* finalDateString = [f stringFromDate:dates[i]];
         [datesToSend addObject: finalDateString];
     }
    
    NSDateFormatter *dateFormatter = [NSDateFormatter new];
    dateFormatter.dateFormat = @"dd-MM-yyyy";
    NSArray *sortedArray = [datesToSend sortedArrayUsingComparator:^(NSString *string1, NSString *string2) {
        NSDate *date1 = [dateFormatter dateFromString:string1];
        NSDate *date2 = [dateFormatter dateFromString:string2];

        return [date1 compare:date2];
    }];
    
    [datesToSend removeAllObjects];
    datesToSend = [NSMutableArray arrayWithArray:sortedArray];
    
    return datesToSend;
}

- (void)selectedDates:(NSMutableDictionary *)dates {
    calendarData = dates;
    dispatch_after(dispatch_time(DISPATCH_TIME_NOW, (int64_t)(0.5 * NSEC_PER_SEC)), dispatch_get_main_queue(), ^{
        CommentModalViewController *navigation = [[CommentModalViewController alloc]initWithNibName:@"CommentModalViewController" bundle:[NSBundle mainBundle]];
        navigation.modalPresentationStyle = UIModalPresentationFullScreen;
        navigation.modalPresentationStyle = UIModalPresentationCustom;
        navigation.delegate = self;
        navigation.fromEdit = YES;
        navigation.type = @"1";
        [self presentViewController:navigation animated:YES completion:nil];
    });
}

-(void)calendarAutorization:(NSString *)comment {
    hud = [[YBHud alloc] initWithHudType:DGActivityIndicatorAnimationTypeBallBeat andText:@"Cargando"];
    [hud showInView:self.view animated:YES];

    long long absenceId = _workerVO.idu_folio;
    NSString *workerPersonId = _workerNumberVO.personId ?: @"";

    // Expandir periodos legacy a días individuales con formato OAS v2 (igual que el flujo de crear)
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
                entry = @{@"date": dateStr, @"duration": @(0.5), @"tipo": @"v", @"turno": @"Vespertino", @"nsdate": cursor};
            } else {
                entry = @{@"date": dateStr, @"duration": @(1.0), @"tipo": @"c", @"turno": @"Completo", @"nsdate": cursor};
            }
            [combined addObject:entry];
            cursor = [cal dateByAddingUnit:NSCalendarUnitDay value:1 toDate:cursor options:0];
        }
    }

    if (combined.count == 0 || absenceId <= 0 || workerPersonId.length == 0) {
        [hud dismiss];
        [self presentViewController:[Alerts showNewAlertWithTitle:@"Atención" andMessage:@"No se pudo procesar la edición del periodo" titleButton:@"Aceptar" setAcceptBlock:nil btnCancel:NO andSetCancel:nil errorCode:nil whitFontSize:0] animated:YES completion:nil];
        return;
    }

    // Validación: al reagendar el máximo son los días del periodo original (reducir sí se permite).
    float originalPeriodDays = [_workerVO.num_dias floatValue];
    float requestedDays = 0;
    for (NSDictionary *item in combined) {
        requestedDays += [item[@"duration"] floatValue];
    }
    if (requestedDays > originalPeriodDays) {
        [hud dismiss];
        [self presentViewController:[Alerts showNewAlertWithTitle:@"Atención" andMessage:@"No es posible exceder los días del periodo original. Ajusta las fechas seleccionadas para continuar." titleButton:@"Aceptar" setAcceptBlock:nil btnCancel:NO andSetCancel:nil errorCode:nil whitFontSize:0] animated:YES completion:nil];
        return;
    }

    // Ordenar por fecha
    [combined sortUsingComparator:^NSComparisonResult(NSDictionary *a, NSDictionary *b) {
        return [(NSDate *)a[@"nsdate"] compare:(NSDate *)b[@"nsdate"]];
    }];
    NSMutableArray *dates = [NSMutableArray array];
    for (NSDictionary *item in combined) {
        [dates addObject:@{@"date": item[@"date"], @"duration": item[@"duration"],
                           @"tipo": item[@"tipo"], @"turno": item[@"turno"]}];
    }

    [self sendEditVacationWithDates:dates absenceId:absenceId personId:workerPersonId comment:comment];
}

// Un solo PATCH /vacations con TODAS las fechas seleccionadas (igual que Android): la API reemplaza las fechas
// de la ausencia y acepta días no consecutivos. Antes se mandaba el primer grupo por PATCH y los demás como
// POST nuevos sin tipo, y se perdían días del periodo original.
- (void)sendEditVacationWithDates:(NSArray *)dates absenceId:(long long)absenceId personId:(NSString *)personId comment:(NSString *)comment {
    ResponseBlock successHandler = ^(id data) {
        BaseWSResponseVO *meta = [Parser tryParseData:[data objectForKey:@"meta"] toObjectOfClass:[BaseWSResponseVO class]];
        dispatch_async(dispatch_get_main_queue(), ^{
            [hud dismiss];
            if ([meta.status isEqualToString:@"ERROR"]) {
                NSString *apiMsg = [Utils extractVacationsErrorMessage:data];
                NSString *errMsg = (apiMsg.length > 0) ? apiMsg : @"No se pudo actualizar el periodo, intente más tarde";
                [self presentViewController:[Alerts showNewAlertWithTitle:@"Alerta" andMessage:errMsg titleButton:@"Aceptar" setAcceptBlock:nil btnCancel:NO andSetCancel:nil errorCode:nil whitFontSize:0] animated:YES completion:nil];
                return;
            }
            [self presentViewController:[Alerts showNewAlertWithTitle:@"Atención" andMessage:@"Solicitud de vacaciones actualizada correctamente" titleButton:@"Aceptar" setAcceptBlock:^{
                [self.navigationController popViewControllerAnimated:YES];
            } btnCancel:NO andSetCancel:nil errorCode:nil whitFontSize:0] animated:YES completion:nil];
        });
    };

    ResponseBlock errorHandler = ^(id error) {
        dispatch_async(dispatch_get_main_queue(), ^{
            [hud dismiss];
            // 409: fechas después de la fecha límite del tipo; se muestra la descripción de la API.
            NSString *apiMsg = [Utils extractVacationsErrorMessage:error];
            NSString *errMsg = (apiMsg.length > 0) ? apiMsg : @"Servicio no disponible en este momento, intente más tarde";
            [self presentViewController:[Alerts showNewAlertWithTitle:@"Alerta" andMessage:errMsg titleButton:@"Aceptar" setAcceptBlock:nil btnCancel:NO andSetCancel:nil errorCode:nil whitFontSize:0] animated:YES completion:nil];
        });
    };

    // Identidad del gerente (en suplencia, el gerente suplido) para que Oracle autorice en automático.
    NSString *managerPersonId = [[NSUserDefaults standardUserDefaults] stringForKey:@"HOLIDAYS_MANAGER_PERSON_ID"] ?: @"";
    NSString *managerId = managerPersonId.length > 0 ? managerPersonId : ([[NSUserDefaults standardUserDefaults] stringForKey:@"HOLIDAYS_PERSON_ID"] ?: @"");
    NSString *managerName = [Colaborador sharedInstance].nombrecolaborador ?: @"";
    [WorkerHolidayWS editVacationWithAbsenceId:absenceId personId:personId dates:dates comments:comment
                                     managerId:managerId managerName:managerName createdBy:@"MANAGER"
                                  successBlock:successHandler errorBlock:errorHandler];
}

#pragma mark - Calendar
//DELEGADO DE FECHAS PARA SERVICIO

-(void)setCalendarInfo {
    NSLocale *locale = [[NSLocale alloc] initWithLocaleIdentifier:@"es_MX"];
    [_calendar setLocale:locale];
    _calendar.dataSource = self;
    _calendar.delegate = self;
    _calendar.layer.cornerRadius = 5;
    _calendar.today = nil;
    _calendar.placeholderType = FSCalendarPlaceholderTypeNone;
    _calendar.appearance.headerTitleColor = [UIColor clearColor];
    _calendar.clipsToBounds = YES;
    [_calendar reloadData];
}

// Extrae la fecha en formato dd-MM-yyyy sin importar el formato de entrada:
//  - "Lunes 25-07-2026" (gerente) → "25-07-2026"
//  - "25-07-2026"       (colaborador)  → "25-07-2026"
//  - "2026-07-25"       (ISO)           → "25-07-2026"
- (NSString *)extractDDMMYYYYFrom:(NSString *)raw {
    NSString *value = [NSString stringWithFormat:@"%@", raw ?: @""];
    NSArray *spaceParts = [value componentsSeparatedByString:@" "];
    NSString *datePart = spaceParts.count > 1 ? spaceParts[1] : spaceParts.firstObject;
    if (datePart.length == 0) return @"";
    NSArray *parts = [datePart componentsSeparatedByString:@"-"];
    if (parts.count != 3) return datePart;
    NSString *a = parts[0], *b = parts[1], *c = parts[2];
    // ISO yyyy-MM-dd → dd-MM-yyyy
    if (a.length == 4 && c.length == 2) {
        return [NSString stringWithFormat:@"%@-%@-%@", c, b, a];
    }
    return datePart; // ya está en dd-MM-yyyy
}

- (NSDate *)minimumDateForCalendar:(FSCalendar *)calendar {
    _dateFormatter1.dateFormat = @"dd-MM-yyyy";
    NSString *stringIni = [self extractDDMMYYYYFrom:_workerVO.fec_ini];
    return [self.dateFormatter1 dateFromString:stringIni];
}

- (NSDate *)maximumDateForCalendar:(FSCalendar *)calendar {
    _dateFormatter1.dateFormat = @"dd-MM-yyyy";
    NSString *stringIni = [self extractDDMMYYYYFrom:_workerVO.fec_fin];
    return [self.dateFormatter1 dateFromString:stringIni];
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
    
    if ([halfDatesArray containsObject:futureString] && [datesArray containsObject:futureString]) {
        // Medio día: sin relleno, solo borde (ver borderDefaultColorForDate)
        [formatter setDateFormat:@"MMMM"];
        NSString *monthName = [formatter stringFromDate:date];
        _monthLabel.text = [monthName capitalizedString];
        return nil;
    } else if ([_duplicateItemsAll containsObject:futureString] && [datesArray containsObject:futureString]) {
        [formatter setDateFormat:@"MMMM"];
        NSString *monthName = [formatter stringFromDate:date];
        _monthLabel.text = [monthName capitalizedString];
        return [UIColor colorWithRed:(255/255.f) green:(130/255.f) blue:(86/255.f) alpha:1.0];
    } else if ([datesArray containsObject:futureString]) {
        [formatter setDateFormat:@"MMMM"];
        NSString *monthName = [formatter stringFromDate:date];
        _monthLabel.text = [monthName capitalizedString];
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
    } else if ([_duplicateItemsAll containsObject:futureString]) {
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
    
    if ([datesArray containsObject:futureString]) {
        return [UIColor colorNamed:@"Text_blanco"];
    } else {
        return [UIColor colorNamed:@"Text_blanco"];
    }
}

- (BOOL)calendar:(FSCalendar *)calendar shouldSelectDate:(NSDate *)date atMonthPosition:(FSCalendarMonthPosition)monthPosition {
    return NO;
}

-(void)getDuplicateDates {
    int day = 0;
    // Normalizar formatos (gerente: "Lunes 25-07-2026"; colaborador: "25-07-2026" o ISO).
    NSString *stringIni = [self extractDDMMYYYYFrom:_workerVO.fec_ini];
    NSString *stringFin = [self extractDDMMYYYYFrom:_workerVO.fec_fin];
    NSArray *datesComponentsIniComp = [stringIni componentsSeparatedByString:@"-"];
    NSArray *datesComponentsFinComp = [stringFin componentsSeparatedByString:@"-"];
    if (datesComponentsIniComp.count != 3 || datesComponentsFinComp.count != 3) return;
    NSString *yearIni = [Utils cleanCharacters:datesComponentsIniComp[2]];
    NSString *monthIni = [Utils cleanCharacters:datesComponentsIniComp[1]];
    NSString *dayIni = [Utils cleanCharacters:datesComponentsIniComp[0]];
    NSString *totalIni = [NSString stringWithFormat:@"%@%@%@", yearIni, monthIni, dayIni];
    int dateTotalIni = [totalIni intValue];
    NSString *fecIni = [NSString stringWithFormat:@"%@-%@-%@", dayIni, monthIni, yearIni];

    _yearLabel.text = yearIni;

    NSString *yearFin = [Utils cleanCharacters:datesComponentsFinComp[2]];
    NSString *monthFin = [Utils cleanCharacters:datesComponentsFinComp[1]];
    NSString *dayFin = [Utils cleanCharacters:datesComponentsFinComp[0]];
    NSString *totalFin = [NSString stringWithFormat:@"%@%@%@", yearFin, monthFin, dayFin];
    int dateTotalFin = [totalFin intValue];
    NSString *fecFin = [NSString stringWithFormat:@"%@-%@-%@", dayFin, monthFin, yearFin];
    
    // Solo se pintan las fechas reales del periodo (un periodo reagendado puede tener huecos, ej. 13 y 18)
    // y los medios días van solo con borde. Sin fechas reales se pinta todo el rango, incluido el último día.
    datesArray = [NSMutableArray arrayWithArray:[WorkerHolidayWS realDaysOfPeriod:_workerVO format:@"dd-MM-yyyy"]];
    halfDatesArray = [NSMutableArray arrayWithArray:[WorkerHolidayWS halfDaysOfPeriod:_workerVO format:@"dd-MM-yyyy"]];
    
    NSDate *now = [NSDate date];
    NSDateFormatter *formatterCheck = [[NSDateFormatter alloc] init];
    formatterCheck.locale = [NSLocale localeWithLocaleIdentifier:@"es"];
    [formatterCheck setDateFormat:@"yyyy"];
    NSString *yearCheck = [formatterCheck stringFromDate:now];
    [formatterCheck setDateFormat:@"dd"];
    NSString *dayCheck = [formatterCheck stringFromDate:now];
    
    [formatterCheck setDateFormat:@"MM"];
    NSString *monthNumberCheck = [NSString stringWithFormat:@"%@", [formatterCheck stringFromDate:now]];
    //    NSString *idInOut = [NSString stringWithFormat:@"%d", _idDay];
    //    if ([idInOut isEqualToString:@"0"]) {
    NSString *futureString = [NSString stringWithFormat:@"%@%@%@", yearCheck, monthNumberCheck, dayCheck];
    int currentDayValue = [futureString intValue];
    
    NSDate *currentYear=[[NSDate alloc]init];
    currentYear=[NSDate date];
    NSDateFormatter *formatter1 = [[NSDateFormatter alloc] init];
    [formatter1 setDateFormat:@"yyyy"];
    NSString *currentYearString = [formatter1 stringFromDate:currentYear];
    
    //Get first date of current year
    NSString *firstDateString=[NSString stringWithFormat:@"%@0101",currentYearString];
    int firstYearValue = [firstDateString intValue];
    
    if (dateTotalIni < firstYearValue) {
        [_cancelButton setUserInteractionEnabled:NO];
        [_cancelButton setBackgroundColor:[UIColor colorWithRed:(155/255.f) green:(155/255.f) blue:(155/255.f) alpha:1]];
        NSMutableAttributedString *attributedString = [[NSMutableAttributedString alloc] initWithAttributedString:[_cancelButton attributedTitleForState:UIControlStateNormal]];
        
        [attributedString replaceCharactersInRange:NSMakeRange(0, attributedString.length) withString:@"Rechazar\nvacaciones"];
        
        [_cancelButton setAttributedTitle:attributedString forState:UIControlStateNormal];
    } else if (dateTotalFin < currentDayValue) {
        [_cancelButton setUserInteractionEnabled:NO];
        [_cancelButton setBackgroundColor:[UIColor colorWithRed:(155/255.f) green:(155/255.f) blue:(155/255.f) alpha:1]];
        NSMutableAttributedString *attributedString = [[NSMutableAttributedString alloc] initWithAttributedString:[_cancelButton attributedTitleForState:UIControlStateNormal]];
        
        [attributedString replaceCharactersInRange:NSMakeRange(0, attributedString.length) withString:@"Cancelar\nvacaciones"];
        
        [_cancelButton setAttributedTitle:attributedString forState:UIControlStateNormal];
    } else {
        int dateCheck = [futureString intValue];
        if (dateCheck >= dateTotalIni) {
            // Ya empezó o empieza hoy: no se puede reagendar ni cancelar/rechazar (Oracle tampoco lo permite).
            NSMutableAttributedString *attributedString = [[NSMutableAttributedString alloc] initWithAttributedString:[_cancelButton attributedTitleForState:UIControlStateNormal]];

            [attributedString replaceCharactersInRange:NSMakeRange(0, attributedString.length) withString:@"Cancelar\nvacaciones"];

            [_cancelButton setAttributedTitle:attributedString forState:UIControlStateNormal];
            [_cancelButton setUserInteractionEnabled:NO];
            [_cancelButton setBackgroundColor:[UIColor colorWithRed:(155/255.f) green:(155/255.f) blue:(155/255.f) alpha:1]];
        } else {
            NSMutableAttributedString *attributedString = [[NSMutableAttributedString alloc] initWithAttributedString:[_cancelButton attributedTitleForState:UIControlStateNormal]];

            [attributedString replaceCharactersInRange:NSMakeRange(0, attributedString.length) withString:@"Rechazar\nvacaciones"];

            [_cancelButton setAttributedTitle:attributedString forState:UIControlStateNormal];
            // Una vacación autorizada no se puede rechazar/cancelar, pero sí reagendar si no ha empezado.
            NSString *status = [_workerVO.nom_estatus lowercaseString] ?: @"";
            BOOL isPending = [status containsString:@"pendiente"] || [status containsString:@"por autorizar"];
            if (_workerVO.idu_estatus == 2 || (!isPending && [status containsString:@"autorizad"])) {
                [_cancelButton setUserInteractionEnabled:NO];
                [_cancelButton setBackgroundColor:[UIColor colorWithRed:(155/255.f) green:(155/255.f) blue:(155/255.f) alpha:1]];
            }
        }
        
        [_calendar reloadData];
    }
}

-(void)changeMonthName {
    FSCalendarCollectionView *collection = _calendar.calendarHeaderView.collectionView;
    NSArray *check = [collection visibleCells];
    for(int i=0;i<check.count;i++) {
        FSCalendarHeaderCell * cell = [check objectAtIndex:i];
        cell.titleLabel.text = [cell.titleLabel.text capitalizedString];
    }
}

//DELEGADOS DE TABLEVIEW

- (NSInteger)tableView:(nonnull UITableView *)tableView numberOfRowsInSection:(NSInteger)section {
    return 1;
}

-(NSInteger)numberOfSectionsInTableView:(UITableView *)tableView {
    return workersItems.count;
}

-(CGFloat)tableView:(UITableView *)tableView heightForRowAtIndexPath:(NSIndexPath *)indexPath {
    return 63;
}

-(UIView*)tableView:(UITableView *)tableView viewForHeaderInSection:(NSInteger)section {
    UIView *viewHeader = [[UIView alloc]initWithFrame:CGRectMake(0, 0, _workerTableView.frame.size.width, 1.0)];
    
    viewHeader.backgroundColor = [UIColor clearColor];
    
    return viewHeader;
}

-(CGFloat)tableView:(UITableView *)tableView heightForHeaderInSection:(NSInteger)section {
    return 10.0;
}

-(UITableViewCell *)tableView:(UITableView *)tableView cellForRowAtIndexPath:(NSIndexPath *)indexPath {
    return [self getCellForTableView:indexPath.section withTableView:tableView];
}

//Configuracion de la celda
-(UITableViewCell *)getCellForTableView:(NSInteger)position withTableView:(UITableView *)tableView {
    [tableView registerNib:[UINib nibWithNibName:@"WorkersListTableViewCell" bundle:[NSBundle mainBundle]] forCellReuseIdentifier:CELL_LIST_ID];
    WorkersListTableViewCell *listCell = [tableView dequeueReusableCellWithIdentifier:CELL_LIST_ID];
    if(!listCell){
        listCell = [[WorkersListTableViewCell alloc]initWithStyle:UITableViewCellStyleDefault reuseIdentifier:CELL_LIST_ID];
    }
    listCell.selectionStyle = UITableViewCellSelectionStyleNone;
    ManagerHolidayVO *holidayVO = workersItems[position];
    listCell.workersNameLabel.text = [holidayVO.nom_empmarca capitalizedString];
    
    NSURL *url = [NSURL URLWithString:holidayVO.fotoperfil];
      
    BOOL imageInCache = [[SDImageCache sharedImageCache] diskImageDataExistsWithKey:holidayVO.fotoperfil];

    if (imageInCache) {
        // La imagen está en la caché, cargarla desde allí
        [listCell.workersProfileImage sd_setImageWithURL:url placeholderImage:[UIImage imageNamed:@"ic_profile"]];
        [listCell.workersProfileImage sd_setImageWithURL:url placeholderImage:[UIImage imageNamed:@"ic_profile"]];
        
    } else {
        [manager downloadImageWithURL:url  completed:^(UIImage *image, NSData *data, NSError *error, BOOL finished) {
             if (image) {
                 NSLog(@"finish... loading image %@",url.absoluteString);
                 [[SDImageCache sharedImageCache] storeImage:image forKey:url.absoluteString completion:nil];
                 [listCell.workersProfileImage setImage:image];               
             } else {
                 NSLog(@"%@ : flowing-Url:- %@", error, url.absoluteString);
             }
        }];
    }
    
    listCell.selectionStyle = UITableViewCellSelectionStyleNone;
    //listCell.layer.shadowColor = [UIColor colorWithRed:0.0f / 255.0f green:70.0f / 255.0f blue:149.0f / 255.0f alpha:0.50f].CGColor;
    listCell.layer.shadowOffset = CGSizeMake(0, 4);
    listCell.layer.shadowRadius = 3.0;
    listCell.layer.shadowOpacity = 0.5;
    listCell.layer.cornerRadius = 6;
    
    return listCell;
}

@end
