//
//  VisionaryViewController.m
//  KokoTemplate
//
//  Created by Sergio on 3/17/20.
//  Copyright © 2020 Kokonut. All rights reserved.
//

#import "VisionaryViewController.h"
#import "VisionaryTableViewCell.h"
#import "VisionaryVO.h"
#import "VisionaryWSFacade.h"
#import "DetailVisionaryViewController.h"
#define CELL_LIST_ID @"cellVisionary"

@interface VisionaryViewController () <PushNavigationDelegate> {
    SWRevealViewController *revealController;
    YBHud *hud;
    NSMutableArray*visionaryItems;
    PollsCheck *pollCheck;
    GetSectionIDandImage *getStuff;
    DeskChatViewController *action;
    AppDelegate *appDel;
    NSString *seccion ;
}

@property (weak, nonatomic) IBOutlet UITableView *visionaryTableView;
@property (weak, nonatomic) IBOutlet UIView *headerView;
@property (weak, nonatomic) IBOutlet UIButton *backButton;
@property (weak, nonatomic) IBOutlet UIButton *pullActionButton;
@property (weak, nonatomic) IBOutlet UIImageView *pullNotifyImage;
@property (weak, nonatomic) IBOutlet UIButton *chatButton;
@property (weak, nonatomic) IBOutlet UIImageView *notificationBadgeZendesk;

@end

@implementation VisionaryViewController

- (void)viewDidLoad {
    [super viewDidLoad];
    appDel = (AppDelegate*) [UIApplication sharedApplication].delegate;
    appDel.delegateForNavigation = self;
    action = [[DeskChatViewController alloc]init];
    [[self navigationController] setNavigationBarHidden:YES animated:YES];
    revealController = [self revealViewController];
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
    
    //VALIDACIÓN PARA EL PUNTO ROJO EN LA ENCUESTA
    pollCheck = [[PollsCheck alloc] init];
    if ([pollCheck checkPolls]) {
        [_pullNotifyImage setHidden:NO];
    }
    
    visionaryItems = [[NSMutableArray alloc] init];
    _visionaryTableView.dataSource = self;
    _visionaryTableView.delegate = self;
    _visionaryTableView.tableFooterView = [[UIView alloc] init];
    getStuff = [[GetSectionIDandImage alloc] init];
    GeneralTimer *timer = [[GeneralTimer alloc] init];
    [timer startTimer];
    seccion = @"18";
    [timer sendVisits:seccion access:@"0"];
    [[NSUserDefaults standardUserDefaults] synchronize];
}

- (void)viewWillAppear:(BOOL)animated {
    //SE HACE EL LLAMADO AL SERVICIO DE VISIONARIOS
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
    [visionaryItems removeAllObjects];
    [_visionaryTableView reloadData];
    hud = [[YBHud alloc] initWithHudType:DGActivityIndicatorAnimationTypeBallBeat andText:@"Cargando"];
    [hud showInView:self.view animated:YES];
    [self connected];
}

- (void)viewWillDisappear:(BOOL)animated {
    _accessOption = @"0";
}

-(void)viewDidLayoutSubviews {
    [super viewDidLayoutSubviews];
    _headerView.layer.shadowColor = [UIColor colorWithRed:0.0f / 255.0f green:32.0f / 255.0f blue:56.0f / 255.0f alpha:0.30f].CGColor;
    _headerView.layer.shadowOffset = CGSizeMake(1, 2);
    _headerView.layer.shadowOpacity = 0.5;
    _headerView.layer.shadowRadius = 5;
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
    [action startZendeskChat:self department:@"Visionarios lista"];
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

#pragma mark - UItableview delegates
//DELEGADOS DE TABLEVIEW

- (NSInteger)tableView:(nonnull UITableView *)tableView numberOfRowsInSection:(NSInteger)section {
    return 1;
}

-(NSInteger)numberOfSectionsInTableView:(UITableView *)tableView {
    return visionaryItems.count;
}

-(CGFloat)tableView:(UITableView *)tableView heightForRowAtIndexPath:(NSIndexPath *)indexPath {
    return 310;
}

-(UIView*)tableView:(UITableView *)tableView viewForHeaderInSection:(NSInteger)section {
    UIView *viewHeader = [[UIView alloc]initWithFrame:CGRectMake(0, 0, _visionaryTableView.frame.size.width, 1.0)];
    
    viewHeader.backgroundColor = [UIColor clearColor];
    
    return viewHeader;
}

-(CGFloat)tableView:(UITableView *)tableView heightForHeaderInSection:(NSInteger)section {
    return 30.0;
}

-(UITableViewCell *)tableView:(UITableView *)tableView cellForRowAtIndexPath:(NSIndexPath *)indexPath {
    return [self getCellForTableView:indexPath.section withTableView:tableView];
}

-(void)tableView:(UITableView *)tableView didSelectRowAtIndexPath:(NSIndexPath *)indexPath {
    VisionaryVO *visionaryVO = visionaryItems[indexPath.section];
    UIStoryboard *main = [UIStoryboard storyboardWithName:@"Main" bundle:nil];
    DetailVisionaryViewController *navigation = [main instantiateViewControllerWithIdentifier:@"detailsVisionaryController"];
    navigation.visionaryVO = visionaryVO;
    navigation.accessOption = @"0";
    navigation.replayOption = [NSString stringWithFormat:@"%d", visionaryVO.opc_visto];
    [self.navigationController pushViewController:navigation animated:YES];
}

//Configuracion de la celda
-(UITableViewCell *)getCellForTableView:(NSInteger)position withTableView:(UITableView *)tableView {
    VisionaryTableViewCell *listCell = [tableView dequeueReusableCellWithIdentifier:CELL_LIST_ID];
    if(!listCell) {
        listCell = [[VisionaryTableViewCell alloc]initWithStyle:UITableViewCellStyleDefault reuseIdentifier:CELL_LIST_ID];
    }
    listCell.selectionStyle = UITableViewCellSelectionStyleNone;
    listCell.viewContainerView.layer.cornerRadius = 10;
    VisionaryVO *visionary = visionaryItems[position];
    listCell.titleImageLabel.text = visionary.des_titulo;
    listCell.dateLabel.text = visionary.fec_video;
    listCell.viewsLabel.text = [NSString stringWithFormat:@"%d vistas", visionary.num_vistas];
    NSString *urlString = [NSString stringWithFormat:@"%@", visionary.img_videoPreview];
    NSString* webStringURL = [urlString stringByAddingPercentEncodingWithAllowedCharacters:[NSCharacterSet URLFragmentAllowedCharacterSet]];
    NSURL *url = [NSURL URLWithString:webStringURL];
    [listCell.previewImage sd_setImageWithURL:url placeholderImage:nil options:SDWebImageRetryFailed completed:^(UIImage *image, NSError *error, SDImageCacheType cacheType, NSURL *imageURL) {
        if (error) {
            ////NSLog(@"%@", error.localizedDescription);
        } else {
            
        }
    }];
    if (visionary.opc_visto == 0) {
        [listCell.notifyNewRed setHidden:NO];
        listCell.notifyNewWidthtConstraint.constant = 7;
        listCell.notifyNewRed.image = [UIImage imageNamed:@"globitoNotificaciones"];
       // [listCell.titleImageLabel setTextColor:[UIColor colorWithRed:(0/255.f) green:(101/255.f) blue:(178/255.f) alpha:1]];
    } else {
        [listCell.notifyNewRed setHidden:NO];
        listCell.notifyNewWidthtConstraint.constant = 7;
        listCell.notifyNewRed.image = [UIImage imageNamed:@"globitoNotificacionesGris"];
       // [listCell.titleImageLabel setTextColor:[UIColor colorWithRed:(33/255.f) green:(33/255.f) blue:(33/255.f) alpha:1]];
    }
    
    if (visionary.clv_edito == 1 && visionary.opc_visto == 1) {
        [listCell.updateLabel setHidden:NO];
    } else {
        [listCell.updateLabel setHidden:YES];
    }
    
    return listCell;
}

#pragma mark - Services

- (void)connected {
    //SE REVISA CONEXIÓN A INTERNET
    Reachability *reach = [Reachability reachabilityForInternetConnection];
    
    if ([reach currentReachabilityStatus]) {
        NSString *idUser = [NSString stringWithFormat:@"%d", [SimplePersistance GetUserInfo].cliente];
        [self serviceParams:idUser option:@"1" iduVideo:nil type:nil access:_accessOption value:nil];
    } else {
        [hud dismiss];
        [self presentViewController:[Alerts showNewAlertWithTitle:@"Alerta" andMessage:@"Error, por favor verifica tu conexión a internet" titleButton:@"Aceptar" setAcceptBlock:^{
             [self.navigationController popViewControllerAnimated:YES];
        } btnCancel:NO andSetCancel:nil errorCode:0 whitFontSize:0] animated:YES completion:nil];
    }
}

//LLAMADO A SERVICIO
-(void)serviceParams:(NSString*)employeNumber option:(NSString *)optionNumber iduVideo:(NSString *)iduVideo type:(NSString *)type access:(NSString *)access value:(NSString *)value {
    [VisionaryWSFacade visionaryServices:(NSString *)employeNumber option:(NSString *)optionNumber iduVideo:(NSString *)iduVideo type:(NSString *)type access:(NSString *)access value:(NSString *)value successBlock:^(id data) {
        BaseWSResponseVO *responseData = [Parser tryParseData:[data objectForKey:@"meta"] toObjectOfClass:[BaseWSResponseVO class]];
        if([responseData.status isEqualToString:@"ERROR"]){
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
        } else {
            NSMutableArray *results = [[NSMutableArray alloc] init];
            NSMutableArray *result = [[data objectForKey:@"data"] objectForKey:@"response"];
            
            for(int i=0;i<result.count;i++) {
                VisionaryVO *visionaryVO = [[VisionaryVO alloc] init];
                visionaryVO = [Parser tryParseData:result[i] toObjectOfClass:[VisionaryVO class]];
                [results addObject:visionaryVO];
            }
            visionaryItems = results;
            
            [_visionaryTableView reloadData];
            
            dispatch_after(dispatch_time(DISPATCH_TIME_NOW, (int64_t)(1.0 * NSEC_PER_SEC)), dispatch_get_main_queue(), ^{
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

//DELEGADO DE ENCUESTAS PARA QUITAR EL ICONO ROJO DE LA ENCUESTA
- (void)changePollUI {
    [_pullNotifyImage setHidden:YES];
}

@end
