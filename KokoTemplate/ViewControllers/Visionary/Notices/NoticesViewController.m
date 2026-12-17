//
//  NoticesViewController.m
//  KokoTemplate
//
//  Created by Sergio on 3/17/20.
//  Copyright © 2020 Kokonut. All rights reserved.
//

#import "NoticesViewController.h"
#import "NoticesVO.h"
#import "NoticesWSFacade.h"
#import "NoticesTableViewCell.h"
#import "DetailNoticesViewController.h"

@interface NoticesViewController () <PushNavigationDelegate> {
  SWRevealViewController *revealController;
  YBHud *hud;
    PollsCheck *pollCheck;
    GetSectionIDandImage *getStuff;
    DeskChatViewController *action;
    AppDelegate *appDel;
    NSString *seccion;
}
@property (weak, nonatomic) IBOutlet UIView *headerView;
@property (weak, nonatomic) IBOutlet UIButton *backButton;
@property (weak, nonatomic) IBOutlet UIButton *pullButton;
@property (weak, nonatomic) IBOutlet UIImageView *pullNotifyImage;
@property (weak, nonatomic) IBOutlet UITableView *noticesTableView;
@property (weak, nonatomic) IBOutlet UIButton *chatButton;
@property (weak, nonatomic) IBOutlet UIImageView *notificationBadgeZendesk;

@property (strong, nonatomic) NSMutableArray *noticeItems;

@end

@implementation NoticesViewController

- (void)viewDidLoad {
  [super viewDidLoad];
    appDel = (AppDelegate*) [UIApplication sharedApplication].delegate;
    appDel.delegateForNavigation = self;
    action = [[DeskChatViewController alloc]init];
  // Do any additional setup after loading the view.
  [[self navigationController] setNavigationBarHidden:YES animated:YES];
  revealController = [self revealViewController];
  _noticeItems = [[NSMutableArray alloc]init];
  _noticesTableView.delegate = self;
  _noticesTableView.dataSource = self;
  _noticesTableView.tableFooterView = [[UIView alloc] init];
    //VALIDACIÓN PARA EL PUNTO ROJO EN LA ENCUESTA
  pollCheck = [[PollsCheck alloc] init];
  if ([pollCheck checkPolls]) {
      [_pullNotifyImage setHidden:NO];
  }else{
      [_pullNotifyImage setHidden:YES];
  }
  if (revealController) {
    revealController.delegate = self;
    [revealController panGestureRecognizer];
    [revealController tapGestureRecognizer];
  
    [revealController.panGestureRecognizer setEnabled:YES];
    [revealController.tapGestureRecognizer setEnabled:YES];
  
    // Origin Validation
    UserVO *user = [SimplePersistance GetUserInfo];
    if(user.beneficiosDesdeMenu){
      [_backButton addTarget:revealController action:@selector(revealToggle:) forControlEvents:UIControlEventTouchUpInside];
    }
  }
    getStuff = [[GetSectionIDandImage alloc] init];
    GeneralTimer *timer = [[GeneralTimer alloc] init];
    [timer startTimer];
    seccion =@"19";
    [timer sendVisits:seccion access:@"0"];
    [[NSUserDefaults standardUserDefaults] synchronize];
}

-(void)viewDidLayoutSubviews {
    [super viewDidLayoutSubviews];
    _headerView.layer.shadowColor = [UIColor colorWithRed:0.0f / 255.0f green:32.0f / 255.0f blue:56.0f / 255.0f alpha:0.30f].CGColor;
    _headerView.layer.shadowOffset = CGSizeMake(1, 2);
    _headerView.layer.shadowOpacity = 0.5;
    _headerView.layer.shadowRadius = 5;
}

- (void)viewWillAppear:(BOOL)animated {
    //SE HACE EL LLAMADO AL SERVICIO DE COMUNICADOS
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
    [_noticeItems removeAllObjects];
    [_noticesTableView reloadData]; 
    hud = [[YBHud alloc] initWithHudType:DGActivityIndicatorAnimationTypeBallBeat andText:@"Cargando"];
    [hud showInView:self.view animated:YES];
    [self connected];
}

- (void)viewWillDisappear:(BOOL)animated {
    _accessOption = @"0";
}

#pragma mark - IBActions
//ACCIONES DE BOTONES

- (IBAction)backAction:(id)sender {
    UserVO *user = [SimplePersistance GetUserInfo];
    if([[ReachabilityManager sharedInstance] isReachable] && !user.beneficiosDesdeMenu) {
        NSNumber *timeNumber = [NSNumber numberWithInteger:[[NSUserDefaults standardUserDefaults] integerForKey:@"time"]];
        GeneralTimer *timer = [[GeneralTimer alloc] init];
        [timer sendMetrics:seccion seconds:[NSString stringWithFormat:@"%@", timeNumber] access:nil];
    }
  [self.navigationController popViewControllerAnimated:YES];
}

- (IBAction)pullAction:(id)sender {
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

- (IBAction)chatButtonAction:(id)sender {
    action.delegate = self;
    [action startZendeskChat:self department:@"Comunicados lista"];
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

#pragma mark - Reachability

- (void)connected {
    //SE REVISA CONEXIÓN A INTERNET
    Reachability *reach = [Reachability reachabilityForInternetConnection];
    if ([reach currentReachabilityStatus]) {
      int number = [SimplePersistance GetUserInfo].cliente;
      [self requestsNoticesService:number option:1 access:_accessOption];
    }else{
      [hud dismiss];
      [self presentViewController:[Alerts showNewAlertWithTitle:@"Alerta" andMessage:@"Error, por favor verifica tu conexión a internet" titleButton:@"Aceptar" setAcceptBlock:^{
         [self.navigationController popViewControllerAnimated:YES];
      } btnCancel:NO andSetCancel:nil errorCode:nil whitFontSize:0] animated:YES completion:nil];
    }
}

#pragma mark - BackNavigation Helper.

-(void)backNavigation {
    UserVO *user = [SimplePersistance GetUserInfo];
    if(user.beneficiosDesdeMenu) {
        LogOutHelper *navigation = [[LogOutHelper alloc] init];
        [navigation backNavigationForMenu:self.navigationController];
    } else {
        if([[ReachabilityManager sharedInstance] isReachable] && !user.beneficiosDesdeMenu) {
            NSNumber *timeNumber = [NSNumber numberWithInteger:[[NSUserDefaults standardUserDefaults] integerForKey:@"time"]];

            GeneralTimer *timer = [[GeneralTimer alloc] init];
            [timer sendMetrics:seccion seconds:[NSString stringWithFormat:@"%@", timeNumber] access:nil];
        }
        [self.navigationController popViewControllerAnimated:YES];
    }
}

#pragma mark - TableView Delegate & DataSource
//DELEGADOS DE TABLEVIEW

- (NSInteger)tableView:(nonnull UITableView *)tableView numberOfRowsInSection:(NSInteger)section {
    return 1;
}

-(NSInteger)numberOfSectionsInTableView:(UITableView *)tableView {
    return _noticeItems.count;
}

-(UITableViewCell *)tableView:(UITableView *)tableView cellForRowAtIndexPath:(NSIndexPath *)indexPath {
  NoticesTableViewCell *listCell = [_noticesTableView dequeueReusableCellWithIdentifier:@"cellComunicado"];
    
  listCell.selectionStyle = UITableViewCellSelectionStyleNone; 
  NoticesVO *noticesVO = _noticeItems[indexPath.section];
  
  listCell.titleLabel.text = noticesVO.des_titulo;
  listCell.dateLabel.text = noticesVO.fec_comunicado;
  
  if (noticesVO.opc_visto == 0) {
      [listCell.wasViewedView setBackgroundColor:UIColor.redColor];
      [Styles setLabelComunicadosListUnread:listCell.titleLabel];
  }else{
      [listCell.wasViewedView setBackgroundColor:UIColor.lightGrayColor];
      [Styles setLabelComunicadosListRead:listCell.titleLabel];
  }
    
    if (noticesVO.clv_edito == 1 && noticesVO.opc_visto == 1) {
        [listCell.noticeForNewLabel setHidden:NO];
        listCell.noticeForNewLabel.text = @"Actualizado";
    } else {
        [listCell.noticeForNewLabel setHidden:YES];
    }
  
  listCell.wasViewedView.clipsToBounds = YES;
  listCell.wasViewedView.layer.cornerRadius = listCell.wasViewedView.frame.size.width/2;
  listCell.bodyCellView.layer.shadowColor = (__bridge CGColorRef _Nullable)([Colors shadowColors]);
  //listCell.bodyCellView.layer.shadowColor = [UIColor colorWithRed:0.0f / 255.0f green:70.0f / 255.0f blue:149.0f / 255.0f alpha:0.50f].CGColor;
  listCell.bodyCellView.layer.shadowOffset = CGSizeMake(0,2);
  listCell.bodyCellView.layer.masksToBounds = false;
  listCell.bodyCellView.layer.shadowRadius = 2.0;
  listCell.bodyCellView.layer.shadowOpacity = 0.3;
  listCell.bodyCellView.layer.cornerRadius = 5;
       
  return listCell;
}

-(void)tableView:(UITableView *)tableView didSelectRowAtIndexPath:(NSIndexPath *)indexPath {
  NoticesVO *noticesVO = _noticeItems[indexPath.section];
  UIStoryboard *main = [UIStoryboard storyboardWithName:@"Main" bundle:nil];
  DetailNoticesViewController *detailNotices = [main instantiateViewControllerWithIdentifier:@"descriptionComunicateController"];
  detailNotices.noticeVO = noticesVO;
  detailNotices.accessOption = @"0";
  [self.navigationController pushViewController:detailNotices animated:YES];
}

#pragma mark - Service
//LLAMADO A SERVICIO
-(void)requestsNoticesService:(int)number option:(int)clv_option access:(NSString *)access {
    [NoticesWSFacade noticesRequestsByEmployee:number option:clv_option detail_id:nil access:access successBlock:^(id data) {
    BaseWSResponseVO *responseData = [Parser tryParseData:[data objectForKey:@"meta"] toObjectOfClass:[BaseWSResponseVO class]];
    if ([responseData.status isEqualToString:@"ERROR"]) {
      // ERROR
      NSMutableArray *result = [[data objectForKey:@"data"] objectForKey:@"response"];
      NSString *errorCode = [NSString stringWithFormat:@"%@", [result valueForKey:@"errorCode"]];
      [hud dismiss];
        GeneralTimer *timer = [[GeneralTimer alloc] init];
        [timer stopTimer];
      [self presentViewController:[Alerts showNewAlertWithTitle:@"Alerta" andMessage:@"Servicio no disponible en este momento, intente más tarde" titleButton:@"Aceptar" setAcceptBlock:^{
        if ([errorCode isEqualToString:@"-6"]) {
          LogOutHelper *navigation = [[LogOutHelper alloc] init];
          [navigation logOutNavigation:self.navigationController];
        }else{
          [self.navigationController popViewControllerAnimated:YES];
        }
      } btnCancel:NO andSetCancel:nil errorCode:errorCode whitFontSize:0] animated:YES completion:nil];
    }else{
      NSMutableArray *result = [[data objectForKey:@"data"] objectForKey:@"response"];
      for(int i = 0;i < result.count; i++) {
        NoticesVO *noticesVO = [[NoticesVO alloc] init];
        noticesVO  = [Parser tryParseData:result[i] toObjectOfClass:[NoticesVO class]];
        [_noticeItems addObject:noticesVO];
      }
        
      dispatch_after(dispatch_time(DISPATCH_TIME_NOW, (int64_t)(1.0 * NSEC_PER_SEC)), dispatch_get_main_queue(), ^{
        [_noticesTableView reloadData];
        [hud dismiss];
      });
    }
  } errorBlock:^(id error) {
    [hud dismiss];
      GeneralTimer *timer = [[GeneralTimer alloc] init];
      [timer stopTimer];
    [self presentViewController:[Alerts showNewAlertWithTitle:@"Alerta" andMessage:@"Servicio no disponible en este momento, intente más tarde" titleButton:@"Aceptar" setAcceptBlock:^ {
      [self backNavigation];
    } btnCancel:NO andSetCancel:nil errorCode:nil whitFontSize:0] animated:YES completion:nil];
  }];
}

#pragma mark - Poll Delegate
//DELEGADO DE ENCUESTAS PARA QUITAR EL ICONO ROJO DE LA ENCUESTA

- (void)changePollUI {
    [_pullNotifyImage setHidden:YES];
}

@end
