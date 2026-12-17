//
//  ManagerWorkerSpliceViewController.m
//  KokoTemplate
//
//  Created by Sergio on 7/15/19.
//  Copyright © 2019 Kokonut. All rights reserved.
//

#import "ManagerWorkerSpliceViewController.h"

#import "ManagerHolidaysWS.h"
#import "WorkerHolidayWS.h"
#import "ManagerHolidayVO.h"
#import "WorkerHolidayVO.h"
#import "HolidayBonusVO.h"
#import "WorkerHolidayDatesVO.h"
#import "WorkersListTableViewCell.h"
#import "MonthSelectCalendarViewController.h"
#import <SDWebImage/SDWebImageDownloader.h>
#import <SDWebImage/SDImageCache.h>
#import <objc/runtime.h>
#define CELL_LIST_ID @"WorkerListCell"

@interface ManagerWorkerSpliceViewController () <FSCalendarDataSource,FSCalendarDelegate,FSCalendarDelegateAppearance, PushNavigationDelegate> {
    YBHud *hud;
    NSMutableArray*datesItems;
    NSMutableArray*datesArray;
    NSMutableArray*duplicateDatesArray;
    NSMutableArray*halfDatesArray;
    NSMutableArray*listItems;
    NSMutableArray*allUsersData;
    DeskChatViewController *action;
    AppDelegate *appDel;
    
    SDWebImageDownloader *manager;
}

@property (weak, nonatomic) IBOutlet UIView *headerView;

@property (weak, nonatomic) IBOutlet UIImageView *profileImage;
@property (weak, nonatomic) IBOutlet UILabel *workerName;

@property (weak, nonatomic) IBOutlet FSCalendar *calendarView;
@property (strong, nonatomic) NSDateFormatter *dateFormatter1;
@property (weak, nonatomic) IBOutlet UITableView *workerTableView;
@property (weak, nonatomic) IBOutlet UIButton *calendarButton;
@property (weak, nonatomic) IBOutlet UIButton *listButton;
@property (weak, nonatomic) IBOutlet UILabel *spliceLabel;

@property (weak, nonatomic) IBOutlet UILabel *monthListLabel;
@property (weak, nonatomic) IBOutlet UILabel *yearListLabel;
@property (weak, nonatomic) IBOutlet UIScrollView *scrollMain;
@property (strong, nonatomic) IBOutlet UIView *infoViewMain;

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

@property (weak, nonatomic) IBOutlet NSLayoutConstraint *daysPendingHeight;
@property (weak, nonatomic) IBOutlet NSLayoutConstraint *daysPendingTextHeight;
@property (weak, nonatomic) IBOutlet NSLayoutConstraint *daysPendingTextTopConstraint;
@property (weak, nonatomic) IBOutlet NSLayoutConstraint *daysPendingTopConstraint;
@property (weak, nonatomic) IBOutlet UIView *dataView;
@property (weak, nonatomic) IBOutlet NSLayoutConstraint *dataViewHeight;
@property (nonatomic) BOOL checkInfoView;
@property (nonatomic) BOOL hasDirectivoDays;
@property (strong, nonatomic) NSLayoutConstraint *dateTopToDirectivoConstraint;
@property (strong, nonatomic) NSLayoutConstraint *dateTopToTotalConstraint;

@property (strong, nonatomic) NSString *monthToPassNumber;
@property (strong, nonatomic) NSString *yearToPassNumber;
@property (weak, nonatomic) IBOutlet UIButton *chatButton;
@property (weak, nonatomic) IBOutlet UIImageView *notificationBadgeZendesk;
@property (strong, nonatomic) UILabel *directivoTextLabel;
@property (strong, nonatomic) UILabel *directivoDaysLabel;

@end

@implementation ManagerWorkerSpliceViewController

//VISTA DE FECHAS CON EMPALMES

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
    [_calendarView setHidden:YES];
    hud = [[YBHud alloc] initWithHudType:DGActivityIndicatorAnimationTypeBallBeat andText:@"Cargando"];
    [hud showInView:self.view animated:YES];
    datesItems = [[NSMutableArray alloc] init];
    listItems = [[NSMutableArray alloc] init];
    allUsersData = [[NSMutableArray alloc] init];
    _monthToPassNumber = [[NSString alloc] init];
    _yearToPassNumber = [[NSString alloc] init];
    _workerTableView.delegate = self;
    _workerTableView.dataSource = self;
    _workerTableView.tableFooterView = [[UIView alloc] init];
    _workerTableView.estimatedRowHeight = 90;
    _workerTableView.rowHeight = UITableViewAutomaticDimension;
    _workerTableView.sectionHeaderHeight = 10;
    _workerTableView.sectionFooterHeight = 0;
    if (@available(iOS 15.0, *)) {
        _workerTableView.sectionHeaderTopPadding = 0;
    }
    _workerName.text = [_workerVO.nom_empleado capitalizedString];
    NSArray *dates = [_datesString componentsSeparatedByString:@";"];
    NSString *dateIni = dates[0];
    dateIni = [dateIni stringByReplacingOccurrencesOfString:@";" withString:@""];
    NSString *dateFin = dates[1];
    dateFin = [dateFin stringByReplacingOccurrencesOfString:@";" withString:@""];
    NSString *numDays = dates[2];
    numDays = [numDays stringByReplacingOccurrencesOfString:@";" withString:@""];
    float preNumDias = [numDays floatValue];
    if ([numDays containsString:@".5"]) {
        numDays = [NSString stringWithFormat:@"%.1f días", preNumDias];
    } else {
        numDays = [NSString stringWithFormat:@"%.f días", preNumDias];
    }
    UIFont *fontMedium = _holidaysAutorizationDaysLabel.font;
    _calendarView.appearance.weekdayFont = [fontMedium fontWithSize:12];
    _calendarView.appearance.titleFont = [fontMedium fontWithSize:12];
    _calendarView.firstWeekday = 2;
    _dateFormatter1 = [[NSDateFormatter alloc] init];
    [_profileImage setImage:[UIImage imageNamed:@"ic_profile"]];
    NSString *workerPersonId = _workerVO.personId ?: @"";
    if (workerPersonId.length > 0) {
        EmployeePhotoCache *cache = [EmployeePhotoCache sharedCache];
        if (_workerVO.fotoperfil.length > 0) {
            [cache storeBase64:_workerVO.fotoperfil forPersonId:workerPersonId];
        }
        UIImage *cached = [cache cachedImageForPersonId:workerPersonId];
        if (cached) {
            [_profileImage setImage:cached];
        } else {
            __weak typeof(self) weakSelf = self;
            [cache imageForPersonId:workerPersonId completion:^(UIImage * _Nullable image) {
                if (!image) return;
                typeof(self) strongSelf = weakSelf;
                if (!strongSelf) return;
                if (![strongSelf->_workerVO.personId isEqualToString:workerPersonId]) return;
                [strongSelf->_profileImage setImage:image];
            }];
        }
    }
    
    
    _calendarView.layer.cornerRadius = 5;
    if (_marcaOn == YES) {
        [_spliceLabel setHidden:NO];
    }
    [self connected];
    _dataViewHeight.constant = 102;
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

    [self setInfoView];
}

-(void)viewDidLayoutSubviews {
    [super viewDidLayoutSubviews];
    [self setStyles];
}

//ACCIONES DE BOTONES

- (IBAction)listAction:(id)sender {
    [_calendarView setHidden:YES];
    [_workerTableView setHidden:NO];
    [_monthListLabel setHidden:NO];
    [_yearListLabel setHidden:NO];
    [_listButton setImage:[UIImage imageNamed:@"icn_list_active"] forState:UIControlStateNormal];
    [_calendarButton setImage:[UIImage imageNamed:@"noun_Calendar_1585321"] forState:UIControlStateNormal];
}

- (IBAction)calendarAction:(id)sender {
    [_calendarView setHidden:NO];
    [_workerTableView setHidden:YES];
    [_listButton setImage:[UIImage imageNamed:@"icn_list_inactive"] forState:UIControlStateNormal];
    [_calendarButton setImage:[UIImage imageNamed:@"icn_calendar"] forState:UIControlStateNormal];
}

- (IBAction)chatButtonAction:(id)sender {
    action.delegate = self;
    [action startZendeskChat:self department:@"Solicitud vacaciones calendario solicitud"];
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

-(void)setStyles {
   // _headerView.layer.shadowColor = [UIColor colorWithRed:0.0f / 255.0f green:32.0f / 255.0f blue:56.0f / 255.0f alpha:0.60f].CGColor;
    _headerView.layer.shadowOffset = CGSizeMake(1, 2);
    _headerView.layer.shadowOpacity = 0.5;
    _headerView.layer.shadowRadius = 5;
    
   // _dataView.layer.shadowColor = [UIColor colorWithRed:0.0f / 255.0f green:32.0f / 255.0f blue:56.0f / 255.0f alpha:0.60f].CGColor;
    _dataView.layer.shadowOffset = CGSizeMake(1, 2);
    _dataView.layer.shadowOpacity = 1;
    _dataView.layer.shadowRadius = 5;
    
    _dataView.layer.cornerRadius = 5;
    _profileImage.clipsToBounds = YES;
    _profileImage.layer.cornerRadius = _profileImage.frame.size.width/2;
    
    [_scrollMain addSubview:_infoViewMain];
    [_infoViewMain setFrame:CGRectMake(0, 0, self.view.frame.size.width, _infoViewMain.frame.size.height)];
    [_scrollMain setContentSize:CGSizeMake(self.view.frame.size.width, _infoViewMain.frame.size.height)];
}

- (IBAction)backAction:(id)sender {
    [self.navigationController popViewControllerAnimated:YES];
}

- (IBAction)openHolidaysAction:(id)sender {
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
        if (_dateDaysLabel.text.length > 0) {
            [_dateDaysLabel setHidden:NO];
        }
        _dataViewHeight.constant = [self expandedInfoHeight];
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
        [_directivoTextLabel setHidden:YES];
        [_directivoDaysLabel setHidden:YES];
        [_dateLabel setHidden:YES];
        [_dateDaysLabel setHidden:YES];
        _dataViewHeight.constant = [self collapsedInfoHeight];
        [_numberOfDaysButton setImage:[UIImage imageNamed:@"icnArrowDown"] forState:UIControlStateNormal];
        
        _checkInfoView = NO;
    }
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

// Convierte "YYYY-MM-DD" o el formato legacy "Mon DD-MM-YYYY" a "YYYYMMDD" (igual que Android getDateFormatToHolidaysInverse)
- (NSString *)compactDateFromString:(NSString *)dateStr {
    NSArray *spaceParts = [dateStr componentsSeparatedByString:@" "];
    NSString *datePart = spaceParts.count > 1 ? spaceParts[1] : spaceParts[0];
    datePart = [datePart componentsSeparatedByString:@"T"][0];
    datePart = [datePart stringByTrimmingCharactersInSet:[NSCharacterSet whitespaceCharacterSet]];
    NSArray *parts = [datePart componentsSeparatedByString:@"-"];
    if (parts.count < 3) return datePart;
    if ([parts[0] length] == 4) {
        return [NSString stringWithFormat:@"%@%@%@", parts[0], parts[1], parts[2]];
    }
    return [NSString stringWithFormat:@"%@%@%@", parts[2], parts[1], parts[0]];
}

//LLAMADO AL SERVICIO
-(void)startService {
    NSString *personId = _workerVO.personId ?: @"";
    NSString *assignmentId = _workerVO.assignmentId ?: @"";
    NSString *legalEntityId = _workerVO.legalEntityId ?: @"";
    NSString *managerPersonId = [[NSUserDefaults standardUserDefaults] stringForKey:@"HOLIDAYS_MANAGER_PERSON_ID"] ?: @"";
    NSString *managerId = managerPersonId.length > 0 ? managerPersonId : ([[NSUserDefaults standardUserDefaults] stringForKey:@"HOLIDAYS_PERSON_ID"] ?: @"");

    [ManagerHolidaysWS getHolidayDetailsForManagerWithAbsenceId:_iduFolio personId:personId assignmentId:assignmentId legalEntityId:legalEntityId managerId:managerId successBlock:^(id data) {
        dispatch_async(dispatch_get_main_queue(), ^{
            @try {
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

                if (result) {
                    WorkerHolidayVO *updatedVO = [Parser tryParseData:result toObjectOfClass:[WorkerHolidayVO class]];
                    if (updatedVO) {
                        _infoVO = updatedVO;
                        [self setInfoView];
                    }
                }

                // Combinar detalle + empalmes (igual que Android getCombinedPeriods)
                NSMutableArray *ops = [[NSMutableArray alloc] init];
                id detalleRaw = [result objectForKey:@"detalle"];
                id empalmesRaw = [result objectForKey:@"empalmes"];
                id periodosRaw = [result objectForKey:@"periodos"];
                if ([detalleRaw isKindOfClass:[NSArray class]]) [ops addObjectsFromArray:(NSArray *)detalleRaw];
                if ([empalmesRaw isKindOfClass:[NSArray class]]) [ops addObjectsFromArray:(NSArray *)empalmesRaw];
                if (ops.count == 0 && [periodosRaw isKindOfClass:[NSArray class]]) [ops addObjectsFromArray:(NSArray *)periodosRaw];

                if (ops.count > 0) {
                    [self populateListFromPeriods:ops];
                    // El desglose "days" del detalle es del periodo consultado (_iduFolio): fechas reales y medios días.
                    id daysRaw = [result objectForKey:@"days"];
                    if ([daysRaw isKindOfClass:[NSArray class]] && [(NSArray *)daysRaw count] > 0) {
                        for (WorkerHolidayDatesVO *datesVO in datesItems) {
                            if (datesVO.idu_folio == _iduFolio) {
                                [WorkerHolidayWS applyRealDatesFromPeriod:result toDatesVO:datesVO];
                            }
                        }
                        [self getDuplicateDates];
                    }
                }

                dispatch_after(dispatch_time(DISPATCH_TIME_NOW, (int64_t)(1.0 * NSEC_PER_SEC)), dispatch_get_main_queue(), ^{
                    [_calendarView setHidden:YES];
                    [_workerTableView setHidden:NO];
                    [_monthListLabel setHidden:NO];
                    [_yearListLabel setHidden:NO];
                    [_listButton setImage:[UIImage imageNamed:@"icn_list_active"] forState:UIControlStateNormal];
                    [_calendarButton setImage:[UIImage imageNamed:@"noun_Calendar_1585321"] forState:UIControlStateNormal];
                    [hud dismiss];
                });
            } @catch (NSException *e) {
                [hud dismiss];
                [self presentViewController:[Alerts showNewAlertWithTitle:@"Alerta" andMessage:@"Servicio no disponible en este momento, intente más tarde" titleButton:@"Aceptar" setAcceptBlock:^{
                    [self backNavigation];
                } btnCancel:NO andSetCancel:nil errorCode:nil whitFontSize:0] animated:YES completion:nil];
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

-(void)managerCalendar:(NSString *)employeNumber option:(NSString *)optionNumber query:(NSString *)queryNumber managerNumber:(NSString *)managerNumber center:(NSString *)centersNumber replacementNumber:(NSString *)replacementNumber startDate:(NSString *)startDate endDate:(NSString *)endDate workerName:(NSString *)workerName monthNumber:(NSString *)monthNumber yearNumber:(NSString *)yearNumber typeRequest:(NSString *)typeRequest {
    [ManagerHolidaysWS managerCalendar:employeNumber option:optionNumber query:queryNumber managerNumber:managerNumber center:centersNumber replacementNumber:replacementNumber startDate:startDate endDate:endDate workerName:workerName monthNumber:monthNumber yearNumber:yearNumber typeRequest:(NSString *)typeRequest successBlock:^(id data) {
        BaseWSResponseVO *responseData = [Parser tryParseData:[data objectForKey:@"meta"] toObjectOfClass:[BaseWSResponseVO class]];
        if([responseData.status isEqualToString:@"ERROR"]){
            // ERROR
            NSMutableArray *result = [[data objectForKey:@"data"] objectForKey:@"response"];
            NSString *errorCode = [NSString stringWithFormat:@"%@", [result valueForKey:@"errorCode"]];
            errorCode = @"-1";
            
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
            
            WorkerHolidayVO *holidayVO = [[WorkerHolidayVO alloc] init];
            holidayVO = [Parser tryParseData:result toObjectOfClass:[WorkerHolidayVO class]];
            
            NSMutableArray *ops = [[[data objectForKey:@"data"] objectForKey:@"response"] objectForKey:@"periodos"];
            if (ops.count > 0) {
                float daysValue = 0;
                [holidayVO.periodos removeAllObjects];
                for(int i=0;i<ops.count;i++) {
                    WorkerHolidayDatesVO *datesVO = [[WorkerHolidayDatesVO alloc] init];
                    datesVO.fec_ini = [NSString stringWithFormat:@"%@", [ops[i] valueForKey:@"fec_ini"]];
                    datesVO.fec_fin = [NSString stringWithFormat:@"%@", [ops[i] valueForKey:@"fec_fin"]];
                    datesVO.color = [NSString stringWithFormat:@"%@", [ops[i] valueForKey:@"color"]];
                    datesVO.num_dias = [NSString stringWithFormat:@"%@", [ops[i] valueForKey:@"num_dias"]];
                    NSNumber *iduStatus = [ops[i] valueForKey:@"idu_estatus"];
                    datesVO.idu_estatus = [iduStatus intValue];
                    if (datesVO.idu_estatus > 0) {
//                        [_spliceLabel setHidden:NO];
                    }
                    NSNumber *iduFolio = [ops[i] valueForKey:@"idu_folio"];
                    datesVO.idu_folio = [iduFolio longLongValue];
                    datesVO.nom_estatus = [NSString stringWithFormat:@"%@", [ops[i] valueForKey:@"nom_estatus"]];
                    datesVO.num_dias = [NSString stringWithFormat:@"%@", [ops[i] valueForKey:@"num_dias"]];
                    datesVO.num_dias = [NSString stringWithFormat:@"%@", [ops[i] valueForKey:@"num_dias"]];
                    // Fechas reales y medios días del periodo (si el servicio los envía)
                    [WorkerHolidayWS applyRealDatesFromPeriod:ops[i] toDatesVO:datesVO];
                    NSNumber *iduMarca = [ops[i] valueForKey:@"idu_marca"];
                    NSMutableArray *marcaArray = [ops[i] valueForKey:@"ver_marca"];
                    if (marcaArray.count > 0 ) {
//                        [_spliceLabel setHidden:NO];
                    } else {
//                        [_spliceLabel setHidden:YES];
                    }
                    daysValue = daysValue + [datesVO.num_dias floatValue];
                    [datesItems addObject: datesVO];
                    
                    ManagerHolidayVO *listVO = [[ManagerHolidayVO alloc] init];
                    listVO.nom_empleado = [NSString stringWithFormat:@"%@", [ops[i] valueForKey:@"nom_empleado"]];
                    NSNumber *numEpleado = [ops[i] valueForKey:@"num_empleado"];
                    listVO.num_empleado = [numEpleado intValue];
                    listVO.fotoperfil = [NSString stringWithFormat:@"%@", [ops[i] valueForKey:@"fotoperfil"]];
                    // personId con llave ÚNICA por trabajador: 1) personId del WS si existe,
                    // 2) num_empleado como llave (evita usar _workerVO.personId, que repetiría la
                    // misma foto en todas las filas porque pertenecen a otros colaboradores).
                    id pid = [ops[i] valueForKey:@"personId"] ?: [ops[i] valueForKey:@"personNumber"];
                    if (pid && pid != [NSNull null]) {
                        listVO.personId = [NSString stringWithFormat:@"%@", pid];
                    } else if (listVO.num_empleado > 0) {
                        listVO.personId = [NSString stringWithFormat:@"%d", listVO.num_empleado];
                    }
                    id aid = [ops[i] valueForKey:@"assignmentId"] ?: [ops[i] valueForKey:@"assignmentNumber"];
                    if (aid && aid != [NSNull null]) {
                        listVO.assignmentId = [NSString stringWithFormat:@"%@", aid];
                    }
                    id leid = [ops[i] valueForKey:@"legalEntityId"];
                    if (leid && leid != [NSNull null]) {
                        listVO.legalEntityId = [NSString stringWithFormat:@"%@", leid];
                    }
                    listVO.idu_estatus =  [iduStatus intValue];
                    listVO.idu_folio =  [iduFolio longLongValue];
                    listVO.fec_ini = [NSString stringWithFormat:@"%@", [ops[i] valueForKey:@"fec_ini"]];;
                    listVO.fec_fin = [NSString stringWithFormat:@"%@", [ops[i] valueForKey:@"fec_fin"]];
                    listVO.idu_marca = [iduMarca intValue];
                    [listItems addObject:listVO];
                    [allUsersData addObject: listVO];
                }
                [_workerTableView reloadData];
                NSLocale *locale = [[NSLocale alloc] initWithLocaleIdentifier:@"es_MX"];
                [_calendarView setLocale:locale];
                datesArray = [[NSMutableArray alloc] init];
                duplicateDatesArray = [[NSMutableArray alloc] init];
                _calendarView.dataSource = self;
                _calendarView.delegate = self;
                _calendarView.today = nil;
                _calendarView.appearance.headerTitleColor = [UIColor clearColor];
                _calendarView.appearance.caseOptions = FSCalendarCaseOptionsHeaderUsesUpperCase;
                _calendarView.appearance.caseOptions = FSCalendarCaseOptionsWeekdayUsesSingleUpperCase;
                _calendarView.placeholderType = FSCalendarPlaceholderTypeNone;
                _calendarView.clipsToBounds = YES;
                [self getDuplicateDates];
            }
            
            dispatch_after(dispatch_time(DISPATCH_TIME_NOW, (int64_t)(1.0 * NSEC_PER_SEC)), dispatch_get_main_queue(), ^{
                [_calendarView setHidden:YES];
                [_workerTableView setHidden:NO];
                [_monthListLabel setHidden:NO];
                [_yearListLabel setHidden:NO];
                [_listButton setImage:[UIImage imageNamed:@"icn_list_active"] forState:UIControlStateNormal];
                [_calendarButton setImage:[UIImage imageNamed:@"noun_Calendar_1585321"] forState:UIControlStateNormal];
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

// Normaliza cualquier formato (yyyy-MM-dd, dd-MM-yyyy, yyyy-MM-ddTHH:mm:ss) a yyyy-MM-dd
-(NSString *)normalizeApiDate:(NSString *)dateStr {
    if (!dateStr || dateStr.length == 0 || [dateStr isEqualToString:@"<null>"] || [dateStr isEqualToString:@"(null)"] || [dateStr isEqualToString:@"null"]) {
        return @"";
    }
    NSString *normalized = [dateStr stringByTrimmingCharactersInSet:[NSCharacterSet whitespaceAndNewlineCharacterSet]];
    if ([normalized containsString:@"T"]) {
        normalized = [normalized componentsSeparatedByString:@"T"][0];
    }
    if ([normalized containsString:@","]) {
        NSArray *commaParts = [normalized componentsSeparatedByString:@","];
        if (commaParts.count > 1) {
            normalized = [(NSString *)commaParts[1] stringByTrimmingCharactersInSet:[NSCharacterSet whitespaceCharacterSet]];
        }
    }
    NSArray *parts = [normalized componentsSeparatedByString:@"-"];
    if (parts.count != 3) return normalized;
    NSString *p0 = [(NSString *)parts[0] stringByTrimmingCharactersInSet:[NSCharacterSet whitespaceCharacterSet]];
    NSString *p1 = [(NSString *)parts[1] stringByTrimmingCharactersInSet:[NSCharacterSet whitespaceCharacterSet]];
    NSString *p2 = [(NSString *)parts[2] stringByTrimmingCharactersInSet:[NSCharacterSet whitespaceCharacterSet]];
    if (p0.length == 4) {
        return [NSString stringWithFormat:@"%@-%@-%@", p0, p1, p2];
    } else {
        return [NSString stringWithFormat:@"%@-%@-%@", p2, p1, p0];
    }
}

-(void)populateListFromPeriods:(NSArray *)ops {
    [datesItems removeAllObjects];
    [listItems removeAllObjects];
    [allUsersData removeAllObjects];
    for (int i = 0; i < (int)ops.count; i++) {
        if (![ops[i] isKindOfClass:[NSDictionary class]]) continue;
        NSDictionary *p = (NSDictionary *)ops[i];
        WorkerHolidayDatesVO *datesVO = [[WorkerHolidayDatesVO alloc] init];
        datesVO.fec_ini = [self normalizeApiDate:[NSString stringWithFormat:@"%@", p[@"fec_ini"] ?: @""]];
        datesVO.fec_fin = [self normalizeApiDate:[NSString stringWithFormat:@"%@", p[@"fec_fin"] ?: @""]];
        datesVO.color = [NSString stringWithFormat:@"%@", p[@"color"] ?: @""];
        datesVO.num_dias = [NSString stringWithFormat:@"%@", p[@"num_dias"] ?: @"0"];
        NSNumber *iduStatus = p[@"idu_estatus"];
        datesVO.idu_estatus = [iduStatus isKindOfClass:[NSNumber class]] ? [iduStatus intValue] : 0;
        id iduFolioRaw = p[@"idu_folio"];
        datesVO.idu_folio = [iduFolioRaw isKindOfClass:[NSNumber class]] ? [(NSNumber *)iduFolioRaw longLongValue] : 0;
        datesVO.nom_estatus = [NSString stringWithFormat:@"%@", p[@"nom_estatus"] ?: @""];
        // Fechas reales y medios días del periodo (absenceDates/halfDayDates o desglose "days")
        [WorkerHolidayWS applyRealDatesFromPeriod:p toDatesVO:datesVO];
        NSNumber *iduMarca = p[@"idu_marca"];
        [datesItems addObject:datesVO];

        ManagerHolidayVO *listVO = [[ManagerHolidayVO alloc] init];
        listVO.nom_empleado = [NSString stringWithFormat:@"%@", p[@"nom_empleado"] ?: _workerVO.nom_empleado ?: @""];
        NSNumber *numEmpleado = p[@"num_empleado"];
        listVO.num_empleado = [numEmpleado isKindOfClass:[NSNumber class]] ? [numEmpleado intValue] : _workerVO.num_empleado;
        listVO.fotoperfil = [NSString stringWithFormat:@"%@", p[@"fotoperfil"] ?: @""];
        // personId con llave ÚNICA por trabajador (num_empleado como fallback, NO _workerVO
        // para evitar repetir la misma foto en todas las filas).
        id pid = p[@"personId"] ?: p[@"personNumber"];
        if (pid && pid != [NSNull null]) {
            listVO.personId = [NSString stringWithFormat:@"%@", pid];
        } else if (listVO.num_empleado > 0) {
            listVO.personId = [NSString stringWithFormat:@"%d", listVO.num_empleado];
        }
        id aid = p[@"assignmentId"] ?: p[@"assignmentNumber"];
        if (aid && aid != [NSNull null]) {
            listVO.assignmentId = [NSString stringWithFormat:@"%@", aid];
        }
        id leid = p[@"legalEntityId"];
        if (leid && leid != [NSNull null]) {
            listVO.legalEntityId = [NSString stringWithFormat:@"%@", leid];
        }
        listVO.idu_estatus = datesVO.idu_estatus;
        listVO.idu_folio = datesVO.idu_folio;
        listVO.fec_ini = datesVO.fec_ini;
        listVO.fec_fin = datesVO.fec_fin;
        listVO.idu_marca = [iduMarca isKindOfClass:[NSNumber class]] ? [iduMarca intValue] : 0;
        [listItems addObject:listVO];
        [allUsersData addObject:listVO];
    }
    [_workerTableView reloadData];
    NSLocale *locale = [[NSLocale alloc] initWithLocaleIdentifier:@"es_MX"];
    [_calendarView setLocale:locale];
    datesArray = [[NSMutableArray alloc] init];
    duplicateDatesArray = [[NSMutableArray alloc] init];
    _calendarView.dataSource = self;
    _calendarView.delegate = self;
    _calendarView.today = nil;
    _calendarView.appearance.headerTitleColor = [UIColor clearColor];
    _calendarView.appearance.caseOptions = FSCalendarCaseOptionsHeaderUsesUpperCase;
    _calendarView.appearance.caseOptions = FSCalendarCaseOptionsWeekdayUsesSingleUpperCase;
    _calendarView.placeholderType = FSCalendarPlaceholderTypeNone;
    _calendarView.clipsToBounds = YES;
    [self getDuplicateDates];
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
    if(!btnCancel)
        [alert buttonCancelHidden];
    alert.lblTitle.text = title;
    alert.lblMessage.text = message;
    [alert.btnAccept setTitle:titleBtn forState:UIControlStateNormal];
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

//Calendar

-(void)getDuplicateDates {
    // Se pintan solo las fechas reales de cada periodo (un periodo reagendado puede tener huecos, ej. 13 y 18).
    // El rango se recorre por día con NSCalendar, así no se pierden días al cambiar de mes y el último día siempre se pinta.
    NSMutableArray *allDates = [[NSMutableArray alloc] init];
    NSMutableSet *fullDays = [[NSMutableSet alloc] init];
    NSMutableSet *halfDays = [[NSMutableSet alloc] init];
    for(int i=0;i<datesItems.count;i++) {
        WorkerHolidayDatesVO *datesVO = datesItems[i];
        NSArray *periodDays = [WorkerHolidayWS realDaysOfPeriod:datesVO format:@"dd-MM-yyyy"];
        NSArray *periodHalfDays = [WorkerHolidayWS halfDaysOfPeriod:datesVO format:@"dd-MM-yyyy"];
        for (NSString *periodDay in periodDays) {
            [allDates addObject:periodDay];
            if ([periodHalfDays containsObject:periodDay]) {
                [halfDays addObject:periodDay];
            } else {
                [fullDays addObject:periodDay];
            }
        }
    }

    NSDateFormatter *dateFormatter = [NSDateFormatter new];
    dateFormatter.dateFormat = @"dd-MM-yyyy";
    dateFormatter.locale = [NSLocale localeWithLocaleIdentifier:@"en_US_POSIX"];
    NSArray *sortedArray = [allDates sortedArrayUsingComparator:^(NSString *string1, NSString *string2) {
        NSDate *date1 = [dateFormatter dateFromString:string1];
        NSDate *date2 = [dateFormatter dateFromString:string2];
        return [date1 compare:date2];
    }];
    [datesArray removeAllObjects];
    [datesArray addObjectsFromArray:sortedArray];

    // Empalme: el día aparece en más de un periodo
    [duplicateDatesArray removeAllObjects];
    NSCountedSet *countedDates = [[NSCountedSet alloc] initWithArray:datesArray];
    NSOrderedSet *orderedSet = [NSOrderedSet orderedSetWithArray:datesArray];
    for (NSString *date in orderedSet.array) {
        if ([countedDates countForObject:date] > 1) {
            [duplicateDatesArray addObject:date];
        }
    }

    // Medio día: solo si en todos los periodos que lo incluyen es medio día (se pinta solo con borde)
    halfDatesArray = [[NSMutableArray alloc] init];
    for (NSString *date in orderedSet.array) {
        if ([halfDays containsObject:date] && ![fullDays containsObject:date]) {
            [halfDatesArray addObject:date];
        }
    }

    [_calendarView reloadData];

}

#pragma mark - Calendar Actions

- (NSDate *)minimumDateForCalendar:(FSCalendar *)calendar {
    _dateFormatter1.dateFormat = @"dd-MM-yyyy";
    NSString *today = [NSString stringWithFormat:@"%@", datesArray[0]];
    NSDate *date = [_dateFormatter1 dateFromString:today];
    NSDateFormatter *formatter = [[NSDateFormatter alloc] init];
    formatter.locale = [NSLocale localeWithLocaleIdentifier:@"es"];
    [formatter setDateFormat:@"yyyy"];
    NSString *year = [formatter stringFromDate:date];
    [formatter setDateFormat:@"MMMM"];
    NSString *monthName = [NSString stringWithFormat:@"%@", [formatter stringFromDate:date]];
    _monthListLabel.text = [monthName capitalizedString];
    _yearListLabel.text = year;
    return [self.dateFormatter1 dateFromString:today];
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
    _monthToPassNumber = monthNumber;
    _yearToPassNumber = year;
    //    NSString *idInOut = [NSString stringWithFormat:@"%d", _idDay];
    //    if ([idInOut isEqualToString:@"0"]) {
    NSString *futureString = [NSString stringWithFormat:@"%@-%@-%@", day, monthNumber, year];
    
    if ([halfDatesArray containsObject:futureString]) {
        // Medio día: sin relleno, solo borde (ver borderDefaultColorForDate)
        return nil;
    } else if ([duplicateDatesArray containsObject:futureString]) {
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
    if (![halfDatesArray containsObject:futureString]) {
        return nil;
    } else if ([duplicateDatesArray containsObject:futureString]) {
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
    
    if ([datesArray containsObject:futureString]) {
        return [UIColor colorNamed:@"Text_blanco"];
    } else {
        return [UIColor colorNamed:@"Text_blanco"];
    }
}

- (BOOL)calendar:(FSCalendar *)calendar shouldSelectDate:(NSDate *)date atMonthPosition:(FSCalendarMonthPosition)monthPosition {
    NSDateFormatter *formatter = [[NSDateFormatter alloc] init];
    formatter.locale = [NSLocale localeWithLocaleIdentifier:@"es"];
    [formatter setDateFormat:@"yyyy"];
    NSString *year = [formatter stringFromDate:date];
    [formatter setDateFormat:@"dd"];
    NSString *day = [formatter stringFromDate:date];
    
    [formatter setDateFormat:@"MM"];
    NSString *monthNumber = [NSString stringWithFormat:@"%@", [formatter stringFromDate:date]];
    NSString *futureString = [NSString stringWithFormat:@"%@-%@-%@", day, monthNumber, year];
    
    if ([datesArray containsObject:futureString]) {
        MonthSelectCalendarViewController *navigation = [[MonthSelectCalendarViewController alloc]initWithNibName:@"MonthSelectCalendarViewController" bundle:[NSBundle mainBundle]];
        navigation.listItems = listItems;
        navigation.duplicateItems = duplicateDatesArray;
        navigation.dateSelected = date;
        navigation.datesAllItems = datesArray;
        navigation.allUserItems = allUsersData;
        navigation.monthStringActual = _monthToPassNumber;
        navigation.yearStringActual = _yearToPassNumber;
        navigation.fromRequest = YES;
        [self.navigationController pushViewController:navigation animated:YES];
        return NO;
    } else {
        return NO;
    }
}

//DELEGADOS DE TABLEVIEW

- (NSInteger)tableView:(nonnull UITableView *)tableView numberOfRowsInSection:(NSInteger)section {
    return 1;
}

-(NSInteger)numberOfSectionsInTableView:(UITableView *)tableView {
    return listItems.count;
}

-(CGFloat)tableView:(UITableView *)tableView heightForRowAtIndexPath:(NSIndexPath *)indexPath {
    return UITableViewAutomaticDimension;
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
    [tableView registerNib:[UINib nibWithNibName:@"WorkersListTableViewCell" bundle:[NSBundle mainBundle]] forCellReuseIdentifier:CELL_LIST_ID];
    WorkersListTableViewCell *listCell = [tableView dequeueReusableCellWithIdentifier:CELL_LIST_ID];
    if(!listCell) {
        listCell = [[WorkersListTableViewCell alloc]initWithStyle:UITableViewCellStyleDefault reuseIdentifier:CELL_LIST_ID];
    }
    listCell.selectionStyle = UITableViewCellSelectionStyleNone;
    ManagerHolidayVO *holidayVO = listItems[position];
    listCell.workersNameLabel.text = [holidayVO.nom_empleado capitalizedString];
    listCell.workersNameLabel.numberOfLines = 0;

    // Foto del mismo tamaño y color que MonthSelectCalendarViewController.
    [listCell.workersProfileImage sd_cancelCurrentImageLoad];
    listCell.workersProfileImage.image = nil;
    listCell.workersProfileImage.backgroundColor = [UIColor colorWithRed:0.83f green:0.83f blue:0.83f alpha:1.0f];
    listCell.workersProfileImage.clipsToBounds = YES;
    CGFloat avatarSize = 37;
    CGFloat avatarLeading = 19;
    CGFloat labelLeading = avatarLeading + avatarSize + 5;
    for (NSLayoutConstraint *c in listCell.workersProfileImage.constraints) {
        if (c.firstAttribute == NSLayoutAttributeWidth || c.firstAttribute == NSLayoutAttributeHeight) {
            c.constant = avatarSize;
        }
    }
    listCell.workersProfileImage.layer.cornerRadius = avatarSize / 2.0;
    listCell.workersProfileImage.layer.masksToBounds = YES;

    // Quitar la altura fija del nombre (20pt) para que crezca a multilínea.
    for (NSLayoutConstraint *c in listCell.workersNameLabel.constraints) {
        if (c.firstAttribute == NSLayoutAttributeHeight) { c.active = NO; }
    }
    [listCell.workersNameLabel setContentCompressionResistancePriority:UILayoutPriorityRequired
                                                              forAxis:UILayoutConstraintAxisVertical];
    [listCell.workersNameLabel setContentHuggingPriority:UILayoutPriorityRequired
                                                forAxis:UILayoutConstraintAxisVertical];

    // Alinear TOP de la foto con TOP del nombre (no centerY) — mismo comportamiento que en
    // MonthSelectCalendarViewController.
    static const void *kCirclePhotoTopKey = &kCirclePhotoTopKey;
    NSLayoutConstraint *prevPhotoTop = objc_getAssociatedObject(listCell, kCirclePhotoTopKey);
    if (prevPhotoTop) prevPhotoTop.active = NO;
    for (NSLayoutConstraint *c in [listCell.contentView.constraints copy]) {
        if (c.firstItem == listCell.workersProfileImage && c.firstAttribute == NSLayoutAttributeCenterY &&
            c.secondItem == listCell.contentView && c.secondAttribute == NSLayoutAttributeCenterY) {
            c.active = NO;
        }
    }
    NSLayoutConstraint *photoTop = [listCell.workersProfileImage.topAnchor
                                    constraintEqualToAnchor:listCell.workersNameLabel.topAnchor];
    photoTop.active = YES;
    objc_setAssociatedObject(listCell, kCirclePhotoTopKey, photoTop, OBJC_ASSOCIATION_ASSIGN);

    // Constraint fijo de 8pt entre el bottom del nombre y el top de las fechas.
    static const void *kDateTopFixedKey = &kDateTopFixedKey;
    NSArray<NSLayoutConstraint *> *existingDateTops = objc_getAssociatedObject(listCell, &kDateTopFixedKey);
    if (existingDateTops) {
        for (NSLayoutConstraint *c in existingDateTops) c.constant = 8;
    } else {
        for (NSLayoutConstraint *c in [listCell.contentView.constraints copy]) {
            if ((c.firstItem == listCell.dateIniLabel || c.firstItem == listCell.dateDaysIniLabel)
                && c.secondItem == listCell.workersNameLabel
                && c.firstAttribute == NSLayoutAttributeTop
                && c.secondAttribute == NSLayoutAttributeBottom) {
                c.active = NO;
            }
        }
        NSLayoutConstraint *dateIniTop = [listCell.dateIniLabel.topAnchor
                                          constraintEqualToAnchor:listCell.workersNameLabel.bottomAnchor
                                                         constant:8];
        NSLayoutConstraint *dateDaysIniTop = [listCell.dateDaysIniLabel.topAnchor
                                              constraintEqualToAnchor:listCell.workersNameLabel.bottomAnchor
                                                             constant:8];
        [NSLayoutConstraint activateConstraints:@[dateIniTop, dateDaysIniTop]];
        objc_setAssociatedObject(listCell, &kDateTopFixedKey,
                                 @[dateIniTop, dateDaysIniTop],
                                 OBJC_ASSOCIATION_RETAIN_NONATOMIC);
    }

    // Alinear dateFinLabel con dateIniLabel (mismo leading)
    for (NSLayoutConstraint *c in listCell.contentView.constraints) {
        if (c.firstItem == listCell.dateFinLabel && c.firstAttribute == NSLayoutAttributeLeading &&
            c.secondItem == listCell.contentView && c.secondAttribute == NSLayoutAttributeLeading) {
            c.constant = labelLeading;
        }
    }
    NSDateFormatter *formatter = [[NSDateFormatter alloc] init];
    formatter.dateFormat = @"yyyy-MM-dd";
    formatter.locale = [NSLocale localeWithLocaleIdentifier:@"es"];
    NSString *today = [NSString stringWithFormat:@"%@", holidayVO.fec_ini];
    NSDate *date = [formatter dateFromString:today];
    [formatter setDateFormat:@"EEEE"];
    NSString *dayName = [formatter stringFromDate:date];
    dayName = [dayName capitalizedString];
    NSArray *datesComponentsIni = [holidayVO.fec_ini componentsSeparatedByString:@"-"];
    NSString *yearIni = [Utils cleanCharacters:datesComponentsIni[0]];
    NSString *monthIni = [Utils cleanCharacters:datesComponentsIni[1]];
    NSString *dayIni = [Utils cleanCharacters:datesComponentsIni[2]];
    NSString *totalIni = [NSString stringWithFormat:@"%@-%@-%@", dayIni, monthIni, yearIni];
    
    formatter.dateFormat = @"yyyy-MM-dd";
    NSString *secondDate = [NSString stringWithFormat:@"%@", holidayVO.fec_fin];
    NSDate *dateTwo = [formatter dateFromString:secondDate];
    [formatter setDateFormat:@"EEEE"];
    NSString *dayNameTwo = [formatter stringFromDate:dateTwo];
    dayNameTwo = [dayNameTwo capitalizedString];
    NSArray *datesComponentsFin = [holidayVO.fec_fin componentsSeparatedByString:@"-"];
    NSString *yearFin = [Utils cleanCharacters:datesComponentsFin[0]];
    NSString *monthFin = [Utils cleanCharacters:datesComponentsFin[1]];
    NSString *dayFin = [Utils cleanCharacters:datesComponentsFin[2]];
    NSString *totalFin = [NSString stringWithFormat:@"%@-%@-%@", dayFin, monthFin, yearFin];
    
    // Mostrar labels "Fecha inicio" y "Fecha fin" (como Android)
    [listCell.dateIniLabel setHidden:NO];
    [listCell.dateFinLabel setHidden:NO];
    listCell.dateIniLabel.text = @"Fecha inicio";
    listCell.dateFinLabel.text = @"Fecha fin";

    [listCell showDates];
    listCell.dateDaysIniLabel.text = [NSString stringWithFormat:@"%@, %@", dayName, totalIni];
    listCell.dateDaysFinLabel.text = [NSString stringWithFormat:@"%@, %@", dayNameTwo, totalFin];

    // Espaciado vertical entre nombre / Fecha inicio / Fecha fin (compacto, igual que las otras listas)
    listCell.workersNameTopConstraint.constant = 12;
    for (NSLayoutConstraint *c in listCell.contentView.constraints) {
        BOOL topFromName = (c.firstAttribute == NSLayoutAttributeTop &&
                            c.secondItem == listCell.workersNameLabel && c.secondAttribute == NSLayoutAttributeBottom &&
                            (c.firstItem == listCell.dateIniLabel || c.firstItem == listCell.dateDaysIniLabel));
        BOOL topBetweenRows = (c.firstAttribute == NSLayoutAttributeTop &&
                               ((c.firstItem == listCell.dateFinLabel && c.secondItem == listCell.dateIniLabel) ||
                                (c.firstItem == listCell.dateDaysFinLabel && c.secondItem == listCell.dateDaysIniLabel)) &&
                               c.secondAttribute == NSLayoutAttributeBottom);
        if (topFromName) c.constant = 10;
        else if (topBetweenRows) c.constant = 6;
    }
    // Constraint inferior para que la celda crezca al contenido (altura automática)
    static const void *kBottomConstraintKey = &kBottomConstraintKey;
    NSLayoutConstraint *prevBottom = objc_getAssociatedObject(listCell, kBottomConstraintKey);
    if (prevBottom) { prevBottom.active = NO; }
    NSLayoutConstraint *bottom = [listCell.contentView.bottomAnchor constraintEqualToAnchor:listCell.dateFinLabel.bottomAnchor constant:8];
    bottom.priority = UILayoutPriorityRequired - 1;
    bottom.active = YES;
    objc_setAssociatedObject(listCell, kBottomConstraintKey, bottom, OBJC_ASSOCIATION_ASSIGN);

    // Estilo unificado de listas de vacaciones: fondo blanco con borde gris, esquinas suaves, sin sombra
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

-(void)setInfoView {
    float decisionDays =  _infoVO.num_decision;
    NSString *preDecisionDays = [NSString stringWithFormat:@"%.1f días", decisionDays];
    if ([preDecisionDays containsString:@".5"]) {
        _decisionDaysLabel.text = [NSString stringWithFormat:@"%.1f días", decisionDays];
    } else {
        _decisionDaysLabel.text = [NSString stringWithFormat:@"%.f días", decisionDays];
    }
    
    float numberOfDays =  _infoVO.num_decision + _infoVO.num_decisionanterior +  _infoVO.num_adicionales;
    NSString *preNumberOfDays = [NSString stringWithFormat:@"%.1f días", numberOfDays];
    if ([preNumberOfDays containsString:@".5"]) {
        [_numberOfDaysButton setTitle:[NSString stringWithFormat:@"%.1f días", numberOfDays] forState:UIControlStateNormal];
    } else {
        [_numberOfDaysButton setTitle:[NSString stringWithFormat:@"%.f días", numberOfDays] forState:UIControlStateNormal];
    }
    
    if (_infoVO.num_decisionanterior == 0) {
        //                [_pendingDayslabel setHidden:YES];
                        _daysPendingHeight.constant = 0;
                        _daysPendingTextHeight.constant = 0;
                        _daysPendingTextTopConstraint.constant = 0;
                        _daysPendingTopConstraint.constant = -18;
        //                [_pendingDaysLine setHidden:YES];
    } else {
        float pendingDays =  _infoVO.num_decisionanterior;
        NSString *prependingDays = [NSString stringWithFormat:@"%.1f días", pendingDays];
        if ([prependingDays containsString:@".5"]) {
            _pendingDaysLabel.text = [NSString stringWithFormat:@"%.1f días", pendingDays];
        } else {
            _pendingDaysLabel.text = [NSString stringWithFormat:@"%.f días", pendingDays];
        }
        
    }
    
    float additionalDays =  _infoVO.num_adicionales;
    NSString *preAdditionalDays = [NSString stringWithFormat:@"%.1f días", additionalDays];
    if ([preAdditionalDays containsString:@".5"]) {
        _additionalDaysLabel.text = [NSString stringWithFormat:@"%.1f días", additionalDays];
    } else {
        _additionalDaysLabel.text = [NSString stringWithFormat:@"%.f días", additionalDays];
    }
    
    float totalDays =  _infoVO.num_adicionalesagregadas;
    NSString *preTotalDays = [NSString stringWithFormat:@"%.1f días", totalDays];
    if ([preTotalDays containsString:@".5"]) {
        _totalDaysLabel.text = [NSString stringWithFormat:@"%.1f días", totalDays];
    } else {
        _totalDaysLabel.text = [NSString stringWithFormat:@"%.f días", totalDays];
    }
    
    float directivoDays = _infoVO.num_diasdirectivos;
    NSString *preDirectivoDays = [NSString stringWithFormat:@"%.1f días", directivoDays];
    if ([preDirectivoDays containsString:@".5"]) {
        _directivoDaysLabel.text = [NSString stringWithFormat:@"%.1f días", directivoDays];
    } else {
        _directivoDaysLabel.text = [NSString stringWithFormat:@"%.f días", directivoDays];
    }
    [self updateDirectivoRowVisible:_infoVO.employeeCategory];

    NSString *primaDate = _infoVO.fec_primavacacional;
    BOOL hasPrimaDate = primaDate && primaDate.length > 0 && ![primaDate isEqualToString:@"null"] && ![primaDate isEqualToString:@"(null)"];
    _dateDaysLabel.text = hasPrimaDate ? primaDate : @"";
    // El summary del suplente no trae fec_primavacacional; se consulta el endpoint legacy por num_empleado del colaborador.
    [self loadPrimaVacacionalForWorker];

    [self updateHeaderCountersWithPending:_infoVO.num_diasporautorizar scheduled:_infoVO.num_diasautorizados];
}

// Consulta la prima vacacional del colaborador que se está viendo (NO del suplente logueado).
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
                NSLog(@"[PrimaVacacionalSuplente] Excepcion: %@", e);
            }
        });
    } errorBlock:^(id error) {
        NSLog(@"[PrimaVacacionalSuplente] Error: %@", error);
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
        _dataViewHeight.constant = [self expandedInfoHeight];
    }
}

// Altura del card expandido; sin row directivo se resta su alto (32) + separación (11).
- (CGFloat)expandedInfoHeight {
    return _hasDirectivoDays ? 365 : 365 - 43;
}


// Contadores del encabezado ("Vacaciones por autorizar" / "Vacaciones agendadas"). Se actualizan u ocultan
// en cada recarga para que no se quede el valor anterior cuando llega a 0 (igual que Android).
- (void)updateHeaderCountersWithPending:(float)pendingDays scheduled:(float)scheduledDays {
    [self setHeaderCounterTitle:_holidaysAutorizationLabel value:_holidaysAutorizationDaysLabel titleHeight:_holidaysAutorizationHeight valueHeight:_holidaysAutorizationDaysHeight days:pendingDays];
    [self setHeaderCounterTitle:_holidaysScheduleLabel value:_holidaysScheduleDaysLabel titleHeight:_holidaysScheduleHeight valueHeight:_holidaysScheduleDaysHeight days:scheduledDays];
    if (!_checkInfoView) {
        _dataViewHeight.constant = [self collapsedInfoHeight];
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

@end
