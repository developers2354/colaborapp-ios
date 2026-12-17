//
//  AdditionalDaysViewController.m
//  KokoTemplate
//
//  Created by Sergio on 7/17/19.
//  Copyright © 2019 Kokonut. All rights reserved.
//

#import "AdditionalDaysViewController.h"
#import "ManagerHolidaysWS.h"
#import "WorkerHolidayWS.h"
#import "WorkerHolidayDatesVO.h"
#import "WorkerHolidayVO.h"
#import "HolidayBonusVO.h"
#import "AdditionalDaysModalViewController.h"
@interface AdditionalDaysViewController () <PushNavigationDelegate> {
    YBHud *hud;
    DeskChatViewController *action;
    AppDelegate *appDel;
    BOOL _arrowSizeSet;
    BOOL _directivosRowSetup;
    BOOL _directivosVisible;
    UIView *_directivosSeparator;
    UILabel *_directivosLabel;
    UILabel *_directivosDaysLabel;
}
@property (weak, nonatomic) IBOutlet UIView *headerView;
@property (weak, nonatomic) IBOutlet UIView *infoView;
@property (weak, nonatomic) IBOutlet NSLayoutConstraint *infoViewHeight;

@property (weak, nonatomic) IBOutlet UIImageView *profileImage;
@property (weak, nonatomic) IBOutlet UILabel *workerNameLabel;
@property (weak, nonatomic) IBOutlet UILabel *holidaysDaysAutorization;
@property (weak, nonatomic) IBOutlet UILabel *hollidaysScheduleDaysLabel;
@property (weak, nonatomic) IBOutlet UIButton *holidayDaysButton;
@property (weak, nonatomic) IBOutlet UILabel *holidayDecisionDaysLabel;
@property (weak, nonatomic) IBOutlet UILabel *holidaysPendingDaysLabel;
@property (weak, nonatomic) IBOutlet UILabel *holidaysAddtiionalDaysLabel;
@property (weak, nonatomic) IBOutlet UILabel *holidaysTotalDaysLabel;
@property (weak, nonatomic) IBOutlet UILabel *holidayDateLabel;

@property (weak, nonatomic) IBOutlet UIButton *additionalDaysButton;

@property (weak, nonatomic) IBOutlet NSLayoutConstraint *holidaysAutorizationHeight;
@property (weak, nonatomic) IBOutlet NSLayoutConstraint *holidaysDaysAutorizationHeight;

@property (weak, nonatomic) IBOutlet NSLayoutConstraint *holidaysScheduleHeight;
@property (weak, nonatomic) IBOutlet NSLayoutConstraint *holidaysScheduleDaysHeight;

@property (weak, nonatomic) IBOutlet NSLayoutConstraint *holidaysPendingHeight;
@property (weak, nonatomic) IBOutlet NSLayoutConstraint *holidaysPendingTopConstraint;
@property (weak, nonatomic) IBOutlet NSLayoutConstraint *holidaysPendingDaysHeight;
@property (weak, nonatomic) IBOutlet NSLayoutConstraint *holidaysPendingDaysTopConstraint;


@property (weak, nonatomic) IBOutlet UILabel *decisionLabel;
@property (weak, nonatomic) IBOutlet UILabel *pendingLabel;
@property (weak, nonatomic) IBOutlet UILabel *additionalLabel;
@property (weak, nonatomic) IBOutlet UILabel *totalRegisterLabel;
@property (weak, nonatomic) IBOutlet UILabel *dateLabel;

@property (weak, nonatomic) IBOutlet UILabel *autorizationLabel;
@property (weak, nonatomic) IBOutlet UILabel *holidayScheduleLabel;
@property (weak, nonatomic) IBOutlet UIButton *chatButton;
@property (weak, nonatomic) IBOutlet UIImageView *notificationBadgeZendesk;


@property (nonatomic) BOOL checkInfoView;
@property (strong, nonatomic) WorkerHolidayVO *workerDates;

// Espera del nuevo saldo después de agregar días adicionales (Oracle los aplica con una carga asíncrona).
@property (strong, nonatomic) WorkerHolidayVO *lastSummaryVO;
@property (nonatomic) BOOL balancePolling;
@property (nonatomic) BOOL balancePollingSilent;
@property (nonatomic) float expectedHolidayDays;
@property (strong, nonatomic) NSDate *balancePollStartedAt;
@end

@implementation AdditionalDaysViewController

//DETALLE DE COLABORADOR DIAS ADICIONALES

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
    [_infoView setHidden:YES];
    hud = [[YBHud alloc] initWithHudType:DGActivityIndicatorAnimationTypeBallBeat andText:@"Cargando"];
    [hud showInView:self.view animated:YES];
    _workerNameLabel.text = [_workerVO.nom_empleado capitalizedString];
    [_profileImage setImage:[UIImage imageNamed:@"ic_profile"]];
    [self loadProfilePhoto];
    
    
}

-(void)viewWillAppear:(BOOL)animated {
    _infoViewHeight.constant = 130;
    _holidaysScheduleDaysHeight.constant = 0;
    _holidaysScheduleHeight.constant = 0;
    _holidaysAutorizationHeight.constant = 0;
    _holidaysDaysAutorizationHeight.constant = 0;
    [self connected];
    
    if (IS_IPHONE_5) {
        UIFont *font = _decisionLabel.font;
        _decisionLabel.font = [font fontWithSize:10];
        _holidayDecisionDaysLabel.font = [font fontWithSize:10];
        _pendingLabel.font = [font fontWithSize:10];
        _holidaysPendingDaysLabel.font = [font fontWithSize:10];
        _additionalLabel.font = [font fontWithSize:10];
        _holidaysAddtiionalDaysLabel.font = [font fontWithSize:10];
        _totalRegisterLabel.font = [font fontWithSize:10];
        _holidaysTotalDaysLabel.font = [font fontWithSize:10];
        _dateLabel.font = [font fontWithSize:10];
        _holidayDateLabel.font = [font fontWithSize:10];
    }
}

-(void)viewDidLayoutSubviews {
    [super viewDidLayoutSubviews];
    [self setStyles];
}

-(void)setStyles {
    _headerView.layer.shadowOpacity = 0;

    _infoView.backgroundColor = [UIColor colorNamed:@"Background body"];
    _infoView.layer.cornerRadius = 8;
    _infoView.layer.masksToBounds = NO;
    _infoView.layer.shadowColor = [UIColor colorWithRed:0 green:0 blue:0 alpha:1.0f].CGColor;
    _infoView.layer.shadowOpacity = 0.1f;
    _infoView.layer.shadowOffset = CGSizeMake(0, 2);
    _infoView.layer.shadowRadius = 4;

    _workerNameLabel.font = [UIFont fontWithName:@"Circular-Bold" size:14];

    _holidayDaysButton.imageView.contentMode = UIViewContentModeScaleAspectFit;
    _holidayDaysButton.contentHorizontalAlignment = UIControlContentHorizontalAlignmentRight;
    if (!_arrowSizeSet) {
        _arrowSizeSet = YES;
        BOOL found = NO;
        for (NSLayoutConstraint *c in _holidayDaysButton.constraints) {
            if (c.firstAttribute == NSLayoutAttributeHeight) { c.constant = 44; found = YES; break; }
        }
        if (!found) {
            for (NSLayoutConstraint *c in _holidayDaysButton.superview.constraints) {
                BOOL isBtn = (c.firstItem == _holidayDaysButton || c.secondItem == _holidayDaysButton);
                BOOL isH   = (c.firstAttribute == NSLayoutAttributeHeight || c.secondAttribute == NSLayoutAttributeHeight);
                if (isBtn && isH) { c.constant = 44; found = YES; break; }
            }
        }
        if (!found) {
            [_holidayDaysButton addConstraint:[NSLayoutConstraint constraintWithItem:_holidayDaysButton
                                                                           attribute:NSLayoutAttributeHeight
                                                                           relatedBy:NSLayoutRelationEqual
                                                                              toItem:nil
                                                                           attribute:NSLayoutAttributeNotAnAttribute
                                                                          multiplier:1.0 constant:44]];
        }
    }

    _additionalDaysButton.layer.cornerRadius = 24;
    _profileImage.clipsToBounds = YES;
    _profileImage.layer.cornerRadius = _profileImage.frame.size.width / 2;
}

-(void)loadProfilePhoto {
    [_profileImage setImage:[UIImage imageNamed:@"ic_profile"]];

    NSString *fotoperfil = _workerVO.fotoperfil ?: @"";
    if ([fotoperfil hasPrefix:@"http://"] || [fotoperfil hasPrefix:@"https://"]) {
        NSURL *url = [NSURL URLWithString:fotoperfil];
        [_profileImage sd_setImageWithURL:url placeholderImage:[UIImage imageNamed:@"ic_profile"] options:SDWebImageRetryFailed completed:nil];
        return;
    }

    NSString *personId = _workerVO.personId ?: @"";
    if (personId.length == 0) return;

    EmployeePhotoCache *cache = [EmployeePhotoCache sharedCache];
    if (fotoperfil.length > 0 && ![fotoperfil isEqualToString:@"null"]) {
        [cache storeBase64:fotoperfil forPersonId:personId];
    }

    UIImage *cached = [cache cachedImageForPersonId:personId];
    if (cached) {
        [_profileImage setImage:cached];
        return;
    }

    __weak typeof(self) weakSelf = self;
    NSString *capturedPersonId = personId;
    [cache imageForPersonId:personId completion:^(UIImage * _Nullable image) {
        if (!image) return;
        typeof(self) strongSelf = weakSelf;
        if (!strongSelf) return;
        if (![strongSelf->_workerVO.personId isEqualToString:capturedPersonId]) return;
        [strongSelf->_profileImage setImage:image];
    }];
}

#pragma mark - IBAction
//ACCIONES DE BOTONES

- (IBAction)backAction:(id)sender {
    [self.navigationController popViewControllerAnimated:YES];
}

- (IBAction)additionalDaysAction:(id)sender {
    AdditionalDaysModalViewController *navigation = [[AdditionalDaysModalViewController alloc]initWithNibName:@"AdditionalDaysModalViewController" bundle:[NSBundle mainBundle]];
    navigation.workerVO = _workerVO;
    navigation.workerDates = _workerDates;
    navigation.delegate = self;
    navigation.modalPresentationStyle = UIModalPresentationFullScreen;
    navigation.modalPresentationStyle = UIModalPresentationCustom;
    [self presentViewController:navigation animated:YES completion:nil];
}

- (IBAction)holidayAction:(id)sender {
    if (_checkInfoView != YES) {
        [_decisionLabel setHidden:NO];
        [_holidayDecisionDaysLabel setHidden:NO];
        [_pendingLabel setHidden:NO];
        [_holidaysPendingDaysLabel setHidden:NO];
        [_additionalLabel setHidden:NO];
        [_holidaysAddtiionalDaysLabel setHidden:NO];
        [_totalRegisterLabel setHidden:NO];
        [_holidaysTotalDaysLabel setHidden:NO];
        [_dateLabel setHidden:NO];
        [_holidayDateLabel setHidden:NO];
        _infoViewHeight.constant = 285;
        if (_directivosVisible) {
            _directivosSeparator.hidden = NO;
            _directivosLabel.hidden = NO;
            _directivosDaysLabel.hidden = NO;
            _infoViewHeight.constant += 48;
        }
        _checkInfoView = YES;
        [_holidayDaysButton setImage:[UIImage imageNamed:@"icnArrowUp"] forState:UIControlStateNormal];
    } else {
        [_decisionLabel setHidden:YES];
        [_holidayDecisionDaysLabel setHidden:YES];
        [_pendingLabel setHidden:YES];
        [_holidaysPendingDaysLabel setHidden:YES];
        [_additionalLabel setHidden:YES];
        [_holidaysAddtiionalDaysLabel setHidden:YES];
        [_totalRegisterLabel setHidden:YES];
        [_holidaysTotalDaysLabel setHidden:YES];
        [_dateLabel setHidden:YES];
        [_holidayDateLabel setHidden:YES];
        if (_directivosRowSetup) {
            _directivosSeparator.hidden = YES;
            _directivosLabel.hidden = YES;
            _directivosDaysLabel.hidden = YES;
        }
        _infoViewHeight.constant = 102;
        
        if ([_holidaysDaysAutorization.text containsString:@"190.5 días"]) {
        } else {
            _infoViewHeight.constant = _infoViewHeight.constant + 15;
        }
        
        if ([_holidaysDaysAutorization.text containsString:@"190.5 días"]) {
        } else {
            _infoViewHeight.constant = _infoViewHeight.constant + 15;
        }
        [_holidayDaysButton setImage:[UIImage imageNamed:@"icnArrowDown"] forState:UIControlStateNormal];
        _checkInfoView = NO;
    }
}

- (IBAction)chatButtonAction:(id)sender {
    action.delegate = self;
    [action startZendeskChat:self department:@"Solicitud de vacaciones dias adicionales detalle"];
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


- (void)connected {
    //SE REVISA CONEXION A INTERNET
    Reachability *reach = [Reachability reachabilityForInternetConnection];
    
    if ([reach currentReachabilityStatus]) {
        [self startService];
    } else {
        [self presentViewController:[Alerts showNewAlertWithTitle:@"Alerta" andMessage:@"Servicio no disponible en este momento, intente más tarde" titleButton:@"Aceptar" setAcceptBlock:^{
            [self.navigationController popViewControllerAnimated:YES];
        } btnCancel:NO andSetCancel:nil errorCode:nil whitFontSize:0]    animated:YES completion:nil];
    }
}

#pragma mark - WS

//LLAMADO AL SERVICIO

-(void)startService {
    NSString *personId     = _workerVO.personId.length > 0     ? _workerVO.personId     : ([[NSUserDefaults standardUserDefaults] stringForKey:@"HOLIDAYS_PERSON_ID"]       ?: @"");
    NSString *assignmentId = _workerVO.assignmentId.length > 0 ? _workerVO.assignmentId : ([[NSUserDefaults standardUserDefaults] stringForKey:@"HOLIDAYS_ASSIGNMENT_ID"]   ?: @"");
    NSString *legalEntityId = _workerVO.legalEntityId.length > 0 ? _workerVO.legalEntityId : ([[NSUserDefaults standardUserDefaults] stringForKey:@"HOLIDAYS_LEGAL_ENTITY_ID"] ?: @"");
    NSString *managerPersonId = [[NSUserDefaults standardUserDefaults] stringForKey:@"HOLIDAYS_MANAGER_PERSON_ID"] ?: @"";
    NSString *managerId = managerPersonId.length > 0 ? managerPersonId : ([[NSUserDefaults standardUserDefaults] stringForKey:@"HOLIDAYS_PERSON_ID"] ?: @"");
    NSString *role = [[NSUserDefaults standardUserDefaults] stringForKey:@"HOLIDAYS_ROLE"] ?: @"";
    if (role.length == 0) {
        int isManager = [SimplePersistance GetUserInfo].EsGte;
        int isSubstitute = [SimplePersistance GetUserInfo].EsSuplente;
        role = isManager ? @"MANAGER" : (isSubstitute ? @"SUBSTITUTE" : @"WORKER");
    }
    [ManagerHolidaysWS getCollaboratorSummaryWithAssignmentId:assignmentId personId:personId legalEntityId:legalEntityId managerId:managerId role:role successBlock:^(id data) {
        dispatch_async(dispatch_get_main_queue(), ^{
            BaseWSResponseVO *responseData = [Parser tryParseData:[data objectForKey:@"meta"] toObjectOfClass:[BaseWSResponseVO class]];
            if ([responseData.status isEqualToString:@"ERROR"]) {
                [hud dismiss];
                [self presentViewController:[Alerts showNewAlertWithTitle:@"Alerta" andMessage:@"Servicio no disponible en este momento, intente más tarde" titleButton:@"Aceptar" setAcceptBlock:^{
                    [self.navigationController popViewControllerAnimated:YES];
                } btnCancel:NO andSetCancel:nil errorCode:nil whitFontSize:0] animated:YES completion:nil];
                return;
            }
            id resultRaw = [[data objectForKey:@"data"] objectForKey:@"response"];
            NSDictionary *resultDict = nil;
            if ([resultRaw isKindOfClass:[NSArray class]] && [(NSArray *)resultRaw count] > 0) {
                resultDict = ((NSArray *)resultRaw)[0];
            } else if ([resultRaw isKindOfClass:[NSDictionary class]]) {
                resultDict = (NSDictionary *)resultRaw;
            }
            WorkerHolidayVO *holidayVO = [[WorkerHolidayVO alloc] init];
            if (resultDict) {
                holidayVO = [Parser tryParseData:resultDict toObjectOfClass:[WorkerHolidayVO class]];
            }
            self.lastSummaryVO = holidayVO;
            [self showCollaboratorData:holidayVO];
            if (self.balancePolling) [self balanceRefreshed:holidayVO];
        });
    } errorBlock:^(id error) {
        dispatch_async(dispatch_get_main_queue(), ^{
            // Un fallo al consultar el saldo durante la espera no interrumpe: se reintenta en el siguiente ciclo.
            if (self.balancePolling) {
                [self scheduleBalanceRefresh];
                return;
            }
            [hud dismiss];
            [self presentViewController:[Alerts showNewAlertWithTitle:@"Alerta" andMessage:@"Servicio no disponible en este momento, intente más tarde" titleButton:@"Aceptar" setAcceptBlock:^{ [self backNavigation]; } btnCancel:NO andSetCancel:nil errorCode:nil whitFontSize:0] animated:YES completion:nil];
        });
    }];
}

-(void)showCollaboratorData:(WorkerHolidayVO *)holidayVO {
    float decisionDays = holidayVO.num_decision;
            NSString *preDecisionDays = [NSString stringWithFormat:@"%.1f días", decisionDays];
            if ([preDecisionDays containsString:@".5"]) {
                _holidayDecisionDaysLabel.text = [NSString stringWithFormat:@"%.1f días", decisionDays];
            } else {
                _holidayDecisionDaysLabel.text = [NSString stringWithFormat:@"%.f días", decisionDays];
            }
           
            
            float numberOfDays =  holidayVO.num_decision + holidayVO.num_decisionanterior +  holidayVO.num_adicionales;
            NSString *preNumberOfDays = [NSString stringWithFormat:@"%.1f días", numberOfDays];
            if ([preNumberOfDays containsString:@".5"]) {
                [_holidayDaysButton setTitle:[NSString stringWithFormat:@"%.1f días", numberOfDays] forState:UIControlStateNormal];
            } else {
                [_holidayDaysButton setTitle:[NSString stringWithFormat:@"%.f días", numberOfDays] forState:UIControlStateNormal];
            }
            [_holidayDaysButton setImage:[UIImage imageNamed:@"icnArrowDown"] forState:UIControlStateNormal];
         
            if (holidayVO.num_decisionanterior == 0) {
                _holidaysPendingDaysHeight.constant = 0;
                _holidaysPendingTopConstraint.constant = 0;
                _holidaysPendingHeight.constant = 0;
                _holidaysPendingDaysTopConstraint.constant = -18;
            } else {
                float pendingDays =  holidayVO.num_decisionanterior;
                NSString *prependingDays = [NSString stringWithFormat:@"%.1f días", pendingDays];
                if ([prependingDays containsString:@".5"]) {
                    _holidaysPendingDaysLabel.text = [NSString stringWithFormat:@"%.1f días", pendingDays];
                } else {
                    _holidaysPendingDaysLabel.text = [NSString stringWithFormat:@"%.f días", pendingDays];
                }
            }
            
            if (holidayVO.num_diasautorizados > 0) {
                _holidaysScheduleHeight.constant = 15;
                _holidaysScheduleDaysHeight.constant = 15;
                
                [_holidayScheduleLabel setHidden:NO];
                [_hollidaysScheduleDaysLabel setHidden:NO];
                
                
                float autorizationDaysFloat =  holidayVO.num_diasautorizados;
                NSString *autorizationDays = [NSString stringWithFormat:@"%.1f días", autorizationDaysFloat];
                if ([autorizationDays containsString:@".5"]) {
                    _hollidaysScheduleDaysLabel.text = [NSString stringWithFormat:@"%.1f días", autorizationDaysFloat];
                } else {
                    _hollidaysScheduleDaysLabel.text = [NSString stringWithFormat:@"%.f días", autorizationDaysFloat];
                }
            } else {
                _infoViewHeight.constant = _infoViewHeight.constant - 15;
                if (_infoViewHeight.constant < 120) {
                    _infoViewHeight.constant = 120;
                }
            }
            
            
            if (holidayVO.num_diasporautorizar > 0) {
                _holidaysAutorizationHeight.constant = 15;
                _holidaysDaysAutorizationHeight.constant = 15;
                
                [_autorizationLabel setHidden:NO];
                [_holidaysDaysAutorization setHidden:NO];

                float autorizationDaysFloat =  holidayVO.num_diasporautorizar;
                NSString *autorizationDays = [NSString stringWithFormat:@"%.1f días", autorizationDaysFloat];
                if ([autorizationDays containsString:@".5"]) {
                    _holidaysDaysAutorization.text = [NSString stringWithFormat:@"%.1f días", autorizationDaysFloat];
                } else {
                    _holidaysDaysAutorization.text = [NSString stringWithFormat:@"%.f días", autorizationDaysFloat];
                }
            } else {
                _infoViewHeight.constant = _infoViewHeight.constant - 15;
                if (_infoViewHeight.constant < 120) {
                    _infoViewHeight.constant = 120;
                }
            }
            
            
            //            _instructionsMessage = [NSString stringWithFormat:@"%@", holidayVO.des_marca];
            
            float additionalDays =  holidayVO.num_adicionales;
            NSString *preAdditionalDays = [NSString stringWithFormat:@"%.1f días", additionalDays];
            if ([preAdditionalDays containsString:@".5"]) {
                _holidaysAddtiionalDaysLabel.text = [NSString stringWithFormat:@"%.1f días", additionalDays];
            } else {
                _holidaysAddtiionalDaysLabel.text = [NSString stringWithFormat:@"%.f días", additionalDays];
            }
            
            
            
            
            float totalDays =  holidayVO.num_adicionalesagregadas;
            NSString *preTotalDays = [NSString stringWithFormat:@"%.1f días", totalDays];
            if ([preTotalDays containsString:@".5"]) {
                _holidaysTotalDaysLabel.text = [NSString stringWithFormat:@"%.1f días", totalDays];
            } else {
                _holidaysTotalDaysLabel.text = [NSString stringWithFormat:@"%.f días", totalDays];
            }
            
    _holidayDateLabel.text = holidayVO.fec_primavacacional.length > 0 ? holidayVO.fec_primavacacional : @"";
    // El summary del gerente no trae fec_primavacacional; se consulta el endpoint legacy por num_empleado del colaborador.
    [self loadPrimaVacacionalForWorker];

    if (holidayVO.num_diasdirectivos > 0) {
        _directivosVisible = YES;
        [self setupDirectivosRowIfNeeded];
        float directivoDays = holidayVO.num_diasdirectivos;
        NSString *preDir = [NSString stringWithFormat:@"%.1f días", directivoDays];
        if ([preDir containsString:@".5"]) {
            _directivosDaysLabel.text = [NSString stringWithFormat:@"%.1f días", directivoDays];
        } else {
            _directivosDaysLabel.text = [NSString stringWithFormat:@"%.f días", directivoDays];
        }
    } else {
        _directivosVisible = NO;
    }

    _workerDates = holidayVO;
    dispatch_after(dispatch_time(DISPATCH_TIME_NOW, (int64_t)(1.0 * NSEC_PER_SEC)), dispatch_get_main_queue(), ^{
        [_infoView setHidden:NO];
        // Durante la espera visible del nuevo saldo el loader se mantiene (lo quita balanceRefreshed:).
        if (!(self.balancePolling && !self.balancePollingSilent)) {
            [hud dismiss];
        }
    });
}

-(void)setupDirectivosRowIfNeeded {
    if (_directivosRowSetup) return;
    _directivosRowSetup = YES;

    _directivosSeparator = [[UIView alloc] init];
    _directivosSeparator.translatesAutoresizingMaskIntoConstraints = NO;
    _directivosSeparator.backgroundColor = [UIColor colorNamed:@"Table_secundaryBackGroud"];
    _directivosSeparator.hidden = YES;
    [_infoView addSubview:_directivosSeparator];

    _directivosLabel = [[UILabel alloc] init];
    _directivosLabel.translatesAutoresizingMaskIntoConstraints = NO;
    _directivosLabel.text = @"Días adicionales por\nnomina directivo";
    _directivosLabel.numberOfLines = 2;
    _directivosLabel.font = [UIFont fontWithName:@"Circular-Book" size:12];
    _directivosLabel.hidden = YES;
    [_infoView addSubview:_directivosLabel];

    _directivosDaysLabel = [[UILabel alloc] init];
    _directivosDaysLabel.translatesAutoresizingMaskIntoConstraints = NO;
    _directivosDaysLabel.textAlignment = NSTextAlignmentRight;
    _directivosDaysLabel.font = [UIFont fontWithName:@"Circular-Book" size:12];
    _directivosDaysLabel.hidden = YES;
    [_infoView addSubview:_directivosDaysLabel];

    [NSLayoutConstraint activateConstraints:@[
        [_directivosSeparator.topAnchor constraintEqualToAnchor:_dateLabel.bottomAnchor constant:5],
        [_directivosSeparator.leadingAnchor constraintEqualToAnchor:_infoView.leadingAnchor constant:25],
        [_directivosSeparator.trailingAnchor constraintEqualToAnchor:_infoView.trailingAnchor constant:-20],
        [_directivosSeparator.heightAnchor constraintEqualToConstant:1],
        [_directivosLabel.topAnchor constraintEqualToAnchor:_directivosSeparator.bottomAnchor constant:8],
        [_directivosLabel.leadingAnchor constraintEqualToAnchor:_infoView.leadingAnchor constant:56],
        [_directivosLabel.widthAnchor constraintEqualToConstant:154],
        [_directivosDaysLabel.centerYAnchor constraintEqualToAnchor:_directivosLabel.centerYAnchor],
        [_directivosDaysLabel.trailingAnchor constraintEqualToAnchor:_infoView.trailingAnchor constant:-60],
        [_directivosDaysLabel.widthAnchor constraintEqualToConstant:55],
    ]];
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

-(void)closeModal {
    hud = [[YBHud alloc] initWithHudType:DGActivityIndicatorAnimationTypeBallBeat andText:@"Cargando"];
    [hud showInView:self.view animated:YES];
    [self connected];
}

#pragma mark - Espera del nuevo saldo (igual que Android)

static const NSTimeInterval kBalancePollInterval = 3.0;
static const NSTimeInterval kBalancePollVisible  = 15.0;
static const NSTimeInterval kBalancePollMax      = 180.0;

// Oracle aplica los días adicionales con una carga asíncrona: la API responde 200 antes de que cambie el saldo.
// Se consulta el resumen cada 3 s hasta ver el total esperado; 15 s con loader y después en segundo plano hasta 3 min.
-(void)additionalDaysAdded:(int)days {
    if (!self.lastSummaryVO || days == 0) {
        [self closeModal];
        return;
    }
    self.expectedHolidayDays = self.lastSummaryVO.num_diasvacaciones + days;
    self.balancePollStartedAt = [NSDate date];
    self.balancePolling = YES;
    self.balancePollingSilent = NO;
    [self closeModal];
}

-(void)balanceRefreshed:(WorkerHolidayVO *)holidayVO {
    BOOL applied = fabsf(holidayVO.num_diasvacaciones - self.expectedHolidayDays) < 0.01f;
    NSTimeInterval elapsed = -[self.balancePollStartedAt timeIntervalSinceNow];
    if (applied || elapsed >= kBalancePollMax) {
        self.balancePolling = NO;
        self.balancePollingSilent = NO;
        [hud dismiss];
        return;
    }
    if (!self.balancePollingSilent && elapsed >= kBalancePollVisible) {
        // Pasa a segundo plano: se quita el loader y se avisa una sola vez.
        self.balancePollingSilent = YES;
        [hud dismiss];
        [self presentViewController:[Alerts showNewAlertWithTitle:@"Atención" andMessage:@"Tu solicitud fue enviada y se encuentra en proceso. El cambio se reflejará en unos momentos." titleButton:@"Aceptar" setAcceptBlock:nil btnCancel:NO andSetCancel:nil errorCode:nil whitFontSize:0] animated:YES completion:nil];
    }
    [self scheduleBalanceRefresh];
}

-(void)scheduleBalanceRefresh {
    if (-[self.balancePollStartedAt timeIntervalSinceNow] >= kBalancePollMax) {
        self.balancePolling = NO;
        [hud dismiss];
        return;
    }
    __weak typeof(self) weakSelf = self;
    dispatch_after(dispatch_time(DISPATCH_TIME_NOW, (int64_t)(kBalancePollInterval * NSEC_PER_SEC)), dispatch_get_main_queue(), ^{
        // Si ya salió de la pantalla no se sigue consultando.
        if (!weakSelf || !weakSelf.balancePolling || !weakSelf.view.window) return;
        [weakSelf startService];
    });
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
                    self->_holidayDateLabel.text = bonusDate;
                    [self->_holidayDateLabel setHidden:NO];
                }
            } @catch (NSException *e) {
                NSLog(@"[PrimaVacacionalAdditional] Excepcion: %@", e);
            }
        });
    } errorBlock:^(id error) {
        NSLog(@"[PrimaVacacionalAdditional] Error: %@", error);
    }];
}

@end
