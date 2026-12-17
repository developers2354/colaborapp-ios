//
//  RequestControlsViewController.m
//  KokoTemplate
//
//  Created by Sergio on 3/29/19.
//  Copyright © 2019 Kokonut. All rights reserved.
//

#import "RequestControlsViewController.h"
#import "RequestControlsTableViewCell.h"
#import "WorkerRequestWSFacade.h"
#import "WorkerRequestVO.h"
#import "MonthRequestTableViewCellTableViewCell.h"
#import "ManagerRequestWSFacade.h"
#import "RequestDetailVO.h"
#import "ActiveControlsPayOut.h"
#import "WorkTimeOptionsViewController.h"
#import "ManagerOptionsViewController.h"

#define CELL_LIST_ID @"RequestControlCell"

@interface RequestControlsViewController () <PushNavigationDelegate> {
    NSMutableArray*requestItems;
    NSMutableArray*controlsItems;
    NSMutableArray*monthsItems;
    NSMutableArray*centerItems;
    NSMutableArray*statusItems;
    NSArray*originalMonths;
    NSDictionary *dataOriginal;
    NSMutableArray *rowSave;
    YBHud *hud;
    SWRevealViewController *revealController;
    UILabel *errmelblreqC;
    AppDelegate *appDel;
    PollsCheck *pollCheck;
    GetSectionIDandImage *getStuff;
    DeskChatViewController *action;
    NSString *seccion;
    NSString *accessWorker;
}
@property (weak, nonatomic) IBOutlet UILabel *headerTitleLabel;
@property (weak, nonatomic) IBOutlet UIButton *backButton;
@property (weak, nonatomic) IBOutlet UIView *headerView;

@property (weak, nonatomic) IBOutlet UIScrollView *resquestControlScroll;
@property (strong, nonatomic) IBOutlet UIView *contentView;


@property (weak, nonatomic) IBOutlet UITableView *requestsTableView;
@property (weak, nonatomic) IBOutlet UITableView *controlTableView;
@property (weak, nonatomic) IBOutlet UITableView *monthsControlsTableView;

@property (weak, nonatomic) IBOutlet UILabel *requestTitleLabel;
@property (weak, nonatomic) IBOutlet UIStackView *requestSubTitlesLabel;

@property (weak, nonatomic) IBOutlet UILabel *controlTitleLabel;
@property (weak, nonatomic) IBOutlet UIStackView *controlSubtitlesLabel;

@property (weak, nonatomic) IBOutlet UIButton *monthsControlTitleLabel;

@property (weak, nonatomic) IBOutlet UIView *searchView;
@property (weak, nonatomic) IBOutlet UIButton *searchIconButton;
@property (weak, nonatomic) IBOutlet UIView *searchTextFieldView;
@property (weak, nonatomic) IBOutlet UITextForm *centerTextField;
@property (weak, nonatomic) IBOutlet UITextForm *statusTextField;
@property (weak, nonatomic) IBOutlet NSLayoutConstraint *searchViewHeight;
@property (weak, nonatomic) IBOutlet UILabel *statusTitleLabel;
@property (weak, nonatomic) IBOutlet UILabel *centerTitleLabel;
@property (weak, nonatomic) IBOutlet UITextField *searchTextField;

@property (nonatomic) BOOL controlCheck;
@property (nonatomic) BOOL navigation;
@property (nonatomic) BOOL monthOn;
@property (nonatomic) BOOL searchOn;
@property (nonatomic) BOOL noPaymentOn;
@property (nonatomic) BOOL noControlOn;
@property (nonatomic) BOOL workerFlow;

@property (weak, nonatomic) IBOutlet NSLayoutConstraint *requestTitleHeight;
@property (weak, nonatomic) IBOutlet NSLayoutConstraint *requestSubtitleHeight;
@property (weak, nonatomic) IBOutlet NSLayoutConstraint *requestTableViewHeight;

@property (weak, nonatomic) IBOutlet NSLayoutConstraint *controlTitleHeight;
@property (weak, nonatomic) IBOutlet NSLayoutConstraint *controlSubtitlesHeight;
@property (weak, nonatomic) IBOutlet NSLayoutConstraint *controlTableViewHeight;

@property (weak, nonatomic) IBOutlet NSLayoutConstraint *monthsTitleHeight;
@property (weak, nonatomic) IBOutlet UIButton *monthsImageButton;
@property (weak, nonatomic) IBOutlet NSLayoutConstraint *monthsTableViewHeight;

@property (weak, nonatomic) IBOutlet UIImageView *arrowCenter;
@property (weak, nonatomic) IBOutlet UIImageView *arrowStatus;

@property (weak, nonatomic) IBOutlet NSLayoutConstraint *controlToRequestConstraint;
@property (weak, nonatomic) IBOutlet NSLayoutConstraint *searchTopViewConstraint;
@property (weak, nonatomic) IBOutlet NSLayoutConstraint *requestToSearchTopConstraint;

@property (weak, nonatomic) IBOutlet UILabel *noRequestLabel;
@property (weak, nonatomic) IBOutlet UILabel *noControlLabel;
@property (weak, nonatomic) IBOutlet UILabel *noMonthsLabel;
@property (weak, nonatomic) IBOutlet NSLayoutConstraint *monthsToControlTopConstraint;
@property (weak, nonatomic) IBOutlet NSLayoutConstraint *monthsToCOntrolImageConstraint;


@property (nonatomic, assign) int requestSize;
@property (nonatomic, assign) int controlSize;
@property (nonatomic, assign) int monthSize;
@property (nonatomic, assign) int searchSize;
@property (nonatomic, assign) int centerNumber;
@property (nonatomic, assign) int statusNumber;

@property (nonatomic, assign) int monthSection;
@property (strong, nonatomic) NSString *monthNumberString;

@property UITapGestureRecognizer *tapperCenter;
@property UITapGestureRecognizer *tapperStatus;
@property (weak, nonatomic) IBOutlet UIButton *pollButton;
@property (weak, nonatomic) IBOutlet UIImageView *redPointImage;
@property (weak, nonatomic) IBOutlet UIButton *chatButton;
@property (weak, nonatomic) IBOutlet UIImageView *notificationBadgeZendesk;
@property (weak, nonatomic) IBOutlet NSLayoutConstraint *chatLeadingConstraint;
@property (weak, nonatomic) IBOutlet NSLayoutConstraint *chatBadgeLeadingConstraint;

@end

@implementation RequestControlsViewController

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
    _chatLeadingConstraint.constant = -45;
    _chatBadgeLeadingConstraint.constant = -40;
    GeneralTimer *timer = [[GeneralTimer alloc] init];
    seccion = @"11";
    accessWorker = @"1";
    [timer sendVisits:seccion access:@"1"];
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
    AppDelegate *appDel =(AppDelegate*) [UIApplication sharedApplication].delegate;
    appDel.travelExpensesOn = NO;
    NSString *zero = @"0";
    [[NSUserDefaults standardUserDefaults] setObject:zero forKey:@"TRAVEL_NUMBER"];
    [[NSUserDefaults standardUserDefaults] synchronize];
    _requestSize = 0;
    _controlSize = 0;
    _monthSize = 0;
    _monthSection = 0;
    _searchSize = 0;
    _centerNumber = 0;
    _statusNumber = 0;
    UIFont *font = _headerTitleLabel.font;
    _headerTitleLabel.font = [font fontWithSize:16];
    if (_fromRequestAuthorization == YES) {
        [self hideShowSearchView:YES];
    } else {
        [self hideShowSearchView:NO];
    }
    _searchTextField.tag = 0;
    _centerTextField.tag = 1;
    _statusTextField.tag = 2;
    _searchTextField.delegate = self;
    _searchTextField.returnKeyType = UIReturnKeyDone;
    if (_fromManagerAuto == YES) {
        [_statusTextField setHidden:YES];
        [_statusTextField setUserInteractionEnabled:YES];
        [_statusTitleLabel setHidden:YES];
        [_statusTitleLabel setUserInteractionEnabled:YES];
        [_monthsImageButton setHidden:YES];
        [_monthsControlTitleLabel setHidden:YES];
        [_monthsControlTitleLabel setUserInteractionEnabled:NO];
        [_monthsImageButton setUserInteractionEnabled:NO];
        [_arrowCenter setHidden:NO];
    } else {
        [_centerTextField setHidden:NO];
        [_centerTextField setUserInteractionEnabled:YES];
        [_centerTitleLabel setHidden:NO];
        [_centerTitleLabel setUserInteractionEnabled:YES];
        [_arrowCenter setHidden:NO];
        [_arrowStatus setHidden:NO];
        _workerFlow = YES;
    }
    [self setTappers];
//    hud = [[YBHud alloc] initWithHudType:DGActivityIndicatorAnimationTypeBallBeat andText:@"Cargando"];
//    [hud showInView:self.view animated:YES];
    requestItems = [[NSMutableArray alloc] init];
    controlsItems = [[NSMutableArray alloc] init];
    monthsItems = [[NSMutableArray alloc] init];
    centerItems = [[NSMutableArray alloc] init];
    statusItems = [[NSMutableArray alloc] init];
    dataOriginal = [[NSMutableDictionary alloc] init];
    _monthNumberString = [[NSString alloc] init];
    rowSave = [[NSMutableArray alloc] init];
    originalMonths = [[NSArray alloc] init];
    _requestsTableView.delegate = self;
    _requestsTableView.dataSource = self;
    _requestsTableView.tableFooterView = [[UIView alloc] init];
    _controlTableView.delegate = self;
    _controlTableView.dataSource = self;
    _controlTableView.tableFooterView = [[UIView alloc] init];
    _monthsControlsTableView.delegate = self;
    _monthsControlsTableView.dataSource = self;
    _monthsControlsTableView.tableFooterView = [[UIView alloc] init];
    getStuff = [[GetSectionIDandImage alloc] init];
    // Origin Validation
    UserVO *user = [SimplePersistance GetUserInfo];
    if(user.beneficiosDesdeMenu){
        [_backButton addTarget:revealController action:@selector(revealToggle:) forControlEvents:UIControlEventTouchUpInside];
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
        [self presentViewController:[Alerts alertForInactiveModule:9] animated:YES completion:nil];
    }
}


-(void)viewWillAppear:(BOOL)animated {
    [super viewWillAppear:YES];
    [_searchTextField setText:@""];
    [self clearTextFieldValidation];
    hud = [[YBHud alloc] initWithHudType:DGActivityIndicatorAnimationTypeBallBeat andText:@"Cargando"];
    [hud showInView:self.view animated:YES];
    [requestItems removeAllObjects];
    [centerItems removeAllObjects];
    [statusItems removeAllObjects];
    [controlsItems removeAllObjects];
    [monthsItems removeAllObjects];
    _noPaymentOn = NO;
    _noControlOn = NO;
    _monthOn = NO;
    _controlCheck = NO;
    [rowSave removeAllObjects];
    [_requestsTableView reloadData];
    [_controlTableView reloadData];
    [_monthsControlsTableView reloadData];
    [self connected];
}

-(void)clearTextFieldValidation {
    [self.searchTextField.layer setBorderColor:[UIColor grayColor].CGColor];
    [errmelblreqC removeFromSuperview];
    errmelblreqC = nil;
}

-(void)showValidationError:(NSString*)em {
    [self clearTextFieldValidation];
    
    [self.searchTextField.layer setBorderColor:[UIColor redColor].CGColor];
    
    errmelblreqC = [[UILabel alloc]initWithFrame:CGRectMake(0, self.searchTextField.frame.size.height - 2, self.searchTextField.frame.size.width, 38)];
    [errmelblreqC setTextAlignment:NSTextAlignmentRight];
    [errmelblreqC setFont:[UIFont systemFontOfSize:11]];
    [errmelblreqC setTextColor:[Colors coppelErrorRed]];
    errmelblreqC.text = em;
    
    errmelblreqC.alpha = 0.0;
    
    [UIView animateWithDuration:1.0 animations:^
     {
        errmelblreqC.alpha = 1.0;
     }];
    
    [Animations viewVibrateAnimationForItem:self.searchTextField];
    
    [self.searchTextField addSubview:errmelblreqC];
}

-(void)viewDidLayoutSubviews {
    [super viewDidLayoutSubviews];
    [_resquestControlScroll addSubview:_contentView];
    CGRect screenRect = [[UIScreen mainScreen] bounds];
    CGFloat screenHeight = screenRect.size.height;
    
    [_contentView setFrame:CGRectMake(0, 0, self.view.frame.size.width, _requestSize +_controlSize +_monthSize + screenHeight)];
    [_resquestControlScroll setContentSize:CGSizeMake(self.view.frame.size.width, _contentView.frame.size.height)];
  
    _requestsTableView.layer.cornerRadius = 5;
    _controlTableView.layer.cornerRadius = 5;
    _monthsControlsTableView.layer.cornerRadius = 5;
    
   // _headerView.layer.shadowColor = [UIColor colorWithRed:0.0f / 255.0f green:32.0f / 255.0f blue:56.0f / 255.0f alpha:0.60f].CGColor;
    _headerView.layer.shadowOffset = CGSizeMake(1, 2);
    _headerView.layer.shadowOpacity = 0.5;
    _headerView.layer.shadowRadius = 5;
    
    _searchTextFieldView.layer.cornerRadius = 5;
   // _searchTextFieldView.layer.shadowColor = [UIColor colorWithRed:0.0f / 255.0f green:32.0f / 255.0f blue:56.0f / 255.0f alpha:0.60f].CGColor;
    _searchTextFieldView.layer.shadowOffset = CGSizeMake(1, 2);
    _searchTextFieldView.layer.shadowOpacity = 1;
    _searchTextFieldView.layer.shadowRadius = 5;
}

- (void)updateTableViewHeightFromContent:(UITableView *)tableView constraint:(NSLayoutConstraint *)constraint {
    if (tableView == nil || constraint == nil) {
        return;
    }

    [tableView layoutIfNeeded];

    NSInteger sections = tableView.numberOfSections;
    if (sections == 0) {
        constraint.constant = 0.0;
        return;
    }

    CGFloat totalHeight = 0.0;
    NSInteger rows = [tableView numberOfRowsInSection:0];
    for (NSInteger row = 0; row < rows; row++) {
        NSIndexPath *indexPath = [NSIndexPath indexPathForRow:row inSection:0];
        totalHeight += [self tableView:tableView heightForRowAtIndexPath:indexPath];
    }
    // sumo 10 más para que se vea la sombra del último item
    totalHeight += 10;
    constraint.constant = MAX(totalHeight, 0.0);
    [self.view layoutIfNeeded];
}

//ACCIONES DE BOTONES

- (IBAction)backAction:(id)sender {
    if([[ReachabilityManager sharedInstance] isReachable] && ![SimplePersistance GetUserInfo].beneficiosDesdeMenu && (_fromManagerOptions != YES)) {
        NSNumber *timeNumber = [NSNumber numberWithInteger:[[NSUserDefaults standardUserDefaults] integerForKey:@"time"]];
        GeneralTimer *timer = [[GeneralTimer alloc] init];
        [timer sendMetrics:seccion seconds:[NSString stringWithFormat:@"%@", timeNumber] access:accessWorker];
    }
    
    if (_fromPush != YES) {
        [self.navigationController popViewControllerAnimated:YES];
    } else {
        ManagerOptionsViewController *solicitud = [[ManagerOptionsViewController alloc]initWithNibName:@"ManagerOptionsViewController" bundle:[NSBundle mainBundle]];
        [self.navigationController.view.layer addAnimation:[Animations CATransitionMoveIn] forKey:nil];
        [self.navigationController pushViewController:solicitud animated:YES];
    }
}

- (IBAction)searchAction:(id)sender {
    [_searchTextField resignFirstResponder];
    _searchOn = YES;
    [self searchService];
}


- (IBAction)monthsAction:(id)sender {
    if (_fromManagerAuto == NO && _fromRequestAuthorization == YES && _noPaymentOn != YES & _monthOn != YES) {
        _noPaymentOn = YES;
        _noControlOn = YES;
        hud = [[YBHud alloc] initWithHudType:DGActivityIndicatorAnimationTypeBallBeat andText:@"Cargando"];
        [hud showInView:self.view animated:YES];
        NSString *idUser = [NSString stringWithFormat:@"%d", [SimplePersistance GetUserInfo].cliente];
        [self managerRequest:idUser option:@"10" workersName:@"" centerNumber:[NSString stringWithFormat:@"%d", _centerNumber] statusCode:@"99" requestCode:nil];
    }
        
    if (_monthOn != YES) {
        _monthOn = YES;
        [self hideShowMonthsView:YES];
    } else {
        _monthOn = NO;
        [self hideShowMonthsView:NO];
    }
}

- (IBAction)monthsImageAction:(id)sender {
    if (_fromManagerAuto == NO && _fromRequestAuthorization == YES && _noPaymentOn != YES & _monthOn != YES) {
        _noPaymentOn = YES;
        _noControlOn = YES;
        hud = [[YBHud alloc] initWithHudType:DGActivityIndicatorAnimationTypeBallBeat andText:@"Cargando"];
        [hud showInView:self.view animated:YES];
        NSString *idUser = [NSString stringWithFormat:@"%d", [SimplePersistance GetUserInfo].cliente];
        [self managerRequest:idUser option:@"10" workersName:@"" centerNumber:@"-1" statusCode:@"99" requestCode:nil];
    }
    
    if (_monthOn != YES) {
        _monthOn = YES;
        [self hideShowMonthsView:YES];
    } else {
        _monthOn = NO;
        [self hideShowMonthsView:NO];
    }
}

- (IBAction)chatButtonAction:(id)sender {
    int manager = [SimplePersistance GetUserInfo].EsGte;
    int substitute = [SimplePersistance GetUserInfo].EsSuplente;
    action.delegate = self;
    if ((manager != 1 && substitute !=1)) {
        [action startZendeskChat:self department:@"Gastos de viaje gerente"];
    } else {
        [action startZendeskChat:self department:@"Gastos de viaje colaborador"];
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

#pragma mark - Table View Delegate
//DELEGADO DE TABLEVIEW

- (NSInteger)tableView:(nonnull UITableView *)tableView numberOfRowsInSection:(NSInteger)section {
    if (_requestsTableView == tableView) {
        return requestItems.count;
    } else if (_controlTableView == tableView) {
        return controlsItems.count;
    } else if (_monthsControlsTableView == tableView) {
        return monthsItems.count;
    }
    return 0;
}

-(NSInteger)numberOfSectionsInTableView:(UITableView *)tableView {
    if ((_requestsTableView == tableView && requestItems.count > 0) ||
        (_controlTableView == tableView && controlsItems.count > 0) ||
        (_monthsControlsTableView == tableView && monthsItems.count > 0)) {
        return 1;
    }
    return 0;
}

-(CGFloat)tableView:(UITableView *)tableView heightForRowAtIndexPath:(NSIndexPath *)indexPath {
    CGFloat baseHeight = 0.0;
    if (_fromManagerAuto == YES && _fromRequestAuthorization == YES) {
        baseHeight = 70.0;
    } else if (_fromManagerAuto == NO && _fromRequestAuthorization == YES) {
        if (_monthsControlsTableView == tableView) {
            WorkerRequestVO *monthstVO = monthsItems[indexPath.row];
            if (monthstVO.des_mes != nil) {
                baseHeight = 40.0;
            } else {
                baseHeight = 70.0;
            }
        } else {
            baseHeight = 70.0;
        }
    } else {
        baseHeight = 51.0;
    }
    return baseHeight + 10.0;
}

-(UIView*)tableView:(UITableView *)tableView viewForHeaderInSection:(NSInteger)section
{
    return nil;
}

-(CGFloat)tableView:(UITableView *)tableView heightForHeaderInSection:(NSInteger)section
{
    return 0.0;
}

-(UITableViewCell *)tableView:(UITableView *)tableView cellForRowAtIndexPath:(NSIndexPath *)indexPath {
    return [self getCellForTableView:indexPath.row withTableView:tableView];
}

-(void)tableView:(UITableView *)tableView didSelectRowAtIndexPath:(NSIndexPath *)indexPath {
    if (_requestsTableView == tableView) {
        RequestControlsTableViewCell *cell = (RequestControlsTableViewCell *)[_requestsTableView cellForRowAtIndexPath: indexPath];
        WorkerRequestVO *requestSelect = requestItems[indexPath.row];
        RequestForExpensesViewController *solicitud = [[RequestForExpensesViewController alloc]initWithNibName:@"RequestForExpensesViewController" bundle:[NSBundle mainBundle]];
        int managerNumber = [SimplePersistance GetUserInfo].EsGte;
        
        int substitute = [SimplePersistance GetUserInfo].EsSuplente;
        
        
        if (managerNumber == 1) {
            
            if (_fromManagerAuto == YES) {
                solicitud.requestCode = [NSString stringWithFormat:@"%d", requestSelect.clv_solicitud];
                
            } else {
                solicitud.requestCode = [NSString stringWithFormat:@"%d", requestSelect.clv_solicitud];
            }
        } else {
            solicitud.requestCode = [NSString stringWithFormat:@"%d", requestSelect.clv_solicitud];
        }
        solicitud.workerVO = requestSelect;
        solicitud.option = @"4";
        solicitud.pending = [NSString stringWithFormat:@"%d", requestSelect.clv_estatus];
        solicitud.colorTextBackground = cell.statusLabel.backgroundColor;
        solicitud.colorText = cell.statusLabel.textColor;
        solicitud.status = requestSelect.clv_estatus;
        solicitud.workerFlow = _workerFlow;
        [self.navigationController pushViewController:solicitud animated:YES];
    } else if (_controlTableView == tableView)  {
        RequestControlsTableViewCell *cell = (RequestControlsTableViewCell *)[_controlTableView cellForRowAtIndexPath: indexPath];
        WorkerRequestVO *controlSelect = controlsItems[indexPath.row];
        RequestForExpensesViewController *solicitud = [[RequestForExpensesViewController alloc]initWithNibName:@"RequestForExpensesViewController" bundle:[NSBundle mainBundle]];
        solicitud.requestCode = controlSelect.control;
        solicitud.workerVO = controlSelect;
        solicitud.option = @"5";
        solicitud.status = controlSelect.clv_estatus;
        solicitud.colorTextBackground = cell.statusLabel.backgroundColor;
        solicitud.colorText = cell.statusLabel.textColor;
        if (_fromManagerAuto != YES && _fromRequestAuthorization != YES) {
            solicitud.workerFlow = YES;
            solicitud.fromWorker = YES;
        } else {
            solicitud.isControlManager = YES;
        }
        BOOL checkTitle = _controlTitleLabel.hidden;
        if (checkTitle == NO) {
            solicitud.isControlManager = NO;
        }
        
        [self.navigationController pushViewController:solicitud animated:YES];
    } else {
        hud = [[YBHud alloc] initWithHudType:DGActivityIndicatorAnimationTypeBallBeat andText:@"Cargando"];
        [hud showInView:self.view animated:YES];
        WorkerRequestVO *monthVO = monthsItems[indexPath.row];
        if (rowSave.count == 0) {
            _controlCheck = YES;
            NSString *idUser;
            NSString *monthCode;
            NSMutableArray *resultCheckMonths = [[[dataOriginal objectForKey:@"data"] objectForKey:@"response"] objectForKey:@"Meses"];
            NSMutableArray *checksMonthsDataOriginal = [[NSMutableArray alloc] init];
            if (resultCheckMonths.count > 0) {
            for(int i=0;i<resultCheckMonths.count;i++) {
                WorkerRequestVO *checkDataOriginalVO = [[WorkerRequestVO alloc] init];
                checkDataOriginalVO = [Parser tryParseData:resultCheckMonths[i] toObjectOfClass:[WorkerRequestVO class]];
                [checksMonthsDataOriginal addObject:checkDataOriginalVO];
                }
            }
            
            for(int i=0;i<originalMonths.count;i++) {
                WorkerRequestVO *checkVO = originalMonths[i];
                WorkerRequestVO *checkOriginalInfoVO = checksMonthsDataOriginal[i];
                if ([monthVO.des_mes isEqualToString:checkVO.des_mes]) {
                    monthCode = [NSString stringWithFormat:@"%d", checkVO.clv_mes];
                    if ([checkOriginalInfoVO.des_mes isEqualToString:monthCode]) {
                    } else {
                        monthCode = [NSString stringWithFormat:@"%d", checkOriginalInfoVO.clv_mes];
                    }
                    
                }
            }
            if ((_fromManagerAuto == NO && _fromRequestAuthorization == YES) ) {
                idUser = [NSString stringWithFormat:@"%@", monthVO.num_empleados];
            } else {
                idUser = [NSString stringWithFormat:@"%d", [SimplePersistance GetUserInfo].cliente];
            }
            [self serviceWorkerRequest:idUser option:@"3" month:monthCode requestCode:nil controlCode:nil position:indexPath.row];
            [rowSave addObject:monthVO.des_mes];
            [_monthsControlsTableView reloadData];
        } else if (monthVO.des_mes == nil) {
            [hud dismiss];
            RequestControlsTableViewCell *cell = (RequestControlsTableViewCell *)[_monthsControlsTableView cellForRowAtIndexPath: indexPath];
            RequestForExpensesViewController *solicitud = [[RequestForExpensesViewController alloc]initWithNibName:@"RequestForExpensesViewController" bundle:[NSBundle mainBundle]];
            solicitud.requestCode = monthVO.control;
            solicitud.workerVO = monthVO;
            solicitud.option = @"5";
            solicitud.payout = YES;
            if (_fromManagerAuto != YES && _fromRequestAuthorization != YES) {
                solicitud.workerFlow = YES;
                solicitud.fromWorker = YES;
            } else {
                solicitud.isControlManager = YES;
            }
            solicitud.colorTextBackground = cell.statusLabel.backgroundColor;
            solicitud.colorText = cell.statusLabel.textColor;
            [monthsItems removeAllObjects];
            _controlCheck = NO;
            [self.navigationController pushViewController:solicitud animated:YES];
        } else {
            if ([rowSave containsObject:monthVO.des_mes]) {
                [monthsItems removeAllObjects];
                [monthsItems addObjectsFromArray:originalMonths];
                _controlCheck = NO;
                [rowSave removeObject:_monthNumberString];
                [_monthsControlsTableView reloadData];
                _monthsTableViewHeight.constant = 0;
                [self hideShowMonthsView:YES];
                [hud dismiss];
            } else {
                _controlCheck = YES;
                NSString *idUser;
                NSString *monthCode;
                NSMutableArray *resultCheckMonths = [[[dataOriginal objectForKey:@"data"] objectForKey:@"response"] objectForKey:@"Meses"];
                NSMutableArray *checksMonthsDataOriginal = [[NSMutableArray alloc] init];
                if (resultCheckMonths.count > 0) {
                for(int i=0;i<resultCheckMonths.count;i++) {
                    WorkerRequestVO *checkDataOriginalVO = [[WorkerRequestVO alloc] init];
                    checkDataOriginalVO = [Parser tryParseData:resultCheckMonths[i] toObjectOfClass:[WorkerRequestVO class]];
                    [checksMonthsDataOriginal addObject:checkDataOriginalVO];
                    }
                }
                
                for(int i=0;i<originalMonths.count;i++) {
                    WorkerRequestVO *checkVO = originalMonths[i];
                    WorkerRequestVO *checkOriginalInfoVO = checksMonthsDataOriginal[i];
                    if ([monthVO.des_mes isEqualToString:checkVO.des_mes]) {
                        monthCode = [NSString stringWithFormat:@"%d", checkVO.clv_mes];
                        if ([checkOriginalInfoVO.des_mes isEqualToString:monthCode]) {
                        } else {
                            monthCode = [NSString stringWithFormat:@"%d", checkOriginalInfoVO.clv_mes];
                        }
                        
                    }
                }
                if ((_fromManagerAuto == NO && _fromRequestAuthorization == YES) ) {
                    idUser = [NSString stringWithFormat:@"%@", monthVO.num_empleados];
                } else {
                    idUser = [NSString stringWithFormat:@"%d", [SimplePersistance GetUserInfo].cliente];
                }
                [monthsItems removeAllObjects];
                [monthsItems addObjectsFromArray:originalMonths];
                [rowSave removeObject:_monthNumberString];
                if (indexPath.row <= _monthSection) {
                     [self serviceWorkerRequest:idUser option:@"3" month:monthCode requestCode:nil controlCode:nil position:indexPath.row];
                     [rowSave addObject:monthVO.des_mes];
                } else {
                    NSUInteger count = indexPath.row;
                    int newValue = (int)count;
                    newValue = newValue - _monthSection;
                    if (newValue < 0 ) {
                        newValue = newValue * -1;
                    }
                    NSString *idUser;
                    if ((_fromManagerAuto == NO && _fromRequestAuthorization == YES) ) {
                        idUser = [NSString stringWithFormat:@"%@", monthVO.num_empleados];
                    } else {
                        idUser = [NSString stringWithFormat:@"%d", [SimplePersistance GetUserInfo].cliente];
                    }
                    [self serviceWorkerRequest:idUser option:@"3" month:monthCode requestCode:nil controlCode:nil position:newValue];
                    [rowSave addObject:monthVO.des_mes];
                }
                [_monthsControlsTableView reloadData];
            }
        }
        _monthNumberString = monthVO.des_mes;
    }
    
}

//Configuracion de la celda
-(UITableViewCell *)getCellForTableView:(NSInteger)position withTableView:(UITableView *)tableView {
    [tableView registerNib:[UINib nibWithNibName:@"RequestControlsTableViewCell" bundle:[NSBundle mainBundle]] forCellReuseIdentifier:CELL_LIST_ID];
    RequestControlsTableViewCell *listCell = [tableView dequeueReusableCellWithIdentifier:CELL_LIST_ID];
    if(!listCell)
    {
        listCell = [[RequestControlsTableViewCell alloc]initWithStyle:UITableViewCellStyleDefault reuseIdentifier:CELL_LIST_ID];
        
    }
    
    if (_requestsTableView == tableView && requestItems.count >0) {
        WorkerRequestVO *requestVO = requestItems[position];
        if (requestVO.CLV_CONTROL == 1) {
            listCell.requestNumberLabel.text = [requestVO.des_solicitud capitalizedString];
        } else {
            listCell.requestNumberLabel.text = [NSString stringWithFormat:@"%d", requestVO.CLV_CONTROL];
            [listCell.requestNumberLabel setHidden:YES];
        }
        listCell.travelDestinyLabel.text = requestVO.itinerario;
        listCell.startDateLabel.text = requestVO.fechasalida;
        listCell.endDateLabel.text = requestVO.fecharegreso;
        requestVO.estatus = [requestVO.estatus capitalizedString];
        listCell.statusLabel.text = requestVO.estatus;
        if (requestVO.tipo == 1) {
            listCell.requestNumberLabel.text = [NSString stringWithFormat:@"%d", requestVO.CLV_CONTROL];
        } else {
            listCell.requestNumberLabel.text = [NSString stringWithFormat:@"%d", requestVO.clv_solicitud];
        }
        
        listCell.statusLabel.backgroundColor = [Utils colorWithHexString:requestVO.des_color];
        [listCell.statusLabel setTextColor:[Utils colorWithHexString:requestVO.des_colorletra]];
        if (requestVO.tipo == 1) {
//            listCell.complementLabel.text = @"";
            [listCell.requestNumberLabel setHidden:NO];
            listCell.complementLabel.text = [requestVO.des_solicitud capitalizedString];
            [listCell.complementLabel setHidden:NO];
        } else {
            [listCell.requestNumberLabel setHidden:YES];
            [listCell.complementLabel setHidden:YES];
        }
        
        
        if (_fromManagerAuto == YES && _fromRequestAuthorization == YES) {
            [listCell nameView];
            [listCell.workerNameLabel setHidden: NO];
            listCell.workerNameLabel.text = [requestVO.nomviajero capitalizedString];
            listCell.statusLabel.text = [requestVO.nom_estatus capitalizedString];
        } else if (_fromManagerAuto == NO && _fromRequestAuthorization == YES) {
            [listCell nameView];
            [listCell.workerNameLabel setHidden: NO];
            listCell.workerNameLabel.text = requestVO.nomviajero;
            listCell.statusLabel.text = [requestVO.nom_estatus capitalizedString];
        }
        
//        if (requestVO.clv_estatus == 0) {
//            [listCell statusView:0 text:requestVO.estatus];
//        } else if (requestVO.clv_estatus == 1 || requestVO.clv_estatus == 2) {
//            [listCell statusView:1 text:requestVO.estatus];
//        } else if (requestVO.clv_estatus == 3 || requestVO.clv_estatus == 5) {
//            [listCell statusView:3 text:requestVO.estatus];
//        }
    } else if (_controlTableView == tableView && controlsItems > 0)  {
        WorkerRequestVO *controlVO = controlsItems[position];
        listCell.requestNumberLabel.text = [NSString stringWithFormat:@"%@", controlVO.control];
        listCell.travelDestinyLabel.text = controlVO.itinerario;
        listCell.startDateLabel.text = controlVO.fec_salida;
        listCell.endDateLabel.text = controlVO.fec_regreso;
        listCell.statusLabel.text =[NSString stringWithFormat:@"%@", controlVO.estatus];
        //listCell.statusLabel.text = [controlVO.estatus capitalizedString];
        listCell.statusLabel.backgroundColor = [Utils colorWithHexString:controlVO.des_color];
        [listCell.statusLabel setTextColor:[Utils colorWithHexString:controlVO.des_colorletra]];
        if ([listCell.statusLabel.text containsString:@"Erh"]) {
            NSString *statusFix = listCell.statusLabel.text;
            statusFix = [statusFix stringByReplacingOccurrencesOfString:@"Erh" withString:@"ERH"];
            listCell.statusLabel.text = statusFix;
        }
        if (_fromManagerAuto == NO && _fromRequestAuthorization == YES) {
            [listCell nameView];
            [listCell.workerNameLabel setHidden: NO];
            listCell.workerNameLabel.text = [controlVO.nom_viajero capitalizedString];
            listCell.statusLabel.text =[NSString stringWithFormat:@"%@", controlVO.estatus];
            //listCell.statusLabel.text = [controlVO.estatus capitalizedString];
            if ([listCell.statusLabel.text containsString:@"Erh"]) {
                NSString *statusFix = listCell.statusLabel.text;
                statusFix = [statusFix stringByReplacingOccurrencesOfString:@"Erh" withString:@"ERH"];
                listCell.statusLabel.text = statusFix;
            }
        }
//        if (controlVO.clv_estatus == 0) {
//            [listCell statusView:2 text:controlVO.estatus];
//        } else if (controlVO.clv_estatus == 1 || controlVO.clv_estatus == 3 || controlVO.clv_estatus == 7) {
//            [listCell statusView:1 text:controlVO.estatus];
//        } else if (controlVO.clv_estatus == 2 || controlVO.clv_estatus == 4 || controlVO.clv_estatus == 8) {
//            [listCell statusView:3 text:controlVO.estatus];
//        }
    } else if (monthsItems.count > 0) {
        WorkerRequestVO *monthstVO = monthsItems[position];
        if (monthstVO.clv_mes == 0) {
            monthstVO.clv_mes = 1;
        }
        if (monthstVO.clv_mes != 0 && monthstVO.des_mes != nil) {
            if (monthstVO.clv_mes == 1) {
                monthstVO.clv_mes = 0;
            }
            [tableView registerNib:[UINib nibWithNibName:@"MonthRequestTableViewCellTableViewCell" bundle:[NSBundle mainBundle]] forCellReuseIdentifier:@"MonthRequestCell"];
            MonthRequestTableViewCellTableViewCell *monthCell = [tableView dequeueReusableCellWithIdentifier:@"MonthRequestCell"];
            if(!monthCell)
            {
                monthCell = [[MonthRequestTableViewCellTableViewCell alloc]initWithStyle:UITableViewCellStyleDefault reuseIdentifier:@"MonthRequestCell"];
                
            }
            
            monthCell.montLabel.text = [NSString stringWithFormat:@"%@", monthstVO.des_mes];
            monthCell.selectionStyle = UITableViewCellSelectionStyleNone;
            monthCell.layer.cornerRadius = 5;
            return monthCell;
        } else {
            listCell.requestNumberLabel.text = [NSString stringWithFormat:@"%@", monthstVO.control];
            listCell.travelDestinyLabel.text = monthstVO.itinerario;
            listCell.startDateLabel.text = monthstVO.fec_salida;
            listCell.endDateLabel.text = monthstVO.fec_regreso;
            listCell.statusLabel.text = [monthstVO.estatus capitalizedString];
            listCell.statusLabel.backgroundColor = [Utils colorWithHexString:monthstVO.des_color];
            [listCell.statusLabel setTextColor:[Utils colorWithHexString:monthstVO.des_colorletra]];
            if (_fromManagerAuto == NO && _fromRequestAuthorization == YES) {
                [listCell nameView];
                [listCell.workerNameLabel setHidden: NO];
                listCell.workerNameLabel.text = [monthstVO.nomviajero capitalizedString];
                listCell.statusLabel.text = [monthstVO.estatus capitalizedString];
            }
//            if (monthstVO.clv_estatus == 99) {
//                [listCell statusView:4 text:monthstVO.estatus];
//            } else if (monthstVO.clv_estatus == 98) {
//                [listCell statusView:6 text:monthstVO.estatus];
//            } else {
//                [listCell statusView:5 text:monthstVO.estatus];
//            }
            listCell.selectionStyle = UITableViewCellSelectionStyleNone;
           // listCell.layer.shadowColor = [UIColor colorWithRed:0.0f / 255.0f green:70.0f / 255.0f blue:149.0f / 255.0f alpha:0.50f].CGColor;
            listCell.layer.shadowOffset = CGSizeMake(0, 4);
            listCell.layer.shadowRadius = 3.0;
            listCell.layer.shadowOpacity = 0.5;
            listCell.layer.cornerRadius = 6;
            return listCell;
        }
        
    }
    
    listCell.selectionStyle = UITableViewCellSelectionStyleNone;
   // listCell.layer.shadowColor = [UIColor colorWithRed:0.0f / 255.0f green:70.0f / 255.0f blue:149.0f / 255.0f alpha:0.50f].CGColor;
    listCell.layer.shadowOffset = CGSizeMake(0, 4);
    listCell.layer.shadowRadius = 3.0;
    listCell.layer.shadowOpacity = 0.5;
    listCell.layer.cornerRadius = 6;
    
    return listCell;
}

#pragma mark - Location Manager // Recheability

- (void)connected {
    //SE REVISA CONEXIÓN A INTERNET
    Reachability *reach = [Reachability reachabilityForInternetConnection];
    
    if ([reach currentReachabilityStatus]) {
//        [self conexionViewSuccess];
        [self startService];
    } else {
        if(![[ReachabilityManager sharedInstance] isReachable]){
            [self presentViewController:[Alerts showNewAlertWithTitle:@"Atención" andMessage:@"Servicio no disponible en este momento, intente más tarde" titleButton:@"Aceptar" setAcceptBlock:^{
                 [self.navigationController popViewControllerAnimated:YES];
            } btnCancel:NO andSetCancel:nil errorCode:nil whitFontSize:0] animated:YES completion:nil];
        }
    }
}

//LLAMADO DE SERVICIO
-(void)startService {
    NSString *idUser = [NSString stringWithFormat:@"%d", [SimplePersistance GetUserInfo].cliente];
    if (_fromRequestAuthorization == YES) {
        [self managerRequest:idUser option:@"6" workersName:nil centerNumber:nil statusCode:nil requestCode:nil];
    } else {
        [self serviceWorkerRequest:idUser option:@"1" month:nil requestCode:nil controlCode:nil position:0];
    }
}


-(void)serviceWorkerRequest:(NSString *)employeNumber option:(NSString *)optionNumber month:(NSString *)monthCode requestCode:(NSString *)requestCode controlCode:(NSString *)controltCode position:(NSInteger)position {
    [WorkerRequestWSFacade workersRequests:employeNumber option:optionNumber month:monthCode requestCode:requestCode controlCode:controltCode successBlock:^(id data) {
        BaseWSResponseVO *responseData = [Parser tryParseData:[data objectForKey:@"meta"] toObjectOfClass:[BaseWSResponseVO class]];
        if([responseData.status isEqualToString:@"ERROR"]){
            // ERROR
            GeneralTimer *timer = [[GeneralTimer alloc] init];
            [timer stopTimer];
            NSMutableArray *result = [[data objectForKey:@"data"] objectForKey:@"response"];
            NSString *errorCode = [NSString stringWithFormat:@"%@", [result valueForKey:@"errorCode"]];
            [self presentViewController:[Alerts showNewAlertWithTitle:@"Alerta" andMessage:@"Servicio no disponible en este momento, intente más tarde" titleButton:@"Aceptar" setAcceptBlock:^{
                if ([errorCode isEqualToString:@"-6"]) {
                    LogOutHelper *navigation = [[LogOutHelper alloc] init];
                    [navigation logOutNavigation:self.navigationController];
                }else{
                    [self.navigationController popViewControllerAnimated:YES];
                }
            } btnCancel:NO andSetCancel:nil errorCode:errorCode whitFontSize:0] animated:YES completion:nil];
        } else {
            if (_controlCheck != YES) {
                NSMutableArray *resultsRequestArray = [[NSMutableArray alloc] init];
                NSMutableArray *resultForRequests = [[[data objectForKey:@"data"] objectForKey:@"response"] objectForKey:@"Solicitudes-Complementos"];
                
                NSMutableArray *resultsControlArray = [[NSMutableArray alloc] init];
                NSMutableArray *resultForControl = [[[data objectForKey:@"data"] objectForKey:@"response"] objectForKey:@"Controles"];
                
                NSMutableArray *resultsPayOutArray = [[NSMutableArray alloc] init];
                NSMutableArray *resultForPayOut = [[[data objectForKey:@"data"] objectForKey:@"response"] objectForKey:@"Meses"];
                
                if (resultForRequests.count > 0) {
                    for(int i=0;i<resultForRequests.count;i++) {
                        WorkerRequestVO *workerVO = [[WorkerRequestVO alloc] init];
                        workerVO = [Parser tryParseData:resultForRequests[i] toObjectOfClass:[WorkerRequestVO class]];
                        [resultsRequestArray addObject:workerVO];
                    }
                    requestItems = resultsRequestArray;
                    [_requestsTableView reloadData];
                    [self hideShowRequestView:YES];
                } else {
                    [_requestSubTitlesLabel setHidden:YES];
                    [_noRequestLabel setHidden:NO];
                    _requestTableViewHeight.constant = 0;
                    _controlToRequestConstraint.constant = 0;
                    _requestSize = 0;
                    _noRequestLabel.text = @"No hay solicitudes disponibles";
                    //[self hideShowRequestView:NO];
                }
                
                if (resultForControl.count > 0) {
                    for(int i=0;i<resultForControl.count;i++) {
                        WorkerRequestVO *controlVO = [[WorkerRequestVO alloc] init];
                        controlVO = [Parser tryParseData:resultForControl[i] toObjectOfClass:[WorkerRequestVO class]];
                        [resultsControlArray addObject:controlVO];
                    }
                    controlsItems = resultsControlArray;
                    [_controlTableView reloadData];
                    [self hideShowControlView:YES];
                } else {
                    [_controlSubtitlesLabel setHidden:YES];
                    [_noControlLabel setHidden:NO];
                    _controlTableViewHeight.constant = 0;
                    _monthsToControlTopConstraint.constant = 0;
                    _monthsToCOntrolImageConstraint.constant = 0;
                    _controlSize = 0;
                    _noControlLabel.text = @"No hay controles disponibles";
//                    [self hideShowControlView:NO];
                }
                
                if (resultForPayOut.count > 0) {
                    for(int i=0;i<resultForPayOut.count;i++) {
                        WorkerRequestVO *monthsVO = [[WorkerRequestVO alloc] init];
                        monthsVO = [Parser tryParseData:resultForPayOut[i] toObjectOfClass:[WorkerRequestVO class]];
                        [resultsPayOutArray addObject:monthsVO];
                    }
                    
                    
                    dataOriginal = data;
                    
                    NSMutableArray *originalMonthsArray = [[NSMutableArray alloc] init];
                    for(int i=0;i<resultForPayOut.count;i++) {
                        WorkerRequestVO *originalVO = [[WorkerRequestVO alloc] init];
                        originalVO = [Parser tryParseData:resultForPayOut[i] toObjectOfClass:[WorkerRequestVO class]];
                        [originalMonthsArray addObject:originalVO];
                    }
                    
                    originalMonths = [NSArray arrayWithArray:originalMonthsArray];
                    monthsItems = resultsPayOutArray;
                    [self hideShowMonthsView:NO];
                    [_monthsImageButton setImage:[UIImage imageNamed:@"icnArrowDown"] forState:UIControlStateNormal];
//                    if (resultForRequests.count == 0 && resultForControl.count == 0) {
//                        _controlToRequestConstraint.constant = 0;
//                        _requestToSearchTopConstraint.constant = 0;
//                        _searchTopViewConstraint.constant = 0;
////                        [self hideShowRequestView:NO];
////                        [self hideShowControlView:NO];
//                    }
                    
                    [_monthsControlsTableView reloadData];
                } else {
                    [self hideShowMonthsView:NO];
                    [_monthsImageButton setHidden:NO];
                    [_monthsControlTitleLabel setHidden:NO];
                    [_monthsImageButton setUserInteractionEnabled:NO];
                    [_monthsControlTitleLabel setUserInteractionEnabled:NO];
                    [_noMonthsLabel setHidden:NO];
                    _noMonthsLabel.text = @"No hay controles disponibles";
                    [_monthsImageButton setImage:[UIImage imageNamed:@"icnArrowDown"] forState:UIControlStateNormal];
                }
                [self.view setNeedsDisplay];
            } else {
                NSMutableArray *resultForMonth = [[[data objectForKey:@"data"] objectForKey:@"response"] objectForKey:@"Controles"];
                
                for(int i=0;i<resultForMonth.count;i++) {
                    WorkerRequestVO *controlPayOutVO = [[WorkerRequestVO alloc] init];
                    controlPayOutVO = [Parser tryParseData:resultForMonth[i] toObjectOfClass:[WorkerRequestVO class]];
                    NSString *clvStatus = [NSString stringWithFormat:@"%@", [resultForMonth valueForKey:@"clv_estatus"]];
                    controlPayOutVO.clv_estatus_string = clvStatus;
                    [monthsItems insertObject:controlPayOutVO atIndex:position + i+1];
                }
                
                NSNumber *newNumber = [NSNumber numberWithInteger:resultForMonth.count];
                _monthSection = [newNumber intValue];
                [_monthsControlsTableView reloadData];
                
                [self hideShowMonthsView:YES];
    //                int newMonthSize = (int)monthsItems.count * 70;
    //                _monthsTableViewHeight.constant = newMonthSize;
    //                if (_controlCheck == YES) {
    //                    _monthSize = newMonthSize - 190;
    //                    _monthSize = _monthSize * -1;
    //                }
                [self.view setNeedsDisplay];
                [hud dismiss];
//                [_monthsControlsTableView beginUpdates];
//                [_monthsControlsTableView endUpdates];
            }
            
            
            dispatch_after(dispatch_time(DISPATCH_TIME_NOW, (int64_t)(1.0 * NSEC_PER_SEC)), dispatch_get_main_queue(), ^{
                [hud dismiss];
            });
        }
    } errorBlock:^(id error) {
        [self presentViewController:[Alerts showNewAlertWithTitle:@"Alerta" andMessage:@"Servicio no disponible en este momento, intente más tarde" titleButton:@"Aceptar" setAcceptBlock:^{
            GeneralTimer *timer = [[GeneralTimer alloc] init];
            [timer stopTimer];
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

#pragma mark - views

-(void)hideShowRequestView:(BOOL)check {
    if (check != YES) {
        [_requestsTableView setHidden:YES];
        [_requestsTableView setHidden:YES];
        [_requestTitleLabel setHidden:YES];
        [_requestSubTitlesLabel setHidden:YES];
        _requestTitleHeight.constant = 0;
        _requestSubtitleHeight.constant = 0;
        _requestTableViewHeight.constant = 0;
        int manager = [SimplePersistance GetUserInfo].EsGte;
        int substitute = [SimplePersistance GetUserInfo].EsSuplente;
        if ((manager != 1 && manager !=0) || (substitute != 1 && substitute !=0)) {
            _controlToRequestConstraint.constant = 0;
            _requestToSearchTopConstraint.constant = 0;
            _searchTopViewConstraint.constant = 0;
        }
        _requestSize = 0;
    } else {
        [_requestsTableView setHidden:NO];
        [_requestTitleLabel setHidden:NO];
        [_requestSubTitlesLabel setHidden:NO];
        _requestTitleHeight.constant = 23;
        _requestSubtitleHeight.constant = 14;
        [self updateTableViewHeightFromContent:_requestsTableView constraint:_requestTableViewHeight];
        _requestSize = _requestTableViewHeight.constant;
    }
}

-(void)hideShowControlView:(BOOL)check {
    dispatch_async(dispatch_get_main_queue(), ^{
    if (check != YES) {
        [_controlTableView setHidden:YES];
        [_controlTitleLabel setHidden:YES];
        [_controlSubtitlesLabel setHidden:YES];
        _controlTitleHeight.constant = 0;
        _controlSubtitlesHeight.constant = 0;
        _controlTableViewHeight.constant = 0;
        _controlSize = 0;
    } else {
        [_controlTableView setHidden:NO];
        [_controlTitleLabel setHidden:NO];
        if (controlsItems.count  > 0) {
            [_controlSubtitlesLabel setHidden:NO];
        } else {
            [_controlSubtitlesLabel setHidden:YES];
        }
        _controlTitleHeight.constant = 23;
        _controlSubtitlesHeight.constant = 14;
        [self updateTableViewHeightFromContent:_controlTableView constraint:_controlTableViewHeight];
        _controlSize = _controlTableViewHeight.constant;
    }
        [self.view setNeedsDisplay];
    });
}

-(void)hideShowMonthsView:(BOOL)check {
    if (check != YES) {
        [_monthsControlsTableView setHidden:YES];
        [_monthsImageButton setImage:[UIImage imageNamed:@"icnArrowDown"] forState:UIControlStateNormal];
        //        [_monthsControlTitleLabel setHidden:YES];
        //        [_monthsImageButton setHidden:YES];
        //        _monthsTitleHeight.constant = 0;
        _monthsTableViewHeight.constant = 0;
        _monthSize = -160;
    } else {
        [_monthsControlsTableView setHidden:NO];
        [_monthsImageButton setImage:[UIImage imageNamed:@"icnArrowUp"] forState:UIControlStateNormal];
        //        [_monthsControlTitleLabel setHidden:NO];
        //        [_monthsImageButton setHidden:NO];
        //        _monthsTitleHeight.constant = 23;
        [self updateTableViewHeightFromContent:_monthsControlsTableView constraint:_monthsTableViewHeight];
        _monthSize = _monthsTableViewHeight.constant;
    }
    dispatch_async(dispatch_get_main_queue(), ^{
        [self.view setNeedsDisplay];
    });
    
}

-(void)hideShowSearchView:(BOOL)check {
    if (check != YES) {
        [_searchView setHidden:YES];
        _searchViewHeight.constant = 0;
        _searchSize = 146;
    } else {
        [_searchView setHidden:NO];
        _searchViewHeight.constant = 146;
        _searchSize = 0;
    }
}

#pragma mark - WS for Manager
//LLAMADO DE SERVICIO PARA GERENTE

-(void)managerRequest:(NSString *)employeNumber option:(NSString *)optionNumber workersName:(NSString *)workersName centerNumber:(NSString *)centerNumber statusCode:(NSString *)statusCode requestCode:(NSString *)requestCode {
    [ManagerRequestWSFacade managerRequests:employeNumber option:optionNumber workersName:workersName centerNumber:centerNumber statusCode:statusCode requestCode:requestCode successBlock:^(id data) {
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
            if ([optionNumber isEqualToString:@"6"]) {
                NSMutableArray *resultCentersArray = [[NSMutableArray alloc] init];
                NSMutableArray *resultCenter = [[[data objectForKey:@"data"] objectForKey:@"response"] objectForKey:@"Centros"];
                
                NSMutableArray *resultsStatusArray = [[NSMutableArray alloc] init];
                NSMutableArray *resultForStatus = [[[data objectForKey:@"data"] objectForKey:@"response"] objectForKey:@"Estatus"];
                
                if (resultCenter.count > 0) {
                    for(int i=0;i<resultCenter.count;i++) {
                        ActiveControlsPayOut *centervO = [[ActiveControlsPayOut alloc] init];
                        centervO = [Parser tryParseData:resultCenter[i] toObjectOfClass:[ActiveControlsPayOut class]];
                        [resultCentersArray addObject:centervO];
                        if (i == 0) {
                            _centerTextField.text = centervO.nom_centro;
                        }
                    }
                    centerItems = resultCentersArray;
                } else {
                    
                }
                
                if (resultForStatus.count > 0) {
                    for(int i=0;i<resultForStatus.count;i++) {
                        ActiveControlsPayOut *statusVO = [[ActiveControlsPayOut alloc] init];
                        statusVO = [Parser tryParseData:resultForStatus[i] toObjectOfClass:[ActiveControlsPayOut class]];
                        if (i == 0) {
                            _statusTextField.text = statusVO.nom_estatus_liq;
                        }
                        [resultsStatusArray addObject:statusVO];
                        
                    }
                    statusItems = resultsStatusArray;
                } else {
                    
                }
                [self hideShowRequestView:NO];
                [self hideShowMonthsView:NO];
                [self hideShowControlView:NO];
                [_monthsImageButton setHidden:YES];
                [_monthsControlTitleLabel setHidden:YES];
                [_monthsControlTitleLabel setUserInteractionEnabled:NO];
                [_monthsImageButton setUserInteractionEnabled:NO];
                [_monthsImageButton setImage:[UIImage imageNamed:@"icnArrowDown"] forState:UIControlStateNormal];
//                if (_fromManagerAuto == NO) {
//
//                } else {
////                    [hud dismiss];
//                }
                
//                NSString *idUser = [NSString stringWithFormat:@"%d", [SimplePersistance GetUserInfo].cliente];
//                [self managerRequest:idUser option:@"1" workersName:nil centerNumber:nil statusCode:nil requestCode:nil];
                NSString *idUser = [NSString stringWithFormat:@"%d", [SimplePersistance GetUserInfo].cliente];
                if (_fromRequestAuthorization == YES && _fromManagerAuto == NO) {
                    [self managerRequest:idUser option:@"10" workersName:@"" centerNumber:@"-1" statusCode:@"1" requestCode:nil];
                    _headerTitleLabel.text = @"Consulta de liquidaciones";
                } else if (_fromRequestAuthorization == YES && _fromManagerAuto == YES) {
                    _headerTitleLabel.text = @"Autorizar solicitudes";
                    [self managerRequest:idUser option:@"7" workersName:@"" centerNumber:@"-1" statusCode:@"1" requestCode:nil];
                }
                _centerNumber = -1;
                _statusNumber = 1;
                
            } else {
                NSMutableArray *resultsRequestArray = [[NSMutableArray alloc] init];
                NSMutableArray *resultForRequests = [[[data objectForKey:@"data"] objectForKey:@"response"] objectForKey:@"Solicitudes-Complementos"];
                
                NSMutableArray *resultsControlArray = [[NSMutableArray alloc] init];
                NSMutableArray *resultForControl = [[[data objectForKey:@"data"] objectForKey:@"response"] objectForKey:@"Controles"];
                
                NSMutableArray *resultsPayOutArray = [[NSMutableArray alloc] init];
                NSMutableArray *resultForPayOut = [[[data objectForKey:@"data"] objectForKey:@"response"] objectForKey:@"Meses"];
                
                if (resultForRequests.count > 0) {
                    for(int i=0;i<resultForRequests.count;i++) {
                        WorkerRequestVO *workerVO = [[WorkerRequestVO alloc] init];
                        workerVO = [Parser tryParseData:resultForRequests[i] toObjectOfClass:[WorkerRequestVO class]];
                        if ([workerVO.nom_estatus containsString:@"RECHAZADA"]) {
                        } else if ([workerVO.nom_estatus containsString:@"CANCELADA"]) {
                        } else {
                            [resultsRequestArray addObject:workerVO];
                        }
                    }
                    requestItems = resultsRequestArray;
                    [self hideShowRequestView:YES];
                    [_noRequestLabel setHidden:YES];
                    [_requestsTableView reloadData];
                    int newMonthSize = (int)requestItems.count * 80;
                    _requestTableViewHeight.constant = newMonthSize;
                } else {
                    [self hideShowRequestView:NO];
                    if (_searchOn == YES && _fromManagerAuto == YES && _fromRequestAuthorization == YES) {
                        NSNumber *estado = [[[data objectForKey:@"data"] objectForKey:@"response"] objectForKey:@"Estado"];
                        int estadoInt = [estado intValue];
                        if (estadoInt == 1) {
                            [hud dismiss];
//                            NSString * errorMessage = [NSString stringWithFormat:@"%@", [[[data objectForKey:@"data"] objectForKey:@"response"] objectForKey:@"Mensaje"]];
                            [requestItems removeAllObjects];
                            [_requestsTableView reloadData];
                            [self hideShowRequestView:YES];
                            [_requestSubTitlesLabel setHidden:YES];
                            [_noRequestLabel setHidden:NO];
                            _noRequestLabel.text = @"No hay solicitudes disponibles";
                            [_requestsTableView setHidden:YES];
//                            [self showNewAlertWithTitle:@"Alerta" andMessage:errorMessage titleButton:@"Aceptar" setAcceptBlock:nil btnCancel:NO andSetCancel:nil];
                        }
                    } else {
                        if (_fromManagerAuto == YES && _fromRequestAuthorization == YES) {
                            [self hideShowRequestView:YES];
                            [_requestSubTitlesLabel setHidden:YES];
                            [_noRequestLabel setHidden:NO];
                            _noRequestLabel.text = @"No hay solicitudes disponibles";
                        }
                    }
                    if ((_searchOn == YES && _fromManagerAuto == NO && _fromRequestAuthorization == YES) || (_searchOn == YES && _fromManagerAuto == YES && _fromRequestAuthorization == YES)) {
                        _searchOn = YES;
                    } else {
                        _searchOn = NO;
                    }
                }
                
                if ([statusCode isEqualToString:@"99"] && _fromManagerAuto == NO && _fromRequestAuthorization == YES && _noPaymentOn == YES) {
                    if (resultForPayOut.count > 0) {
                        for(int i=0;i<resultForPayOut.count;i++) {
                            WorkerRequestVO *monthsVO = [[WorkerRequestVO alloc] init];
                            monthsVO = [Parser tryParseData:resultForPayOut[i] toObjectOfClass:[WorkerRequestVO class]];
                            [resultsPayOutArray addObject:monthsVO];
                        }
                        
                        dataOriginal = data;
                        
                        NSMutableArray *originalMonthsArray = [[NSMutableArray alloc] init];
                        for(int i=0;i<resultForPayOut.count;i++) {
                            WorkerRequestVO *originalVO = [[WorkerRequestVO alloc] init];
                            originalVO = [Parser tryParseData:resultForPayOut[i] toObjectOfClass:[WorkerRequestVO class]];
                            [originalMonthsArray addObject:originalVO];
                       }
                                           
                        originalMonths = [NSArray arrayWithArray:originalMonthsArray];
                        monthsItems = resultsPayOutArray;
                                        
                        [_monthsControlsTableView reloadData];
                    //                    [_monthsControlsTableView setHidden:NO];
                    //                    [_monthsImageButton setHidden:NO];
                        [_noMonthsLabel setHidden:YES];
                        [_monthsControlTitleLabel setUserInteractionEnabled:YES];
                        [_monthsControlTitleLabel setHidden:NO];
                        [_monthsImageButton setUserInteractionEnabled:YES];
                    //                    [self hideShowMonthsView:NO];
                        [_monthsControlsTableView setHidden:NO];
                        [self hideShowMonthsView:YES];
                    } else {
                        [self hideShowMonthsView:NO];
                        [_monthsImageButton setHidden:YES];
                        [_monthsControlTitleLabel setHidden:YES];
                        [_monthsControlTitleLabel setUserInteractionEnabled:NO];
                        [monthsItems removeAllObjects];
                        [_monthsControlsTableView reloadData];
                        [_monthsImageButton setUserInteractionEnabled:NO];
                        if (_fromManagerAuto == NO && _fromRequestAuthorization == YES) {
                        [_monthsImageButton setHidden:NO];
                        [_monthsControlTitleLabel setHidden:NO];
                        [_monthsControlTitleLabel setUserInteractionEnabled:YES];
                        [_monthsImageButton setUserInteractionEnabled:YES];
                        [_noMonthsLabel setHidden:NO];
                        if (resultForPayOut.count == 0) {
                                _noControlOn = NO;
                                _noMonthsLabel.text = @"No hay controles disponibles";
                        }
                                                
                    _controlSize = 0;
                    }
                    }
                } else {
                    if (resultForControl.count > 0) {
                        for(int i=0;i<resultForControl.count;i++) {
                            WorkerRequestVO *controlVO = [[WorkerRequestVO alloc] init];
                            controlVO = [Parser tryParseData:resultForControl[i] toObjectOfClass:[WorkerRequestVO class]];
                            [resultsControlArray addObject:controlVO];
                        }
                        controlsItems = resultsControlArray;
                        [_controlTableView reloadData];
                        [_controlTableView setHidden:NO];
                        [_noControlLabel setHidden:YES];
                        _monthsToControlTopConstraint.constant = 25;
                        _monthsToCOntrolImageConstraint.constant = 25;
                        [self hideShowControlView:YES];
                        
                    } else {
                        [_noControlLabel setHidden:YES];
                        if (controlsItems.count > 0 && resultForControl.count != 0) {
                            
                        } else {
                            if (_noControlOn != YES) {
                                [self hideShowControlView:NO];
                                if (_searchOn == YES) {
                                    NSNumber *estado = [[[data objectForKey:@"data"] objectForKey:@"response"] objectForKey:@"Estado"];
                                    int estadoInt = [estado intValue];
                                    if (estadoInt == 1 || estadoInt == 0) {
                                        [hud dismiss];
                                        [self hideShowControlView:YES];
                                        [_controlSubtitlesLabel setHidden:YES];
                                        [_noControlLabel setHidden:NO];
                                        _noControlLabel.text = @"No hay controles disponibles";
                                        [_controlSubtitlesLabel setHidden:YES];
                                        _controlTableViewHeight.constant = 0;
                                        _monthsToControlTopConstraint.constant = 0;
                                        _monthsToCOntrolImageConstraint.constant = 0;
                                        [controlsItems removeAllObjects];
                                        [_controlTableView reloadData];
                                        _requestSize = 494;
                                        [_controlTableView setHidden:YES];
                                    }
                                } else {
                                    if (_fromManagerAuto == NO && _fromRequestAuthorization == YES) {
                                        [self hideShowControlView:YES];
                                        [_controlSubtitlesLabel setHidden:YES];
                                        [_noControlLabel setHidden:NO];
                                        [controlsItems removeAllObjects];
                                        [_controlTableView reloadData];
                                        _noControlLabel.text = @"No hay controles disponibles";
                                        [_controlSubtitlesLabel setHidden:YES];
                                        _controlTableViewHeight.constant = 0;
                                        _monthsToControlTopConstraint.constant = 0;
                                        _monthsToCOntrolImageConstraint.constant = 0;
                                        _requestSize = 494;
                                    }
                                }
                                
                            }
                        }
                        
                    }
                    
                    if (resultForPayOut.count > 0 & _searchOn != YES) {
                        [monthsItems removeAllObjects];
                        [_monthsControlsTableView reloadData];
                        for(int i=0;i<resultForPayOut.count;i++) {
                                WorkerRequestVO *monthsVO = [[WorkerRequestVO alloc] init];
                                monthsVO = [Parser tryParseData:resultForPayOut[i] toObjectOfClass:[WorkerRequestVO class]];
                                [resultsPayOutArray addObject:monthsVO];
                        }
                        
                        dataOriginal = data;
                        
                        NSMutableArray *originalMonthsArray = [[NSMutableArray alloc] init];
                        for(int i=0;i<resultForPayOut.count;i++) {
                            WorkerRequestVO *originalVO = [[WorkerRequestVO alloc] init];
                            originalVO = [Parser tryParseData:resultForPayOut[i] toObjectOfClass:[WorkerRequestVO class]];
                            [originalMonthsArray addObject:originalVO];
                        }
                                           
                        originalMonths = [NSArray arrayWithArray:originalMonthsArray];
                        monthsItems = resultsPayOutArray;
                                        
                        [_monthsControlsTableView reloadData];
                    //                    [_monthsControlsTableView setHidden:NO];
                    //                    [_monthsImageButton setHidden:NO];
                        [_noMonthsLabel setHidden:YES];
                        [_monthsControlTitleLabel setUserInteractionEnabled:YES];
                        [_monthsControlTitleLabel setHidden:NO];
                        [_monthsImageButton setUserInteractionEnabled:YES];
                    //                    [self hideShowMonthsView:NO];
                        [_monthsControlsTableView setHidden:NO];
                    } else {
                        if (_searchOn == YES) {
                            _searchOn = NO;
                            if (_monthOn == YES) {
                                _noControlOn = YES;
                            }
                        }
                        else {
                            [self hideShowMonthsView:NO];
                            [_monthsImageButton setHidden:YES];
                            [_monthsControlTitleLabel setHidden:YES];
                            [_monthsControlTitleLabel setUserInteractionEnabled:NO];
                            [monthsItems removeAllObjects];
                            [_monthsControlsTableView reloadData];
                            [_monthsImageButton setUserInteractionEnabled:NO];
                            if (_fromManagerAuto == NO && _fromRequestAuthorization == YES) {
                                [_monthsImageButton setHidden:NO];
                                [_monthsControlTitleLabel setHidden:NO];
                                [_monthsControlTitleLabel setUserInteractionEnabled:YES];
                                [_monthsImageButton setUserInteractionEnabled:YES];
                                [_noMonthsLabel setHidden:NO];
                                if (_noPaymentOn == YES) {
                                    _noControlOn = NO;
                                    _noMonthsLabel.text = @"No hay controles disponibles";
                                }
                                             
                                _controlSize = 0;
                            }
                        }
                           
                    }
                }
                
                [self.view setNeedsDisplay];
                
                dispatch_after(dispatch_time(DISPATCH_TIME_NOW, (int64_t)(1.0 * NSEC_PER_SEC)), dispatch_get_main_queue(), ^{
                    [hud dismiss];
                });
            }
            
        }
    } errorBlock:^(id error) {
        [self presentViewController:[Alerts showNewAlertWithTitle:@"Alerta" andMessage:@"Servicio no disponible en este momento, intente más tarde" titleButton:@"Aceptar" setAcceptBlock:^{
            [self backNavigation];
        } btnCancel:NO andSetCancel:nil errorCode:nil whitFontSize:0] animated:YES completion:nil];
    }];
    
}

-(void)setTappers {
    _tapperCenter = [[UITapGestureRecognizer alloc] initWithTarget:self action:@selector(handleSingleTap:)];
    [_tapperCenter setNumberOfTouchesRequired:1];
    _tapperCenter.cancelsTouchesInView = NO;
    [_centerTextField addGestureRecognizer:_tapperCenter];
    
    _tapperStatus = [[UITapGestureRecognizer alloc] initWithTarget:self action:@selector(handleSingleTap:)];
    [_tapperStatus setNumberOfTouchesRequired:1];
    _tapperStatus.cancelsTouchesInView = NO;
    [_statusTextField addGestureRecognizer:_tapperStatus];
    
    //Gesto para desaparecer el teclado al tocar la pantalla
    UIGestureRecognizer *tapper;
    tapper = [[UITapGestureRecognizer alloc]
              initWithTarget:self action:@selector(handleTouchView:)];
    tapper.cancelsTouchesInView = NO;
    [self.view addGestureRecognizer:tapper];
}

- (void)handleSingleTap:(UITapGestureRecognizer *) sender {
    UITextForm *textField = (UITextForm*)sender.view;
    HandleTouchView *handle = [[HandleTouchView alloc]init];
    [handle setKeyboardActionBlock:^{
        [self openOptions:(int)textField.tag andMessage:[self getArray:(int)textField.tag]];
    }];
    [handle handleSingleTap:sender];
}

#pragma mark - WorkTimeOptionsViewControllerDelegate
-(void)getOption:(NSString*)option idState:(int)state idType:(int)idType; {
    dispatch_async(dispatch_get_main_queue(), ^(void) {
        if (idType == 1) {
            _centerTextField.text = option;
        } else if (idType == 2) {
            _statusTextField.text = option;
        }
        hud = [[YBHud alloc] initWithHudType:DGActivityIndicatorAnimationTypeBallBeat andText:@"Cargando"];
        [hud showInView:self.view animated:YES];
        _searchOn = YES;
        NSString *idUser = [NSString stringWithFormat:@"%d", [SimplePersistance GetUserInfo].cliente];
        if (idType == 2) {
            _noPaymentOn = NO;
            _noControlOn = NO;
            [self managerRequest:idUser option:@"10" workersName:@"" centerNumber:[NSString stringWithFormat:@"%d", _centerNumber] statusCode:[NSString stringWithFormat:@"%d", state] requestCode:nil];
            _statusNumber = state;
        } else {
            NSString *option;
            if (_fromManagerAuto == NO && _fromRequestAuthorization == YES) {
                option = @"10";
            } else {
                option = @"7";
            }
            [self managerRequest:idUser option:option workersName:@"" centerNumber:[NSString stringWithFormat:@"%d", state] statusCode:[NSString stringWithFormat:@"%d", _statusNumber] requestCode:nil];
            _centerNumber = state;
        }
        
    });
}

#pragma mark - Show Alert TextField

-(void) openOptions:(int)idType andMessage:(NSMutableArray*)arrayData {
    dispatch_async(dispatch_get_main_queue(), ^(void) {
        WorkTimeOptionsViewController *alert = [[WorkTimeOptionsViewController alloc] initWithNibName:@"WorkTimeOptionsViewController" bundle:[NSBundle mainBundle]];
        alert.options = arrayData;
        alert.idType = idType;
        alert.fromControl = YES;
        alert.delegate = self;
        alert.modalPresentationStyle = UIModalPresentationFullScreen;
        alert.modalPresentationStyle = UIModalPresentationCustom;
        [self presentViewController:alert animated:YES completion:nil];
    });
}

-(NSMutableArray*)getArray:(int)idType {
    NSMutableArray *arrayOptions;
    if (idType == 1) {
        arrayOptions = centerItems;
    } else {
        arrayOptions = statusItems;
    }
    return arrayOptions;
}

-(void)searchService {
    if ([self emptyValidation]) {
        hud = [[YBHud alloc] initWithHudType:DGActivityIndicatorAnimationTypeBallBeat andText:@"Buscando"];
        [hud showInView:self.view animated:YES];
        NSString *idUser = [NSString stringWithFormat:@"%d", [SimplePersistance GetUserInfo].cliente];
        if (_fromManagerAuto == NO && _fromRequestAuthorization == YES) {
            if (_noControlOn == YES) {
                _noControlOn = NO;
            }
            [self managerRequest:idUser option:@"10" workersName:_searchTextField.text centerNumber:@"-1" statusCode:[NSString stringWithFormat:@"%d", _statusNumber] requestCode:nil];
        } else {
            [self managerRequest:idUser option:@"7" workersName:_searchTextField.text centerNumber:@"" statusCode:[NSString stringWithFormat:@"%d", _statusNumber] requestCode:nil];
        }
        
    }
}
#pragma mark - Empty Validation
//DELEGADOS TEXTFIELD

-(BOOL)emptyValidation {
    if ([_searchTextField.text isEqualToString:@""]) {
        hud = [[YBHud alloc] initWithHudType:DGActivityIndicatorAnimationTypeBallBeat andText:@"Cargando"];
        [hud showInView:self.view animated:YES];
        [self startService];
        return NO;
    }
    
    return YES;
}

-(BOOL)textFieldShouldReturn:(UITextField *)textField {
    
    if (textField.returnKeyType != UIReturnKeyNext) {
        [textField resignFirstResponder];
        _searchOn = YES;
        [self searchService];
    }
    
    return NO;
}

- (BOOL)textFieldShouldEndEditing:(UITextField *)textField {
    [_centerTextField setUserInteractionEnabled:YES];
    [_statusTextField setUserInteractionEnabled:YES];
    [textField resignFirstResponder];
    return YES;
}

-(void)textFieldDidBeginEditing:(UITextField *)textField {
    [_centerTextField setUserInteractionEnabled:NO];
    [_statusTextField setUserInteractionEnabled:NO];
    [self clearTextFieldValidation];
}

-(BOOL)textField:(UITextField *)textField shouldChangeCharactersInRange:(NSRange)range replacementString:(NSString *)string {
    if ([textField isFirstResponder]) {
        if ([[[textField textInputMode] primaryLanguage] isEqualToString:@"emoji"] || ![[textField textInputMode] primaryLanguage]) {
            return NO;
        } else {
            if (string.length == 0) {
                if (textField.text.length == 1) {
                    dispatch_after(dispatch_time(DISPATCH_TIME_NOW, (int64_t)(0.3 * NSEC_PER_SEC)), dispatch_get_main_queue(), ^{
                        [textField resignFirstResponder];
                    });
                    hud = [[YBHud alloc] initWithHudType:DGActivityIndicatorAnimationTypeBallBeat andText:@"Cargando"];
                    [hud showInView:self.view animated:YES];
                    [requestItems removeAllObjects];
                    [centerItems removeAllObjects];
                    [statusItems removeAllObjects];
                    [controlsItems removeAllObjects];
                    [monthsItems removeAllObjects];
                    _noPaymentOn = NO;
                    _noControlOn = NO;
                    _monthOn = NO;
                    _controlCheck = NO;
                    [rowSave removeAllObjects];
                    [_requestsTableView reloadData];
                    [_controlTableView reloadData];
                    [_monthsControlsTableView reloadData];
                    [self startService];
                }
                return YES;
            }
        }
    }
    return YES;
}

//Accion para desaparecer el teclado al tocar la pantalla
- (void)handleTouchView:(UITapGestureRecognizer *) sender {
    [self.view endEditing:YES];
}

- (void)changePollUI {
    [_redPointImage setHidden:YES];
}

@end
