//
//  RequestForExpensesViewController.m
//  KokoTemplate
//
//  Created by Sergio on 4/1/19.
//  Copyright © 2019 Kokonut. All rights reserved.
//

#import "RequestForExpensesViewController.h"
#import "RequestInfoViewController.h"
#import "ControlDetailShortViewController.h"
#import "ControlDetailLongViewController.h"
#import "WorkerRequestWSFacade.h"
#import "ItineraryTableViewCell.h"
#import "ExtraPassangersTableViewCell.h"
#import "RequestDetailVO.h"
#import "ControlDetailShortViewController.h"
#import "ManagerRequestWSFacade.h"
#import "ReasonForRejectionViewController.h"

@interface RequestForExpensesViewController () <PushNavigationDelegate> {
    NSMutableDictionary *optionsData;
    NSMutableDictionary *optionsComplment;
    NSMutableDictionary *optionsDetail;
    NSMutableDictionary *originalData;
    NSMutableDictionary *originalDataComplement;
    NSMutableArray *itineraryItems;
    NSMutableArray *extraPassangersItems;
    NSMutableDictionary *requestDetailToSend;
    YBHud *hud;
    DeskChatViewController *action;
    AppDelegate *appDel;
}
@property (weak, nonatomic) IBOutlet UIButton *backButton;
@property (weak, nonatomic) IBOutlet UILabel *headerLabel;
@property (weak, nonatomic) IBOutlet UIView *headerView;
@property (weak, nonatomic) IBOutlet UIScrollView *mainScrollView;

@property (strong, nonatomic) IBOutlet UIView *mainContentView;

@property (weak, nonatomic) IBOutlet UIView *requestInfoView;
@property (weak, nonatomic) IBOutlet NSLayoutConstraint *requestInfoViewHeight;

@property (weak, nonatomic) IBOutlet UILabel *firstLabel;
@property (weak, nonatomic) IBOutlet UILabel *firstAmmountLabel;
@property (weak, nonatomic) IBOutlet UIButton *firstDetailButton;
@property (weak, nonatomic) IBOutlet NSLayoutConstraint *firstDetailButtonHeight;
@property (weak, nonatomic) IBOutlet NSLayoutConstraint *firstDetailToSecondLabel;
@property (weak, nonatomic) IBOutlet NSLayoutConstraint *firstToSecondLabelTopConstraint;
@property (weak, nonatomic) IBOutlet NSLayoutConstraint *secondAmmountToThirdConstraint;
@property (weak, nonatomic) IBOutlet UILabel *secondLabel;
@property (weak, nonatomic) IBOutlet NSLayoutConstraint *secondLabelHeight;
@property (weak, nonatomic) IBOutlet UILabel *secondAmmountLabel;
@property (weak, nonatomic) IBOutlet NSLayoutConstraint *secondAmmountLabelHeight;

@property (weak, nonatomic) IBOutlet UIButton *secondDetailButton;
@property (weak, nonatomic) IBOutlet NSLayoutConstraint *secondDetailButtonHeight;
@property (weak, nonatomic) IBOutlet NSLayoutConstraint *secondToThirdLabelConstainr;
@property (weak, nonatomic) IBOutlet NSLayoutConstraint *secondAmmountToThirdConstaint;

@property (weak, nonatomic) IBOutlet UIView *firstGrayLineView;

@property (weak, nonatomic) IBOutlet UILabel *thirdLabel;
@property (weak, nonatomic) IBOutlet NSLayoutConstraint *thirdLabelHeight;
@property (weak, nonatomic) IBOutlet UILabel *thirdAmmountLabel;
@property (weak, nonatomic) IBOutlet NSLayoutConstraint *thirdAmmountHeight;

@property (weak, nonatomic) IBOutlet UIButton *thirdDetailButton;
@property (weak, nonatomic) IBOutlet NSLayoutConstraint *thirdDetailButtonHeight;

@property (weak, nonatomic) IBOutlet NSLayoutConstraint *secondGrayLineToThirdLabelConstraint;
@property (weak, nonatomic) IBOutlet UIView *secondGrayLineView;

@property (weak, nonatomic) IBOutlet UIButton *reasonToTripButton;
@property (weak, nonatomic) IBOutlet UIButton *reasonToTripImage;
@property (weak, nonatomic) IBOutlet UIView *reasonToTravelView;
@property (weak, nonatomic) IBOutlet NSLayoutConstraint *reasonToTravelViewHeight;

@property (weak, nonatomic) IBOutlet UILabel *reasonToTravelTitleLabel;
@property (weak, nonatomic) IBOutlet UILabel *reasonToTravelDescriptionLabel;
@property (weak, nonatomic) IBOutlet UITextView *reasonToTravelTextView;

@property (weak, nonatomic) IBOutlet UIButton *itineraryButton;
@property (weak, nonatomic) IBOutlet UIButton *itineraryImageButton;

@property (weak, nonatomic) IBOutlet UIView *itineraryView;
@property (weak, nonatomic) IBOutlet NSLayoutConstraint *itineraryViewHeight;

@property (weak, nonatomic) IBOutlet UILabel *itineraryTitleLabel;
@property (weak, nonatomic) IBOutlet UITableView *itineraryTableView;
@property (weak, nonatomic) IBOutlet UILabel *numberOfNightsLabel;
@property (weak, nonatomic) IBOutlet NSLayoutConstraint *reasononToTravelButtonHeight;
@property (weak, nonatomic) IBOutlet NSLayoutConstraint *extraPassangersButtonHeight;
@property (weak, nonatomic) IBOutlet NSLayoutConstraint *itineraryButtonHeight;
@property (weak, nonatomic) IBOutlet NSLayoutConstraint *itineraryTitleLabelHeight;
@property (weak, nonatomic) IBOutlet NSLayoutConstraint *commentsSubHeight;
@property (weak, nonatomic) IBOutlet NSLayoutConstraint *commentsSubManagerHeight;


@property (weak, nonatomic) IBOutlet UIButton *extraPassengersButton;
@property (weak, nonatomic) IBOutlet UIButton *extraPassengersImageButton;
@property (weak, nonatomic) IBOutlet UIView *extraPassengersView;
@property (weak, nonatomic) IBOutlet NSLayoutConstraint *extraPassenfersViewHeight;
@property (weak, nonatomic) IBOutlet UITableView *extraPassengersTableView;

@property (weak, nonatomic) IBOutlet UIView *lodgingView;
@property (weak, nonatomic) IBOutlet UILabel *typeOfLodgingLabel;
@property (weak, nonatomic) IBOutlet UIView *lodgingGrayLine;
@property (weak, nonatomic) IBOutlet UILabel *commentsLabel;
@property (weak, nonatomic) IBOutlet UILabel *commentsWorkerLabel;
@property (weak, nonatomic) IBOutlet UILabel *commentsManagerLabel;
@property (weak, nonatomic) IBOutlet UILabel *commentsManagerRequiredLabel;

@property (weak, nonatomic) IBOutlet UITextView *workersTextView;
@property (weak, nonatomic) IBOutlet UITextView *managerTextView;
@property (weak, nonatomic) IBOutlet UITextView *additionalTextView;

@property (weak, nonatomic) IBOutlet UIButton *cancelLodgingButton;
@property (weak, nonatomic) IBOutlet UIButton *okLodgingButton;

@property (weak, nonatomic) IBOutlet NSLayoutConstraint *rejectViewHeight;
@property (weak, nonatomic) IBOutlet UIButton *rejectMotiveButton;
@property (weak, nonatomic) IBOutlet UIButton *rejectMotiveImageButton;
@property (weak, nonatomic) IBOutlet UILabel *rejectCommentLabel;
@property (weak, nonatomic) IBOutlet UIView *rejectGrayLine;
@property (weak, nonatomic) IBOutlet UIButton *chatButton;
@property (weak, nonatomic) IBOutlet UIImageView *notificationBadgeZendesk;

@property (strong, nonatomic) RequestInfoViewController *infoView;
@property (strong, nonatomic) NSString *requestType;
@property (nonatomic, assign) int shortViewSize;

@property (nonatomic) BOOL checkReject;
@property (nonatomic) BOOL checkReasonTravelOpen;
@property (nonatomic) BOOL checkItineraryOpen;
@property (nonatomic) BOOL checkPassengers;
@property (nonatomic) BOOL fromEdit;
@property (strong, nonatomic) NSString *nightsNumber;

@property (nonatomic, assign) int ammountSize;
@property (nonatomic, assign) int travelSize;
@property (nonatomic, assign) int itineraySize;
@property (nonatomic, assign) int extraSize;
@property (nonatomic, assign) int lodgeSize;
@property (nonatomic, assign) int rejectSize;
@property (nonatomic, assign) int managerSize;

#define ACCEPTABLE_CHARACTERS @" ABCDEFGHIJKLMNOPQRSTUVWXYZabcdefghijklmnopqrstuvwxyz0123456789,.;:"

@end

@implementation RequestForExpensesViewController

//DETALLE DE SOLICITUD, COLABORADOR O GERENTE.

- (void)viewDidLoad {
    [super viewDidLoad];
    appDel = (AppDelegate*) [UIApplication sharedApplication].delegate;
    appDel.delegateForNavigation = self;
    action = [[DeskChatViewController alloc]init];
    hud = [[YBHud alloc] initWithHudType:DGActivityIndicatorAnimationTypeBallBeat andText:@"Cargando"];
    [hud showInView:self.view animated:YES];
    _shortViewSize = 0;
    //    _section = 1383;
    itineraryItems = [[NSMutableArray alloc] init];
    extraPassangersItems = [[NSMutableArray alloc] init];
    optionsData = [[NSMutableDictionary alloc] init];
    _infoView = [[RequestInfoViewController alloc] init];
    requestDetailToSend = [[NSMutableDictionary alloc] init];
    optionsComplment = [[NSMutableDictionary alloc] init];
    optionsDetail = [[NSMutableDictionary alloc] init];
    originalData = [[NSMutableDictionary alloc] init];
    originalDataComplement = [[NSMutableDictionary alloc] init];
    _additionalTextView.autocorrectionType = UITextAutocorrectionTypeYes;
    _additionalTextView.autocorrectionType = UITextAutocorrectionTypeNo;
    _ammountSize = 0;
    _travelSize = 0;
    _itineraySize = 0;
    _extraSize = 0;
    _lodgeSize = 0;
    _rejectSize = 0;
    _managerSize = 0;
    //    _infoView.controlLabel.text = [NSString stringWithFormat:@"%d", _workerVO.CLV_CONTROL];
    //    _infoView.startDateLabel.text = [NSString stringWithFormat:@"%@", _workerVO.fec_salida];
    //    _infoView.endDateLabel.text = [NSString stringWithFormat:@"%@", _workerVO.fec_regreso];
    //    _infoView.statusLabel.text = [NSString stringWithFormat:@"%@", _workerVO.status];
    _additionalTextView.delegate = self;
    UIFont *font = _headerLabel.font;
    _headerLabel.font = [font fontWithSize:16];
    NSString *requestString = [NSString stringWithFormat:@"%d", _workerVO.tipo];
    if (_workerVO.tipo != 1) {
        if ([_option isEqualToString:@"4"]) {
            _headerLabel.text = @"Solicitud de gastos";
            _requestType = @"Gastos";
            [self complementAmmountViewHide];
        } else {
            _headerLabel.text = @"Mi control";
            _requestType = @"Control";
        }
    } else {
        _headerLabel.text = @"Solicitud de complemento";
        _requestType = @"Complemento";
    }
    
    _itineraryTableView.delegate = self;
    _itineraryTableView.dataSource = self;
    _itineraryTableView.tableFooterView = [[UIView alloc] init];
    _extraPassengersTableView.delegate = self;
    _extraPassengersTableView.dataSource = self;
    _extraPassengersTableView.tableFooterView = [[UIView alloc] init];
    [_okLodgingButton setUserInteractionEnabled:NO];
    UIGestureRecognizer *tapper;
    tapper = [[UITapGestureRecognizer alloc]
              initWithTarget:self action:@selector(handleSingleTap:)];
    tapper.cancelsTouchesInView = NO;
    [self.view addGestureRecognizer:tapper];
    //    if ([_pending isEqualToString:@"1"]) {
    //        [self lodgingShowView];
    //    } else {
    ////        _section = _section - 444;
    //        [self lodgingHideView];
    //    }
    int manager = [SimplePersistance GetUserInfo].EsGte;
    int substitute = [SimplePersistance GetUserInfo].EsSuplente;
    if (((manager != 1 && manager !=0) || (substitute != 1 && substitute !=0)) || _workerFlow == YES) {
        [_okLodgingButton setHidden:YES];
        [_cancelLodgingButton setHidden:YES];
        [_commentsManagerRequiredLabel setHidden:YES];
        [_additionalTextView setHidden:YES];
        if ([_option isEqualToString:@"4"] && _workerVO.tipo != 1) {
            _firstLabel.text = @"Monto solicitado";
            NSString *import = _workerVO.importe;
            _firstAmmountLabel.text = [NSString stringWithFormat:@"$%@", import];
            _secondLabelHeight.constant = 0;
            _secondDetailButtonHeight.constant = 0;
            _secondAmmountToThirdConstraint.constant = 0;
            _secondToThirdLabelConstainr.constant = 0;
            _secondGrayLineToThirdLabelConstraint.constant = 0;
            _managerSize = 550;
        } else {
            NSString *import = _workerVO.importe;
            _firstAmmountLabel.text = [NSString stringWithFormat:@"$%@", import];
            _firstLabel.text = @"Total autorizado";
            [_firstDetailButton setHidden:YES];
            _managerSize = 400;
        }
        [_commentsManagerLabel setHidden:YES];
        [_managerTextView setHidden:YES];
    } else {
        if ([_option isEqualToString:@"4"]) {
            _firstLabel.text = @"Monto solicitado";
            _ammountSize = 150;
        } else {
            _firstLabel.text = @"Total autorizado";
            [_firstDetailButton setHidden:YES];
            _secondLabel.text = @"Total comprobado";
            _ammountSize = 120;
        }
        NSString *import = _workerVO.importe;
        _firstAmmountLabel.text = [NSString stringWithFormat:@"$%@", import];
    }
    [self heightScroll];
    [self connected];
    // Do any additional setup after loading the view from its nib.
}

- (void)viewWillAppear:(BOOL)animated {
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
    [_mainScrollView addSubview:_mainContentView];
    [_mainContentView setFrame:CGRectMake(0, 0, self.view.frame.size.width, _mainContentView.frame.size.height)];
    [self heightScroll];
    _requestInfoView.layer.cornerRadius = 5;
    [_requestInfoView addSubview:_infoView.view];
    [self registerForKeyboardNotifications];
    //    if (_normalViewOn == YES) {
    ////        [_withdrawScroll setContentSize:CGSizeMake(self.view.frame.size.width, self.contentView.frame.size.height - 130)];
    //    } else {
    //
    //    }
    _okLodgingButton.layer.cornerRadius = 5;
    _cancelLodgingButton.layer.cornerRadius = 5;
    _additionalTextView.layer.cornerRadius = 5;
    //_headerView.layer.shadowColor = [UIColor colorWithRed:0.0f / 255.0f green:32.0f / 255.0f blue:56.0f / 255.0f alpha:0.60f].CGColor;
    _headerView.layer.shadowOffset = CGSizeMake(1, 2);
    _headerView.layer.shadowOpacity = 0.5;
    _headerView.layer.shadowRadius = 5;
}

#pragma mark - IBActions
//ACCIONES DE BOTONES
- (IBAction)backAction:(id)sender {
    [self.navigationController popViewControllerAnimated:YES];
}

- (IBAction)firstDetailAction:(id)sender {
    if ([_option isEqualToString:@"4"]) {
        ControlDetailShortViewController *navigation = [[ControlDetailShortViewController alloc]initWithNibName:@"ControlDetailShortViewController" bundle:[NSBundle mainBundle]];
        if (_fromEdit == YES) {
            if (_workerVO.tipo == 1) {
                navigation.data = optionsDetail;
                navigation.typeRequest = 1;
                navigation.complementOn = YES;
                navigation.requestString = @"monto";
                //                navigation.data = optionsData;
                navigation.originalData = originalData;
            } else {
                navigation.data = requestDetailToSend;
                navigation.complementOn = NO;
                navigation.requestString = @"monto";
                navigation.originalData = originalData;
            }
            
        } else {
            if (_workerVO.tipo == 1) {
                navigation.data = optionsDetail;
                navigation.typeRequest = 1;
                navigation.complementOn = YES;
                navigation.requestString = @"monto";
            } else {
                navigation.data = optionsData;
                navigation.complementOn = NO;
                navigation.requestString = @"monto";
                navigation.originalData = originalData;
            }
        }
        
        navigation.workerFlow = _workerFlow;
        navigation.delegate = self;
        navigation.status = _status;
        navigation.option = _option;
        //        NSString *requestString = [NSString stringWithFormat:@"%@", _workerVO.des_solicitud];
        //        navigation.requestString = requestString;
        [self.navigationController pushViewController:navigation animated:YES];
    } else {
        ControlDetailLongViewController *navigation = [[ControlDetailLongViewController alloc]initWithNibName:@"ControlDetailLongViewController" bundle:[NSBundle mainBundle]];
        navigation.data = optionsData;
        [self.navigationController pushViewController:navigation animated:YES];
    }
}

- (IBAction)secondDetailAction:(id)sender {
    if ([_option isEqualToString:@"4"]) {
        ControlDetailShortViewController *navigation = [[ControlDetailShortViewController alloc]initWithNibName:@"ControlDetailShortViewController" bundle:[NSBundle mainBundle]];
        if (_fromEdit == YES) {
            if (_workerVO.tipo == 1) {
                int manager = [SimplePersistance GetUserInfo].EsGte;
                int substitute = [SimplePersistance GetUserInfo].EsSuplente;
                if ((manager == 1 || substitute == 1) && _workerVO.tipo == 1) {
                    navigation.originalData = originalDataComplement;
                    navigation.data = requestDetailToSend;
                } else {
                    navigation.data = optionsComplment;
                    navigation.originalData = originalData;
                }
                
                navigation.complementOn = YES;
                navigation.requestString = @"complemento";
                navigation.typeRequest = 1;
                
            } else {
                navigation.data = requestDetailToSend;
                navigation.originalData = originalData;
            }
        } else {
            if (_workerVO.tipo == 1) {
                int manager = [SimplePersistance GetUserInfo].EsGte;
                int substitute = [SimplePersistance GetUserInfo].EsSuplente;
                if ((manager == 1 || substitute == 1) && _workerVO.tipo == 1) {
                    navigation.originalData = originalDataComplement;
                    navigation.data = optionsComplment;
                } else {
                    navigation.data = optionsComplment;
                    navigation.originalData = originalData;
                }
                
                navigation.complementOn = YES;
                navigation.requestString = @"complemento";
                navigation.typeRequest = 1;
                
            } else {
                navigation.data = optionsData;
                navigation.originalData = originalData;
            }
        }
        
        navigation.workerFlow = _workerFlow;
        navigation.delegate = self;
        navigation.status = _status;
        navigation.option = _option;
        //        NSString *requestString = [NSString stringWithFormat:@"%@", _workerVO.des_solicitud];
        [self.navigationController pushViewController:navigation animated:YES];
    } else {
        ControlDetailLongViewController *navigation = [[ControlDetailLongViewController alloc]initWithNibName:@"ControlDetailLongViewController" bundle:[NSBundle mainBundle]];
        navigation.data = optionsData;
        [self.navigationController pushViewController:navigation animated:YES];
    }
}

- (IBAction)thirdDetailAction:(id)sender {
    if ([_option isEqualToString:@"4"]) {
        ControlDetailShortViewController *navigation = [[ControlDetailShortViewController alloc]initWithNibName:@"ControlDetailShortViewController" bundle:[NSBundle mainBundle]];
        if (_fromEdit == YES) {
            navigation.data = requestDetailToSend;
        } else {
            navigation.data = optionsData;
        }
        navigation.originalData = originalData;
        navigation.workerFlow = _workerFlow;
        navigation.data = optionsData;
        navigation.delegate = self;
        navigation.status = _status;
        navigation.option = _option;
        NSString *requestString = [NSString stringWithFormat:@"%@", _workerVO.des_solicitud];
        navigation.requestString = requestString;
        [self.navigationController pushViewController:navigation animated:YES];
    } else {
        ControlDetailLongViewController *navigation = [[ControlDetailLongViewController alloc]initWithNibName:@"ControlDetailLongViewController" bundle:[NSBundle mainBundle]];
        navigation.data = optionsData;
        [self.navigationController pushViewController:navigation animated:YES];
    }
}


- (IBAction)reasonToTravelAction:(id)sender {
    if (_checkReasonTravelOpen != YES) {
        [self reasonTotTravelShowView];
        _checkReasonTravelOpen = YES;
        [_reasonToTripImage setImage:[UIImage imageNamed:@"icnArrowUp"] forState:UIControlStateNormal];
    } else {
        [_reasonToTripImage setImage:[UIImage imageNamed:@"icnArrowDown"] forState:UIControlStateNormal];
        [self reasonTotTravelHideView];
        _checkReasonTravelOpen = NO;
    }
    [self.view setNeedsDisplay];
}

- (IBAction)reasonToTravelImageAction:(id)sender {
    if (_checkReasonTravelOpen != YES) {
        [self reasonTotTravelShowView];
        _checkReasonTravelOpen = YES;
        [_reasonToTripImage setImage:[UIImage imageNamed:@"icnArrowUp"] forState:UIControlStateNormal];
    } else {
        [_reasonToTripImage setImage:[UIImage imageNamed:@"icnArrowDown"] forState:UIControlStateNormal];
        [self reasonTotTravelHideView];
        _checkReasonTravelOpen = NO;
    }
    [self.view setNeedsDisplay];
}

- (IBAction)itineraryAction:(id)sender {
    if (_checkItineraryOpen != YES) {
        [self itineraryShowView];
        _checkItineraryOpen = YES;
        [_itineraryImageButton setImage:[UIImage imageNamed:@"icnArrowUp"] forState:UIControlStateNormal];
    } else {
        [self itineraryHideView];
        _checkItineraryOpen = NO;
        [_itineraryImageButton setImage:[UIImage imageNamed:@"icnArrowDown"] forState:UIControlStateNormal];
    }
    [self.view setNeedsDisplay];
}

- (IBAction)itineraryImageAction:(id)sender {
    if (_checkItineraryOpen != YES) {
        [self itineraryShowView];
        _checkItineraryOpen = YES;
        [_itineraryImageButton setImage:[UIImage imageNamed:@"icnArrowUp"] forState:UIControlStateNormal];
    } else {
        [self itineraryHideView];
        _checkItineraryOpen = NO;
        [_itineraryImageButton setImage:[UIImage imageNamed:@"icnArrowDown"] forState:UIControlStateNormal];
    }
    [self.view setNeedsDisplay];
}

- (IBAction)extraPassengersAction:(id)sender {
    if (_checkPassengers != YES) {
        [self extraPassengersShowView];
        _checkPassengers = YES;
        [_extraPassengersImageButton setImage:[UIImage imageNamed:@"icnArrowUp"] forState:UIControlStateNormal];
        //        _section = _section + 226;
    } else {
        [self extraPassengersHideView];
        _checkPassengers = NO;
        [_extraPassengersImageButton setImage:[UIImage imageNamed:@"icnArrowDown"] forState:UIControlStateNormal];
        //        _section = _section - 226;
    }
    [self.view setNeedsDisplay];
}

- (IBAction)extraPassengersImageAction:(id)sender {
    if (_checkPassengers != YES) {
        [self extraPassengersShowView];
        _checkPassengers = YES;
        [_extraPassengersImageButton setImage:[UIImage imageNamed:@"icnArrowUp"] forState:UIControlStateNormal];
        //        _section = _section + 226;
    } else {
        [self extraPassengersHideView];
        _checkPassengers = NO;
        [_extraPassengersImageButton setImage:[UIImage imageNamed:@"icnArrowDown"] forState:UIControlStateNormal];
        //        _section = _section - 226;
    }
    [self.view setNeedsDisplay];
}

- (IBAction)cancelLodgingAction:(id)sender {
    ReasonForRejectionViewController *navigation = [[ReasonForRejectionViewController alloc]initWithNibName:@"ReasonForRejectionViewController" bundle:[NSBundle mainBundle]];
    navigation.workerVO = _workerVO;
    NSString *comments = _additionalTextView.text;
    navigation.managerComments = comments;
    [self.navigationController pushViewController:navigation animated:YES];
}

- (IBAction)okLodgingAction:(id)sender {
    hud = [[YBHud alloc] initWithHudType:DGActivityIndicatorAnimationTypeBallBeat andText:@"Cargando"];
    [hud showInView:self.view animated:YES];
    NSMutableArray *dataSend;
    NSMutableArray *sendArray;
    sendArray = [[NSMutableArray alloc] init];
    
    if (_fromEdit == YES) {
        if (_workerVO.tipo == 1) {
            dataSend = [requestDetailToSend objectForKey:@"VerDetallesComplemento"];
        } else {
            dataSend = [requestDetailToSend objectForKey:@"GastoAutorizado"];
        }
    } else {
        if (_workerVO.tipo == 1) {
            dataSend = [optionsComplment objectForKey:@"VerDetallesComplemento"];
        } else {
            dataSend = [optionsData objectForKey:@"GastoAutorizado"];
        }
        
    }
    
    NSString *transport;
    NSString *lodge;
    NSString *food;
    NSString *taxi;
    NSString *laundry;
    NSString *others;
    NSString *plain;
    NSString *total;
    NSNumberFormatter *f = [[NSNumberFormatter alloc] init];
    f.numberStyle = NSNumberFormatterDecimalStyle;
    for(int i=0;i<dataSend.count;i++) {
        NSMutableDictionary *sendDict;
        sendDict = [[NSMutableDictionary alloc] init];
        RequestDetailVO *detailsVO = [[RequestDetailVO alloc] init];
        detailsVO = [Parser tryParseData:dataSend[i] toObjectOfClass:[RequestDetailVO class]];
        if ([detailsVO.des_tipoGasto containsString:@"TRANSPORTE"]) {
            transport = detailsVO.imp_total;
            if ([transport isEqualToString:@"0.00"]) {
                transport = @"0";
            } else {
                transport = [transport stringByReplacingOccurrencesOfString:@"," withString:@""];
                transport = [transport stringByReplacingOccurrencesOfString:@"." withString:@""];
                transport = [transport stringByReplacingOccurrencesOfString:@"$" withString:@""];
            }
                      
            [sendDict setObject:[NSNumber numberWithInteger:detailsVO.idu_tipoGasto] forKey:@"idu_tipoGasto"];
            [sendDict setObject:[f numberFromString:transport]  forKey:@"imp_total"];
            
            [sendArray addObject:sendDict];
        } else if ([detailsVO.des_tipoGasto containsString:@"HOSPEDAJE"]) {
            lodge = detailsVO.imp_total;
            if ([lodge isEqualToString:@"0.00"]) {
                lodge = @"0";
            } else {
                lodge = [lodge stringByReplacingOccurrencesOfString:@"," withString:@""];
                lodge = [lodge stringByReplacingOccurrencesOfString:@"." withString:@""];
                lodge = [lodge stringByReplacingOccurrencesOfString:@"$" withString:@""];
            }
            [sendDict setObject:[NSNumber numberWithInteger:detailsVO.idu_tipoGasto] forKey:@"idu_tipoGasto"];
            [sendDict setObject:[f numberFromString:lodge] forKey:@"imp_total"];
            [sendArray addObject:sendDict];
        } else if ([detailsVO.des_tipoGasto containsString:@"ALIMENTACION"]) {
            food  = detailsVO.imp_total;
            if ([food isEqualToString:@"0.00"]) {
                food = @"0";
            } else {
                food = [food stringByReplacingOccurrencesOfString:@"," withString:@""];
                food = [food stringByReplacingOccurrencesOfString:@"." withString:@""];
                food = [food stringByReplacingOccurrencesOfString:@"$" withString:@""];
            }
            [sendDict setObject:[NSNumber numberWithInteger:detailsVO.idu_tipoGasto] forKey:@"idu_tipoGasto"];
            [sendDict setObject:[f numberFromString:food] forKey:@"imp_total"];
            [sendArray addObject:sendDict];
        } else if ([detailsVO.des_tipoGasto containsString:@"TAXI"]) {
            taxi = detailsVO.imp_total;
            if ([taxi isEqualToString:@"0.00"]) {
                taxi = @"0";
            } else {
                taxi = [taxi stringByReplacingOccurrencesOfString:@"," withString:@""];
                taxi = [taxi stringByReplacingOccurrencesOfString:@"." withString:@""];
                taxi = [taxi stringByReplacingOccurrencesOfString:@"$" withString:@""];
            }
            [sendDict setObject:[NSNumber numberWithInteger:detailsVO.idu_tipoGasto] forKey:@"idu_tipoGasto"];
            [sendDict setObject:[f numberFromString:taxi]  forKey:@"imp_total"];
            [sendArray addObject:sendDict];
        } else if ([detailsVO.des_tipoGasto containsString:@"LAVANDERIA"]) {
            laundry = detailsVO.imp_total;
            if ([laundry isEqualToString:@"0.00"]) {
                laundry = @"0";
            } else {
                laundry = [laundry stringByReplacingOccurrencesOfString:@"," withString:@""];
                laundry = [laundry stringByReplacingOccurrencesOfString:@"." withString:@""];
                laundry = [laundry stringByReplacingOccurrencesOfString:@"$" withString:@""];
            }
            [sendDict setObject:[NSNumber numberWithInteger:detailsVO.idu_tipoGasto] forKey:@"idu_tipoGasto"];
            [sendDict setObject:[f numberFromString:laundry] forKey:@"imp_total"];
            [sendArray addObject:sendDict];
        } else if ([detailsVO.des_tipoGasto containsString:@"OTROS"]) {
            others = detailsVO.imp_total;
            if ([others isEqualToString:@"0.00"]) {
                others = @"0";
            } else {
                others = [others stringByReplacingOccurrencesOfString:@"," withString:@""];
                others = [others stringByReplacingOccurrencesOfString:@"." withString:@""];
                others = [others stringByReplacingOccurrencesOfString:@"$" withString:@""];
            }
            [sendDict setObject:[NSNumber numberWithInteger:detailsVO.idu_tipoGasto] forKey:@"idu_tipoGasto"];
            [sendDict setObject:[f numberFromString:others] forKey:@"imp_total"];
            [sendArray addObject:sendDict];
        } else if ([detailsVO.des_tipoGasto containsString:@"AVION"]) {
            plain = detailsVO.imp_total;
            if ([plain isEqualToString:@"0.00"]) {
                plain = @"0";
            } else {
                plain = [plain stringByReplacingOccurrencesOfString:@"," withString:@""];
                plain = [plain stringByReplacingOccurrencesOfString:@"." withString:@""];
                plain = [plain stringByReplacingOccurrencesOfString:@"$" withString:@""];
            }
            [sendDict setObject:[NSNumber numberWithInteger:detailsVO.idu_tipoGasto] forKey:@"idu_tipoGasto"];
            [sendDict setObject:[f numberFromString:plain] forKey:@"imp_total"];
            [sendArray addObject:sendDict];
        } else {
            total = detailsVO.imp_total;
            if ([total isEqualToString:@"0.00"]) {
                total = @"0";
            } else {
                total = [total stringByReplacingOccurrencesOfString:@"," withString:@""];
                total = [total stringByReplacingOccurrencesOfString:@"." withString:@""];
                total = [total stringByReplacingOccurrencesOfString:@"$" withString:@""];
            }
            [sendDict setObject:[NSNumber numberWithInteger:detailsVO.idu_tipoGasto] forKey:@"idu_tipoGasto"];
            [sendDict setObject:[f numberFromString:total] forKey:@"imp_total"];
            [sendArray addObject:sendDict];
        }
    }
    
    if (plain == nil) {
        plain = @"0";
    }
    
    NSString *idGerente = [NSString stringWithFormat:@"%d", [SimplePersistance GetUserInfo].cliente];
    NSString *clv;
    if (_workerVO.tipo == 1) {
        clv = @"1";
    } else {
        clv = @"";
    }
    
    [self managerRequest:[NSString stringWithFormat:@"%d", _workerVO.numeviajero] option:@"8" statusCode:@"2" requestCode:[NSString stringWithFormat:@"%d", _workerVO.numSolicitud] managerNumber:idGerente controlNumber:@"0" comments:[NSString stringWithFormat:@"COLABORADOR:%@ GERENTE:%@", _workersTextView.text,_additionalTextView.text] rejectComment:@"" ammountAirPlane:plain ammountTravel:transport ammountLodging:lodge ammountFood:food ammountTaxi:taxi ammountLaundry:laundry ammountOthers:others ammountTotal:total typeCode:clv managerCapture:sendArray];
}

- (IBAction)rejectCommentAction:(id)sender {
    if (_checkReject != YES) {
        _checkReject = YES;
        _rejectViewHeight.constant = 145;
        [self rejectViewShow];
        [_rejectCommentLabel setHidden:NO];
        [_rejectMotiveImageButton setImage:[UIImage imageNamed:@"icnArrowUp"] forState:UIControlStateNormal];
    } else {
        _checkReject = NO;
        _rejectViewHeight.constant = 33;
        [self rejectViewHide];
        [_rejectCommentLabel setHidden:YES];
        [_rejectMotiveImageButton setImage:[UIImage imageNamed:@"icnArrowDown"] forState:UIControlStateNormal];
    }
}

- (IBAction)rejectCommentImageAction:(id)sender {
    if (_checkReject != YES) {
        _checkReject = YES;
        _rejectViewHeight.constant = 145;
        [self rejectViewShow];
        [_rejectCommentLabel setHidden:NO];
        [_rejectMotiveImageButton setImage:[UIImage imageNamed:@"icnArrowUp"] forState:UIControlStateNormal];
    } else {
        _checkReject = NO;
        _rejectViewHeight.constant = 33;
        [self rejectViewHide];
        [_rejectCommentLabel setHidden:YES];
        [_rejectMotiveImageButton setImage:[UIImage imageNamed:@"icnArrowDown"] forState:UIControlStateNormal];
    }
}

- (IBAction)chatButtonAction:(id)sender {
    action.delegate = self;
    [action startZendeskChat:self department:@"Gastos de viaje gerente detalle"];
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

#pragma mark - ViewsConfig
-(void)heightScroll {
    [_mainScrollView setContentSize:CGSizeMake(self.view.frame.size.width, self.mainContentView.frame.size.height - _managerSize  - _ammountSize - _travelSize - _itineraySize - _extraSize - _lodgeSize -_rejectSize)];
}
-(void)requestInfoViewDetail {
    _requestInfoViewHeight.constant = 128;
    
}

-(void)rejectViewShow {
    _rejectSize = 0;
    [self heightScroll];
}

-(void)rejectViewHide {
    _rejectSize = 145;
    [self heightScroll];
}

-(void)workerRequestView {
    _firstToSecondLabelTopConstraint.constant = 11;
    _firstDetailButtonHeight.constant = 0;
    _firstDetailToSecondLabel.constant = 0;
    _secondLabelHeight.constant = 19;
    _secondDetailButtonHeight.constant = 0;
    _secondAmmountToThirdConstraint.constant = 15;
    _secondToThirdLabelConstainr.constant = 18;
}

-(void)pendentWorkersRequestView {
    [_thirdLabel setHidden:YES];
    _thirdLabelHeight.constant = 0;
    [_thirdAmmountLabel setHidden:YES];
    _thirdAmmountHeight.constant = 0;
    _thirdDetailButtonHeight.constant = 0;
    _secondGrayLineToThirdLabelConstraint.constant = 0;
    [_secondGrayLineView setHidden:YES];
    [_thirdDetailButton setHidden:YES];
}

-(void)reasonTotTravelHideView {
    [_reasonToTravelView setHidden:YES];
    _reasonToTravelViewHeight.constant = 0;
    _travelSize = 203;
    [self heightScroll];
}

-(void)reasonTotTravelShowView {
    [_reasonToTravelView setHidden:NO];
    _reasonToTravelViewHeight.constant = 203;
    _travelSize = 0;
    [self heightScroll];
}

-(void)itineraryHideView {
    [_itineraryView setHidden:YES];
    _itineraryViewHeight.constant = 0;
    int newSize = (int)itineraryItems.count * 54;
    _itineraySize = 130 + newSize;
    [self heightScroll];
}

-(void)itineraryShowView {
    [_itineraryView setHidden:NO];
    int newSize = (int)itineraryItems.count * 54;
    _itineraryViewHeight.constant = 130 + newSize;
    _itineraySize = -130 - newSize;
    [self heightScroll];
}

-(void)extraPassengersHideView {
    [_extraPassengersView setHidden:YES];
    _extraPassenfersViewHeight.constant = 0;
    _extraSize = 250;
    [self heightScroll];
}

-(void)extraPassengersShowView {
    [_extraPassengersView setHidden:NO];
    _extraPassangersButtonHeight.constant = 24;
    _extraPassenfersViewHeight.constant = 226;
    _extraSize = 0;
    [self heightScroll];
}

-(void)lodgingHideView {
    [_lodgingView setHidden:YES];
    _lodgeSize = 600;
    [self heightScroll];
}

-(void)lodgingShowView {
    [_lodgingView setHidden:NO];
    _lodgeSize = 0;
    [self heightScroll];
}

-(void)complementAmmountViewHide {
    _secondLabelHeight.constant = 0;
    _secondAmmountLabelHeight.constant = 0;
    _secondDetailButtonHeight.constant = 0;
    [_secondDetailButton setHidden:YES];
    _thirdLabelHeight.constant = 0;
    _thirdAmmountHeight.constant = 0;
    _thirdDetailButtonHeight.constant = 0;
    [_thirdDetailButton setHidden:YES];
}

//TEXTFIELD DELEGATE

- (BOOL)textView:(UITextView *)textView shouldChangeTextInRange:(NSRange)range replacementText:(NSString *)text {
    if ([textView isFirstResponder]) {
        if ([[[textView textInputMode] primaryLanguage] isEqualToString:@"emoji"] || ![[textView textInputMode] primaryLanguage]) {
            return NO;
        } else {
            
            NSCharacterSet *cs = [[NSCharacterSet characterSetWithCharactersInString:ACCEPTABLE_CHARACTERS] invertedSet];
            NSString *filtered = [[text componentsSeparatedByCharactersInSet:cs] componentsJoinedByString:@""];
            
            if ([text isEqualToString:filtered]) {
                // Uppercase for string which you need
                textView.text = [textView.text stringByReplacingCharactersInRange:range withString:[text uppercaseString]];
                return NO;
            } else {
                text = @"";
                return NO;
            }
        }
        
    }
    return NO;
}

- (void)registerForKeyboardNotifications
{
    [[NSNotificationCenter defaultCenter] addObserver:self
                                             selector:@selector(keyboardWasShown:)
                                                 name:UIKeyboardDidShowNotification object:nil];
    [[NSNotificationCenter defaultCenter] addObserver:self
                                             selector:@selector(keyboardWillBeHidden:)
                                                 name:UIKeyboardWillHideNotification object:nil];
}

- (void)keyboardWasShown:(NSNotification*)aNotification
{
    NSDictionary* info = [aNotification userInfo];
    CGSize kbSize = [[info objectForKey:UIKeyboardFrameBeginUserInfoKey] CGRectValue].size;
    UIEdgeInsets contentInsets = UIEdgeInsetsMake(0.0, 0.0, kbSize.height + 15, 0.0);
    _mainScrollView.contentInset = contentInsets;
    _mainScrollView.scrollIndicatorInsets = contentInsets;
    
    // If active text field is hidden by keyboard, scroll it so it's visible
    // Your application might not need or want this behavior.
    CGRect aRect = self.view.frame;
    aRect.size.height -= kbSize.height;
    /*if (!CGRectContainsPoint(aRect, activeField.frame.origin) ) {
     CGPoint scrollPoint = CGPointMake(0.0, activeField.frame.origin.y-kbSize.height);
     [ self.scrollView setContentOffset:scrollPoint animated:YES];
     }*/
}


// Called when the UIKeyboardWillHideNotification is sent
- (void)keyboardWillBeHidden:(NSNotification*)aNotification
{
    UIEdgeInsets contentInsets = UIEdgeInsetsZero;
    _mainScrollView.contentInset = contentInsets;
    _mainScrollView.scrollIndicatorInsets = contentInsets;
}

//Accion para desaparecer el teclado al tocar la pantalla
- (void)handleSingleTap:(UITapGestureRecognizer *) sender {
    [self.view endEditing:YES];
}

- (void)connected {
    Reachability *reach = [Reachability reachabilityForInternetConnection];
    
    if ([reach currentReachabilityStatus]) {
        //        [self conexionViewSuccess];
        [self startService];
    } else {
        if(![[ReachabilityManager sharedInstance] isReachable]){
            [self presentViewController:[Alerts showNewAlertWithTitle:@"Atención" andMessage:@"Servicio no disponible en este momento, intente más tarde" titleButton:@"Aceptar" setAcceptBlock:^{
                  [self.navigationController
                   popViewControllerAnimated:YES];
            } btnCancel:NO andSetCancel:nil errorCode:nil whitFontSize:0] animated:YES completion:nil];
            
        }
    }
}

//LLAMADA DE SERVICIO
-(void)startService {
    NSString *idUser = [NSString stringWithFormat:@"%d", [SimplePersistance GetUserInfo].cliente];
    int manager = [SimplePersistance GetUserInfo].EsGte;
    int substitute = [SimplePersistance GetUserInfo].EsSuplente;
    if ([_option isEqualToString:@"4"]) {
        if ((manager == 1 || substitute == 1) && _workerFlow != YES) {
            [self serviceWorkerRequest:[NSString stringWithFormat:@"%d", _workerVO.numeviajero] option:_option month:nil requestCode:_requestCode controlCode:nil];
        } else {
            [self serviceWorkerRequest:idUser option:_option month:nil requestCode:_requestCode controlCode:nil];
        }
        
    } else if ([_option isEqualToString:@"5"]) {
        if ((manager == 1 && _fromWorker != YES)|| (substitute == 1 && _fromWorker != YES)) {
            NSString *numberWorker;
            if (_payout == YES) {
                numberWorker = [NSString stringWithFormat:@"%@", _workerVO.numviajero];
            } else {
                numberWorker = [NSString stringWithFormat:@"%@", _workerVO.num_viajero];
            }
            
            [self serviceWorkerRequest:numberWorker option:_option month:nil requestCode:nil controlCode:_requestCode];
        } else {
            [self serviceWorkerRequest:idUser option:_option month:nil requestCode:nil controlCode:_requestCode];
        }
    }
}


-(void)serviceWorkerRequest:(NSString *)employeNumber option:(NSString *)optionNumber month:(NSString *)monthCode requestCode:(NSString *)requestCode controlCode:(NSString *)controlCode {
    [WorkerRequestWSFacade workersRequests:employeNumber option:optionNumber month:monthCode requestCode:requestCode controlCode:controlCode successBlock:^(id data) {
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
            // Fix crash NSInvalidArgumentException: el servidor puede devolver "Estado" como NSString,
            // NSNumber o NSNull dependiendo del escenario. Usando `id` + respondsToSelector evitamos
            // el crash de ARC al intentar retain sobre un tipo inesperado (línea 1002 en stack trace).
            id estadoRaw = [[[data objectForKey:@"data"] objectForKey:@"response"] objectForKey:@"Estado"];
            int estadoInt = [estadoRaw respondsToSelector:@selector(intValue)] ? [estadoRaw intValue] : 0;
            if (estadoInt == 1) {
                NSMutableArray *result = [[data objectForKey:@"data"] objectForKey:@"response"];
                NSString *errorCode = [NSString stringWithFormat:@"%@", [result valueForKey:@"errorCode"]];
                [hud dismiss];
                [self presentViewController:[Alerts showNewAlertWithTitle:@"Alerta" andMessage:[NSString stringWithFormat:@"%@", [[[data objectForKey:@"data"] objectForKey:@"response"] objectForKey:@"Mensaje"]] titleButton:@"Aceptar" setAcceptBlock:^{
                    if ([errorCode isEqualToString:@"-6"]) {
                        LogOutHelper *navigation = [[LogOutHelper alloc] init];
                        [navigation logOutNavigation:self.navigationController];
                    }else{
                        [self.navigationController popViewControllerAnimated:YES];
                    }
                } btnCancel:NO andSetCancel:nil errorCode:errorCode whitFontSize:0] animated:YES completion:nil];
                [_requestInfoView setHidden:YES];
                [_firstLabel setHidden:YES];
                [_firstAmmountLabel setHidden:YES];
                [_secondLabel setHidden:YES];
                [_secondAmmountLabel setHidden:YES];
                [_thirdLabel setHidden:YES];
                [_thirdAmmountLabel setHidden:YES];
                [_firstDetailButton setHidden:YES];
                [_secondDetailButton setHidden:YES];
                [_thirdDetailButton setHidden:YES];
            } else {
                
            }
            NSMutableArray *requestDetail;
            NSMutableArray *requestComplement;
            NSMutableArray *requestExpenses;
            NSMutableArray *requestCheckedExpenses;
            NSMutableArray *requestPhoto;
            NSMutableArray *requestMissing;
            NSMutableArray *requestReturns;
            NSMutableArray *requestTotal;
            int manager = [SimplePersistance GetUserInfo].EsGte;
            int substitute = [SimplePersistance GetUserInfo].EsSuplente;
            if ([_option isEqualToString:@"4"]) {
                if (_workerVO.tipo == 1) {
                    requestDetail = [[[data objectForKey:@"data"] objectForKey:@"response"] objectForKey:@"VerDetallesSolicitud"];
                    [requestDetailToSend setObject:requestDetail forKey:@"VerDetallesSolicitud"];
                    requestComplement = [[[data objectForKey:@"data"] objectForKey:@"response"] objectForKey:@"VerDetallesComplemento"];
                    [optionsComplment setObject:requestComplement forKey:@"VerDetallesComplemento"];
                    requestPhoto = [[[data objectForKey:@"data"] objectForKey:@"response"] objectForKey:@"FotoPerfil"];
                } else {
                    requestDetail = [[[data objectForKey:@"data"] objectForKey:@"response"] objectForKey:@"VerDetallesSolicitud"];
                    [optionsData setObject:requestDetail forKey:@"GastoAutorizado"];
                    [originalData setObject:requestDetail forKey:@"GastoAutorizado"];
                    if (manager == 1 || substitute == 1) {
                        requestPhoto = [[[data objectForKey:@"data"] objectForKey:@"response"] objectForKey:@"FotoPerfil"];
                    }
                }
                
            } else {
                requestExpenses = [[[data objectForKey:@"data"] objectForKey:@"response"] objectForKey:@"GastoAutorizado"];
                requestCheckedExpenses = [[[data objectForKey:@"data"] objectForKey:@"response"] objectForKey:@"GastoComprobado"];
                requestPhoto = [[[data objectForKey:@"data"] objectForKey:@"response"] objectForKey:@"FotoPerfil"];
                requestMissing = [[[data objectForKey:@"data"] objectForKey:@"response"] objectForKey:@"Faltante"];
                requestReturns = [[[data objectForKey:@"data"] objectForKey:@"response"] objectForKey:@"Devoluciones"];
                requestTotal = [[[data objectForKey:@"data"] objectForKey:@"response"] objectForKey:@"SaldoTotal"];
            }
            
            NSMutableArray *itineraryMulti = [[[data objectForKey:@"data"] objectForKey:@"response"] objectForKey:@"ItinerarioMulticiudad"];
            NSMutableArray *travelReason = [[[data objectForKey:@"data"] objectForKey:@"response"] objectForKey:@"MotivoViaje"];
            NSMutableArray *itinerary = [[[data objectForKey:@"data"] objectForKey:@"response"] objectForKey:@"Itinerario"];
            NSMutableArray *additionalPassangers = [[[data objectForKey:@"data"] objectForKey:@"response"] objectForKey:@"ViajerosAdicionales"];
            NSMutableArray *lodgeType = [[[data objectForKey:@"data"] objectForKey:@"response"] objectForKey:@"TipoHospedaje"];
            NSMutableArray *notes = [[[data objectForKey:@"data"] objectForKey:@"response"] objectForKey:@"Observaciones"];
            NSMutableArray *rejectArray = [[[data objectForKey:@"data"] objectForKey:@"response"] objectForKey:@"MotivoRechazo"];
            
            //            [_infoView viewWithoutImage];
            //            _requestInfoViewHeight.constant = 119;
            
            if (![rejectArray isKindOfClass:[NSArray class]] || rejectArray.count == 0) {
                _rejectViewHeight.constant = 0;
                [_rejectCommentLabel setHidden:YES];
                [_rejectMotiveButton setHidden:YES];
                [_rejectMotiveImageButton setHidden:YES];
                _rejectSize = 145;
                [self heightScroll];
            } else {
                NSString *motive = [NSString stringWithFormat:@"%@", [rejectArray[0] objectForKey:@"des_motivoRechazo"]];
                _rejectCommentLabel.text = motive;
                _rejectViewHeight.constant = 33;
                [_rejectCommentLabel setHidden:YES];
                [_rejectGrayLine setHidden:NO];
                [self rejectViewHide];
//                [_rejectMotiveButton setHidden:YES];
//                [_rejectMotiveImageButton setHidden:YES];
            }
            
            if ([requestPhoto isKindOfClass:[NSArray class]] && requestPhoto.count > 0) {
                NSURL *url = [NSURL URLWithString:[requestPhoto[0] objectForKey:@"fotoperfil"]];
                NSData *imageData = [NSData dataWithContentsOfURL:url];
                int manager = [SimplePersistance GetUserInfo].EsGte;
                int substitute = [SimplePersistance GetUserInfo].EsSuplente;
                if ((manager == 1 || substitute == 1) && _workerFlow != YES && _isControlManager != YES) {
                    _infoView.profileImage.image = [UIImage imageWithData:imageData];
                } else {
                    [_infoView viewWithoutImage];
                    _requestInfoViewHeight.constant = 125;
                }
            } else {
                [_infoView viewWithoutImage];
                _requestInfoViewHeight.constant = 125;
            }
            NSString *idUser = [NSString stringWithFormat:@"%d", [SimplePersistance GetUserInfo].cliente];
            
            if (((manager != 1 && manager !=0) || (substitute != 1 && substitute !=0)) || _workerFlow == YES) {
                _infoView.statusLabel.text = [_workerVO.estatus capitalizedString];
                _infoView.employeNumberLabel.text = idUser;
            } else {
                _infoView.statusLabel.text = [_workerVO.estatus capitalizedString];
                
                if ([_option isEqualToString:@"4"]) {
                    _infoView.workerNameLabel.text = [_workerVO.nomviajero capitalizedString];
                    _infoView.employeNumberLabel.text = [NSString stringWithFormat:@"%d", _workerVO.numeviajero];
                    _infoView.statusLabel.text = [_workerVO.nom_estatus capitalizedString];
                    if (manager == 1 || substitute ==1) {
                        [_infoView.complementTitleLabel setHidden:NO];
                    }
                } else {
                    if ((manager == 1 && _fromWorker != YES && _payout == YES)|| (substitute == 1 && _fromWorker != YES && _payout == YES)) {
                        _infoView.workerNameLabel.text = [_workerVO.nomviajero capitalizedString];
                                           _infoView.employeNumberLabel.text = [NSString stringWithFormat:@"%@", _workerVO.numviajero];
                    } else {
                        _infoView.workerNameLabel.text = [_workerVO.nom_viajero capitalizedString];
                                           _infoView.employeNumberLabel.text = [NSString stringWithFormat:@"%@", _workerVO.num_viajero];
                    }
                }
            }
            
            _infoView.statusLabel.backgroundColor = [Utils colorWithHexString:_workerVO.des_color];
            [_infoView.statusLabel setTextColor:[Utils colorWithHexString:_workerVO.des_colorletra]];
            if ([_infoView.statusLabel.text containsString:@"Erh"]) {
                NSString *statusFix = _infoView.statusLabel.text;
                statusFix = [statusFix stringByReplacingOccurrencesOfString:@"Erh" withString:@"ERH"];
                _infoView.statusLabel.text = statusFix;
            }
            if ([_option isEqualToString:@"4"] && _workerVO.tipo != 1) {
                _infoView.controlTitleLabel.text = @"Solicitud de viaje";
                [self.infoView.requestMainView setBackgroundColor:[UIColor colorNamed:@"Card_Background_Solicitud_de_viaje"]];
                [_infoView.controlLabel setHidden:YES];
                _infoView.startDateLabel.text = _workerVO.fechasalida;
                _infoView.endDateLabel.text = _workerVO.fecharegreso;
                [self lodgingShowView];
            } else {
                if (_workerVO.tipo == 1) {
                    _infoView.controlLabel.text = [NSString stringWithFormat:@"%d", _workerVO.CLV_CONTROL];
                    _infoView.startDateLabel.text = _workerVO.fechasalida;
                    _infoView.endDateLabel.text = _workerVO.fecharegreso;
                    //                    [_infoView.complementTitleLabel setHidden:NO];
                    [self lodgingShowView];
                    [_firstDetailButton setHidden:NO];
                } else {
                    _infoView.controlLabel.text = [NSString stringWithFormat:@"%@", _workerVO.control];
                    _infoView.startDateLabel.text = _workerVO.fec_salida;
                    _infoView.endDateLabel.text = _workerVO.fec_regreso;
                    [self lodgingHideView];
                }
                
                
            }
            
            if (_workerVO.tipo == 1) {
                _infoView.complementTitleLabel.text = @"Complemento";
            } else {
                _infoView.complementTitleLabel.text = @"";
            }
            
            _infoView.travelDestinyLabel.text = _workerVO.itinerario;
            
            if ([requestComplement isKindOfClass:[NSArray class]] && requestComplement.count > 0) {
                //                [optionsComplment setObject:requestComplement forKey:@"VerDetallesComplemento"];
                [optionsDetail setObject:requestDetail forKey:@"VerDetallesSolicitud"];
                if ((manager == 1 || substitute ==1) && _workerVO.tipo == 1) {
                    [originalDataComplement setObject:requestComplement forKey:@"VerDetallesComplemento"];
                }
                for(int i=0;i<([requestDetail isKindOfClass:[NSArray class]] ? requestDetail.count : 0);i++)  {
                    NSString *name = [requestDetail[i] objectForKey:@"des_tipoGasto"];
                    if ([name containsString:@"TOTAL"]) {
                        NSString *importNSnumber = [requestDetail[i] objectForKey:@"imp_total"];
                        _firstAmmountLabel.text = [NSString stringWithFormat:@"$%@", importNSnumber];
                        _firstLabel.text = @"Total autorizado";
                    }
                }
                
                for(int i=0;i<requestComplement.count;i++)  {
                    NSString *name = [requestComplement[i] objectForKey:@"des_tipoGasto"];
                    if ([name containsString:@"TOTAL"]) {
                        NSString *importNSnumber = [requestComplement[i] objectForKey:@"imp_total"];
                        _secondAmmountLabel.text = [NSString stringWithFormat:@"$%@", importNSnumber];
                        _secondLabel.text = @"Total complemento solicitado";
                    }
                }
            }  else {
                if ((manager == 1 || substitute ==1) && _workerVO.tipo == 1) {
                    [_secondLabel setHidden:YES];
                    [_secondAmmountLabel setHidden:YES];
                    [_secondDetailButton setHidden:YES];
                    _secondLabelHeight.constant = 0;
                    _secondDetailButtonHeight.constant = 0;
                    _secondAmmountToThirdConstraint.constant = 0;
                    _secondToThirdLabelConstainr.constant = 0;
                    _secondGrayLineToThirdLabelConstraint.constant = 0;
                    _firstLabel.text = @"Total autorizado";
                }
            }
            
            if ([requestCheckedExpenses isKindOfClass:[NSArray class]] && requestCheckedExpenses.count > 0) {
                [optionsData setObject:requestCheckedExpenses forKey:@"GastoComprobado"];
                for(int i=0;i<requestCheckedExpenses.count;i++)  {
                    NSNumber *number = [requestCheckedExpenses[i] objectForKey:@"idu_tipoGasto"];
                    int newNumber = [number intValue];
                    if (newNumber == -1) {
                        NSString *importNSnumber = [requestCheckedExpenses[i] objectForKey:@"imp_total"];
                        _secondAmmountLabel.text = [NSString stringWithFormat:@"$%@", importNSnumber];
                    }
                }
                _secondLabel.text = @"Total comprobado";
                [_secondDetailButton setHidden:NO];
                [_secondDetailButton setUserInteractionEnabled:YES];
            } else {
                if (_workerVO.tipo != 1) {
                    [_secondDetailButton setHidden:YES];
                    [_secondDetailButton setUserInteractionEnabled:NO];
                    _secondLabelHeight.constant = 0;
                    _secondAmmountLabelHeight.constant = 0;
                    _secondDetailButtonHeight.constant = 0;
                    [_secondDetailButton setHidden:YES];
                }
            }
            
            if ([requestReturns isKindOfClass:[NSArray class]] && requestReturns.count > 0) {
                [optionsData setObject:requestReturns forKey:@"Devoluciones"];
                [_thirdLabel setHidden:NO];
                _thirdLabel.text = @"Total devoluciones";
                [_thirdAmmountLabel setHidden:NO];
                [_thirdDetailButton setHidden:NO];
                NSString *devolucionImport = [NSString stringWithFormat:@"%@", [requestReturns[requestReturns.count -1] objectForKey:@"imp_total"]];
                if ([devolucionImport containsString:@"null"]) {
                    devolucionImport = [NSString stringWithFormat:@"%@", [requestReturns[0] objectForKey:@"total"]];
                }
                [_firstGrayLineView setHidden:YES];
                [_secondDetailButton setHidden:YES];
                _thirdAmmountLabel.text = [NSString stringWithFormat:@"$%@", devolucionImport];
            } else {
                [self pendentWorkersRequestView];
            }
            
            if ([requestMissing isKindOfClass:[NSArray class]] && requestMissing.count > 0) {
                [optionsData setObject:requestMissing forKey:@"Faltante"];
            } else {
                
            }
            
            if ([requestExpenses isKindOfClass:[NSArray class]] && requestExpenses.count > 0) {
                [optionsData setObject:requestExpenses forKey:@"GastoAutorizado"];
                for(int i=0;i<requestExpenses.count;i++)  {
                    NSString *name = [requestExpenses[i] objectForKey:@"des_tipoGasto"];
                    if ([name containsString:@"TOTAL"]) {
                        NSString *importNSnumber = [requestExpenses[i] objectForKey:@"imp_total"];
                        _firstAmmountLabel.text = [NSString stringWithFormat:@"$%@", importNSnumber];
                    }
                }
                
            }
            
            if ([optionNumber isEqualToString:@"4"]) {
            } else {
                if ((![requestCheckedExpenses isKindOfClass:[NSArray class]] || requestCheckedExpenses.count == 0) && (![requestMissing isKindOfClass:[NSArray class]] || requestMissing.count == 0)) {
                    [_firstDetailButton setHidden:NO];
                }
            }
            
            if ([requestTotal isKindOfClass:[NSArray class]] && requestTotal.count > 0) {
                [optionsData setObject:requestTotal forKey:@"SaldoTotal"];
            }
            if ([travelReason isKindOfClass:[NSArray class]] && travelReason.count > 0) {
                _reasonToTravelTitleLabel.text = [NSString stringWithFormat:@"%@", [travelReason[0] objectForKey:@"des_motivo"]];
                _reasonToTravelTextView.text = [NSString stringWithFormat:@"%@", [travelReason[0] objectForKey:@"des_especificacion"]];;
            } else {
                [_reasonToTripImage setHidden:YES];
                [_reasonToTripButton setHidden:YES];
            }
            [self reasonTotTravelHideView];
            
            if ([itinerary isKindOfClass:[NSArray class]] && itinerary.count > 0) {
                int nights = 0;
                for(int i=0;i<itinerary.count;i++) {
                    RequestDetailVO *itineraryVO = [[RequestDetailVO alloc] init];
                    itineraryVO = [Parser tryParseData:itinerary[i] toObjectOfClass:[RequestDetailVO class]];
                    [itineraryItems addObject:itineraryVO];
                    nights = nights + itineraryVO.num_noches;
                }
                _nightsNumber = [NSString stringWithFormat:@"%d", nights];
                _numberOfNightsLabel.text = _nightsNumber;
                [_itineraryTableView reloadData];
            } else {
                [_itineraryButton setHidden:YES];
                [_itineraryImageButton setHidden:YES];
            }
            [self itineraryHideView];
            
            if ([itineraryMulti isKindOfClass:[NSArray class]] && itineraryMulti.count > 0) {
                NSNumber *clv = [itineraryMulti[0] objectForKey:@"clv_multiciudad"];
                int clvNumber = [clv intValue];
                if (clvNumber == 1) {
                    NSString *title = [NSString stringWithFormat:@"%@", [itineraryMulti[0] objectForKey:@"des_multiciudad"]];
                    _itineraryTitleLabel.text = title;
                } else {
                    [_itineraryTitleLabel setHidden:YES];
                    _itineraryTitleLabelHeight.constant = 0;
                }
            }
            
            if ([additionalPassangers isKindOfClass:[NSArray class]] && additionalPassangers.count > 0) {
                for(int i=0;i<additionalPassangers.count;i++) {
                    RequestDetailVO *passengersVO = [[RequestDetailVO alloc] init];
                    passengersVO = [Parser tryParseData:additionalPassangers[i] toObjectOfClass:[RequestDetailVO class]];
                    if (i == 0) {
                        [extraPassangersItems addObject:[NSString stringWithFormat:@"%d;Número de viajeros", passengersVO.total_viajeros]];
                        [extraPassangersItems addObject:[NSString stringWithFormat:@"%d;N. de Colaborador", passengersVO.num_colaborador]];
                        [extraPassangersItems addObject:[NSString stringWithFormat:@"%@;Nombre de Colaborador", passengersVO.nom_colaborador]];
                        [extraPassangersItems addObject:[NSString stringWithFormat:@"%@;Centro", passengersVO.nom_centro]];
                        if ([passengersVO.empalme isEqualToString:@""]) {
                        } else {
                            [extraPassangersItems addObject:[NSString stringWithFormat:@"*%@", passengersVO.empalme]];
                        }
                    } else {
                        [extraPassangersItems addObject:[NSString stringWithFormat:@"%d;N. de Colaborador", passengersVO.num_colaborador]];
                        [extraPassangersItems addObject:[NSString stringWithFormat:@"%@;Nombre de Colaborador", passengersVO.nom_colaborador]];
                        [extraPassangersItems addObject:[NSString stringWithFormat:@"%@;Centro", passengersVO.nom_centro]];
                        if ([passengersVO.empalme isEqualToString:@""]) {
                        } else {
                            [extraPassangersItems addObject:[NSString stringWithFormat:@"*%@", passengersVO.empalme]];
                        }
                    }
                }
                [_extraPassengersTableView reloadData];
            } else {
                [_extraPassengersButton setHidden:YES];
                [_extraPassengersImageButton setHidden:YES];
            }
            [self extraPassengersHideView];
            
            if ([lodgeType isKindOfClass:[NSArray class]] && lodgeType.count > 0) {
                _typeOfLodgingLabel.text = [NSString stringWithFormat:@"%@", [lodgeType[0] objectForKey:@"des_tipoHospedaje"]];
            }
            if ([notes isKindOfClass:[NSArray class]] && notes.count > 0) {
                _workersTextView.text = [NSString stringWithFormat:@"%@", [notes[0] objectForKey:@"des_observacionesColaborador"]];
                if ([_workersTextView.text isEqualToString:@""]) {
                    [_commentsWorkerLabel setHidden:NO];
                } else {
                    [_commentsWorkerLabel setHidden:YES];
                    _commentsSubHeight.constant = 0;
                }
                _managerTextView.text = [NSString stringWithFormat:@"%@", [notes[0] objectForKey:@"des_observacionesGerente"]];
            }
            if (((manager == 1) || (substitute == 1)) && _workerVO.tipo != 1) {
                if (_workerVO.tipo == 1) {
                    [_commentsManagerLabel setHidden:NO];
                } else {
                    [_commentsManagerLabel setHidden:YES];
                }
            } else {
                [_commentsManagerLabel setHidden:YES];
                _commentsSubManagerHeight.constant = 0;
            }
            [self.view setNeedsDisplay];
            dispatch_after(dispatch_time(DISPATCH_TIME_NOW, (int64_t)(1.0 * NSEC_PER_SEC)), dispatch_get_main_queue(), ^{
                [_mainContentView setHidden:NO];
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
//
//#pragma mark - Show new Alert
//-(void) showNewAlertWithTitle:(NSString *)title andMessage:(NSString*)message titleButton:(NSString*)titleBtn setAcceptBlock:(void(^)(void))accept btnCancel:(BOOL)btnCancel andSetCancel:(void(^)(void))cancel{
//    AlertViewController *alert = [[AlertViewController alloc] initWithNibName:@"AlertViewController" bundle:[NSBundle mainBundle]];
//    [alert setAcceptBlock:accept];
//    [alert setCancelBlock:cancel];
//    [alert restartView];
//    alert.modalPresentationStyle = UIModalPresentationFullScreen;
//    alert.modalPresentationStyle = UIModalPresentationCustom;
//    [self presentViewController:alert animated:YES completion:nil];
//    [alert imageHidden];
//    if(!btnCancel)
//        [alert buttonCancelHidden];
//    alert.lblTitle.text = title;
//    alert.lblMessage.text = message;
//    [alert.btnAccept setTitle:titleBtn forState:UIControlStateNormal];
//    [hud dismiss];
//}


#pragma mark - Table View Delegate
//DELEGADO TABLEVIEW

- (NSInteger)tableView:(nonnull UITableView *)tableView numberOfRowsInSection:(NSInteger)section {
    return 1;
}

-(NSInteger)numberOfSectionsInTableView:(UITableView *)tableView {
    if (_itineraryTableView == tableView) {
        return itineraryItems.count;
    } else {
        return extraPassangersItems.count;
    }
}

-(CGFloat)tableView:(UITableView *)tableView heightForRowAtIndexPath:(NSIndexPath *)indexPath {
    return 44;
}

-(UIView*)tableView:(UITableView *)tableView viewForHeaderInSection:(NSInteger)section
{
    UIView *viewHeader;
    if (_itineraryTableView == tableView) {
        viewHeader = [[UIView alloc]initWithFrame:CGRectMake(0, 0, _itineraryTableView.frame.size.width, 1.0)];
    } else {
        viewHeader = [[UIView alloc]initWithFrame:CGRectMake(0, 0, _extraPassengersTableView.frame.size.width, 1.0)];
    }
    
    viewHeader.backgroundColor = [UIColor clearColor];
    
    return viewHeader;
}

-(CGFloat)tableView:(UITableView *)tableView heightForHeaderInSection:(NSInteger)section
{
    return 10.0;
}

-(UITableViewCell *)tableView:(UITableView *)tableView cellForRowAtIndexPath:(NSIndexPath *)indexPath {
    return [self getCellForTableView:indexPath.section withTableView:tableView];
}

-(void)tableView:(UITableView *)tableView didSelectRowAtIndexPath:(NSIndexPath *)indexPath {
    
    
}

//Configuracion de la celda
-(UITableViewCell *)getCellForTableView:(NSInteger)position withTableView:(UITableView *)tableView {
    if (_itineraryTableView == tableView) {
        RequestDetailVO *itineraryVO = itineraryItems[position];
        [tableView registerNib:[UINib nibWithNibName:@"ItineraryTableViewCell" bundle:[NSBundle mainBundle]] forCellReuseIdentifier:@"IteneraryCell"];
        ItineraryTableViewCell *listCell = [tableView dequeueReusableCellWithIdentifier:@"IteneraryCell"];
        if(!listCell)
        {
            listCell = [[ItineraryTableViewCell alloc]initWithStyle:UITableViewCellStyleDefault reuseIdentifier:@"IteneraryCell"];
            
        }
        
        listCell.exitLabel.text = itineraryVO.des_ciudadO;
        listCell.exitDateLabel.text = itineraryVO.fec_salida;
        
        listCell.arriveLabel.text = itineraryVO.des_ciudadD;
        listCell.arriveDateLabel.text = itineraryVO.fec_cambio;
        
        listCell.daysLabel.text = [NSString stringWithFormat:@"%d", itineraryVO.num_noches];
        
        if (itineraryVO.clv_transporte == 1) {
            listCell.travelIconImage.image = [UIImage imageNamed:@"icnAviN"];
        } else {
            listCell.travelIconImage.image = [UIImage imageNamed:@"icnAutobus"];
        }
        
        [listCell setUserInteractionEnabled:NO];
        listCell.selectionStyle = UITableViewCellSelectionStyleNone;
        
        return listCell;
    } else {
        [tableView registerNib:[UINib nibWithNibName:@"ExtraPassangersTableViewCell" bundle:[NSBundle mainBundle]] forCellReuseIdentifier:@"ExtraPassangerCell"];
        ExtraPassangersTableViewCell *listCell = [tableView dequeueReusableCellWithIdentifier:@"ExtraPassangerCell"];
        if(!listCell)
        {
            listCell = [[ExtraPassangersTableViewCell alloc]initWithStyle:UITableViewCellStyleDefault reuseIdentifier:@"ExtraPassangerCell"];
            
        }
        
        NSString *splice = extraPassangersItems[position];
        if ([splice containsString:@"*"]) {
            listCell.extraPassengersSpliceLabel.text = [listCell.extraPassengersSpliceLabel.text capitalizedString];
            [listCell.extraPassengersSpliceLabel setHidden:NO];
            [listCell.extraPassengerTitleLabel setHidden:YES];
            [listCell.extraPassengersResultLabel setHidden:YES];
        } else {
            NSArray *components = [splice componentsSeparatedByString:@";"];
            NSString *subtitle = components[0];
            NSString *title = components[1];
            title = [title stringByReplacingOccurrencesOfString:@";" withString:@""];
            listCell.extraPassengerTitleLabel.text = title;
            listCell.extraPassengersResultLabel.text = subtitle;
            [listCell.extraPassengersSpliceLabel setHidden:YES];
            [listCell.extraPassengerTitleLabel setHidden:NO];
            [listCell.extraPassengersResultLabel setHidden:NO];
        }
        
        [listCell setUserInteractionEnabled:NO];
        listCell.selectionStyle = UITableViewCellSelectionStyleNone;
        return listCell;
    }
}

-(void)editValues:(NSMutableArray *)editArray newTotal:(nonnull NSString *)newTotal {
    if (_workerVO.tipo == 1) {
        [requestDetailToSend setObject:editArray forKey:@"VerDetallesComplemento"];
    } else {
        [requestDetailToSend setObject:editArray forKey:@"GastoAutorizado"];
    }
    
    int manager = [SimplePersistance GetUserInfo].EsGte;
    int substitute = [SimplePersistance GetUserInfo].EsSuplente;
    if ((manager == 1 || substitute == 1) && _workerVO.tipo == 1) {
        _secondAmmountLabel.text = newTotal;
    } else {
        _firstAmmountLabel.text = newTotal;
    }
    _fromEdit = YES;
}

//LLAMADA DE SERVICIO GERENTE

-(void)managerRequest:(NSString *)employeNumber option:(NSString *)optionNumber statusCode:(NSString *)statusCode requestCode:(NSString *)requestCode managerNumber:(NSString *)managerNumber controlNumber:(NSString *)controlNumber comments:(NSString *)comments rejectComment:(NSString *)rejectComment ammountAirPlane:(NSString *)ammountAirPlane ammountTravel:(NSString *)ammountTravel ammountLodging:(NSString *)ammountLodging ammountFood:(NSString *)ammountFood ammountTaxi:(NSString *)ammountTaxi ammountLaundry:(NSString *)ammountLaundry ammountOthers:(NSString *)ammountOthers ammountTotal:(NSString *)ammountTotal typeCode:(NSString *)typeCode managerCapture:(NSMutableArray*)managerCapture {
    [ManagerRequestWSFacade managerAuthorization:employeNumber option:optionNumber statusCode:statusCode requestCode:requestCode managerNumber:managerNumber controlNumber:controlNumber comments:comments rejectComment:rejectComment ammountAirPlane:ammountAirPlane ammountTravel:ammountTravel ammountLodging:ammountLodging ammountFood:ammountFood ammountTaxi:ammountTaxi ammountLaundry:ammountLaundry ammountOthers:ammountOthers ammountTotal:ammountTotal typeCode:typeCode managerCapture:managerCapture successBlock:^(id data) {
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
                AlertViewController *alert = [[AlertViewController alloc] initWithNibName:@"AlertViewController" bundle:[NSBundle mainBundle]];
                [alert restartView];
                alert.newStyle = YES;
                [alert setAcceptBlock:^{[self backNavigation];}];
                alert.modalPresentationStyle = UIModalPresentationFullScreen;
                alert.modalPresentationStyle = UIModalPresentationCustom;
                [self presentViewController:alert animated:YES completion:nil];
                [alert buttonCancelHidden];
                [alert letterSendDownloadImage];
                UIFont *font = alert.lblMessage.font;
                alert.lblMessageHeightCheck.constant = 51;
                if (IS_IPHONE_5) {
                    alert.lblMessage.font = [font fontWithSize:12];
                } else {
                    alert.lblMessage.font = [font fontWithSize:13];
                }
                alert.lblMessage.text = message;
                [alert titleHidden];
                [alert messageFull];
                [alert.alertImage setImage:[UIImage imageNamed: @"icnEnviado"]];
                [hud dismiss];
            });
            
            //            [self showNormalAlert:message setAcceptBlock:^{[self.navigationController popViewControllerAnimated:YES];} andSetCancel:nil];
        }
        
        
    } errorBlock:^(id error) {
        [self presentViewController:[Alerts showNewAlertWithTitle:@"Alerta" andMessage:@"Servicio no disponible en este momento, intente más tarde" titleButton:@"Aceptar" setAcceptBlock:^{
            [self backNavigation];
        } btnCancel:NO andSetCancel:nil errorCode:nil whitFontSize:0] animated:YES completion:nil];
    }];
}

- (NSString*)formatValue:(float)intValue {
    NSNumberFormatter * formatter = [[NSNumberFormatter alloc] init];
    formatter.numberStyle = NSNumberFormatterCurrencyStyle;
    [formatter setLocale:[NSLocale currentLocale]];
    //NSLog(@"%@", formatter.locale.localeIdentifier);
    //NSLog(@"%@", formatter.locale.currencyCode);
    if ([formatter.locale.localeIdentifier isEqualToString:@"en_MX"]) {
        formatter.currencyCode = @"USD";
    } else {
        formatter.currencyCode = formatter.locale.currencyCode;
    }
    return [NSString stringWithFormat:@"%@",[formatter stringFromNumber: [NSNumber numberWithFloat:intValue]]];
}

-(void) showNormalAlert:(NSString*)message setAcceptBlock:(void(^)(void))accept andSetCancel:(void(^)(void))cancel{
    dispatch_async(dispatch_get_main_queue(), ^(void) {
        AlertViewController *alert = [[AlertViewController alloc] initWithNibName:@"AlertViewController" bundle:[NSBundle mainBundle]];
        alert.newStyle = YES;
        [alert setAcceptBlock:accept];
        [alert setCancelBlock:cancel];
        alert.modalPresentationStyle = UIModalPresentationFullScreen;
        alert.modalPresentationStyle = UIModalPresentationCustom;
        [self presentViewController:alert animated:YES completion:nil];
        [alert buttonCancelHidden];
        [alert letterSendDownloadImage];
        [alert.alertImage setImage:[UIImage imageNamed: @"icnEnviado"]];
        [hud dismiss];
        [alert restartView];
        [self.view setNeedsDisplay];
    });
}

//DELEGADO TEXTFIELDS

- (void)textViewDidBeginEditing:(UITextView *)textView {
    [_additionalTextView setTextColor:[UIColor blackColor]];
    if ([textView.text isEqualToString:@"Ingresa tus observaciones aquí"]) {
        textView.text = @"";
    }
}

- (void)textViewDidEndEditing:(UITextView *)textView{
    if (textView.text.length > 5) {
        [_okLodgingButton setUserInteractionEnabled:YES];
        [_okLodgingButton setBackgroundColor:[UIColor colorWithRed:(0/255.f) green:(101/255.f) blue:(178/255.f) alpha:1]];
    } else {
        [_okLodgingButton setUserInteractionEnabled:NO];
        [_okLodgingButton setBackgroundColor:[UIColor colorWithRed:(155/255.f) green:(155/255.f) blue:(155/255.f) alpha:1]];
    }
}

-(BOOL)textField:(UITextField *)textField shouldChangeCharactersInRange:(NSRange)range replacementString:(NSString *)string {
    return NO;
}

@end
