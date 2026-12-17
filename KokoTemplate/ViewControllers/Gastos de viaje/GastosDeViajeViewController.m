//
//  GastosDeViajeViewController.m
//  KokoTemplate
//
//  Created by Sergio on 3/29/19.
//  Copyright © 2019 Kokonut. All rights reserved.
//

#import "GastosDeViajeViewController.h"
#import "ManagerOptionsViewController.h"
#import "WorkerRequestVO.h"
#import "ManagerOptionCollectionViewCell.h"

@interface GastosDeViajeViewController () <PushNavigationDelegate> {
    YBHud *hud;
    UILabel *errmelblGB;
    SWRevealViewController *revealController;
    AppDelegate *appDel;
    PollsCheck *pollCheck;
    GetSectionIDandImage *getStuff;
    NSMutableArray *loadSubArrray;
    DeskChatViewController *action;
    NSString *seccion;
    NSString *accessWorker;
}
@property (weak, nonatomic) IBOutlet UIView *headerView;
@property (weak, nonatomic) IBOutlet UIButton *backHomeButton;
@property (weak, nonatomic) IBOutlet NSLayoutConstraint *subtitleConstaint;
@property (weak, nonatomic) IBOutlet UIImageView *redPointImage;
@property (weak, nonatomic) IBOutlet UIButton *chatButton;
@property (weak, nonatomic) IBOutlet UIImageView *notificationBadgeZendesk;

@end

@implementation GastosDeViajeViewController

//OPCIONES PARA ACCEDER COMO GERENTE O COLOBAROADOR

- (void)viewDidLoad {
    [super viewDidLoad];
    appDel = (AppDelegate*) [UIApplication sharedApplication].delegate;
    appDel.delegateForNavigation = self;
    action = [[DeskChatViewController alloc]init];
//    hud = [[YBHud alloc] initWithHudType:DGActivityIndicatorAnimationTypeBallBeat andText:@"Cargando"];
//    [hud showInView:self.view animated:YES];
    appDel = (AppDelegate*) [UIApplication sharedApplication].delegate;
    appDel.travelExpensesOn = NO;
    NSString *zero = @"0";
    [[NSUserDefaults standardUserDefaults] setObject:zero forKey:@"TRAVEL_NUMBER"];
    [[NSUserDefaults standardUserDefaults] synchronize];
    GeneralTimer *timer = [[GeneralTimer alloc] init];
    
    [timer startTimer];
    seccion = @"11";
    accessWorker=@"1";
    [[NSUserDefaults standardUserDefaults] synchronize];
    pollCheck = [[PollsCheck alloc] init];
    getStuff = [[GetSectionIDandImage alloc] init];
    loadSubArrray = [[NSMutableArray alloc] init];
    [self loadSubSections];
    _travelManagerCollection.delegate = self;
    _travelManagerCollection.dataSource = self;
    [_travelManagerCollection registerNib:[UINib nibWithNibName:@"ManagerOptionCollectionViewCell" bundle:nil] forCellWithReuseIdentifier:@"ManagerCell"];
    if ([pollCheck checkPolls]) {
        [_redPointImage setHidden:NO];
    }
    revealController = [self revealViewController];
    if (revealController)
    {
        revealController.delegate = self;
        [revealController panGestureRecognizer];
        [revealController tapGestureRecognizer];
        //Add an image to your project & set that image here.
        
        [revealController.panGestureRecognizer setEnabled:YES];
        [revealController.tapGestureRecognizer setEnabled:YES];
        
        // Origin Validation
        UserVO *user = [SimplePersistance GetUserInfo];
        if(user.beneficiosDesdeMenu){
            [_backHomeButton addTarget:revealController action:@selector(revealToggle:) forControlEvents:UIControlEventTouchUpInside];
        }
    }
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
    [self setStyles];
}

//ACCIONES DE BOTONES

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


- (IBAction)backAction:(id)sender {
    UserVO *user = [SimplePersistance GetUserInfo];
    if([[ReachabilityManager sharedInstance] isReachable] && !user.beneficiosDesdeMenu) {
        NSNumber *timeNumber = [NSNumber numberWithInteger:[[NSUserDefaults standardUserDefaults] integerForKey:@"time"]];
        GeneralTimer *timer = [[GeneralTimer alloc] init];
        [timer sendMetrics:seccion seconds:[NSString stringWithFormat:@"%@", timeNumber] access:accessWorker];
    }
    if (_fromPush != YES) {
        [self.navigationController popViewControllerAnimated:YES];
    }
}

- (IBAction)chatButtonAction:(id)sender {
    action.delegate = self;
    [action startZendeskChat:self department:@"Gastos de viaje gerente"];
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
}

- (void)changePollUI {
    [_redPointImage setHidden:YES];
}

#pragma mark - Load subsections
-(void)loadSubSections {
    RealmFacade *rlm = [RealmFacade sharedInstance];
    NSArray *getSections = [rlm getUserSections];
    if (getSections.count > 0) {
        for(int h = 0; h < getSections.count; h++) {
            SectionsVO *sectionJson = getSections[h];
            WorkerRequestVO *requestSelect = [[WorkerRequestVO alloc] init];
            if (sectionJson.idu_seccion == 12) {
                requestSelect.idu_seccion = sectionJson.idu_seccion;
                requestSelect.subseccion_nombre = sectionJson.seccion_nombre;
                requestSelect.nombreImagen = [self getImageIcon:12];
            } else if (sectionJson.idu_seccion == 13) {
                WorkerRequestVO *requestSelect = [[WorkerRequestVO alloc] init];
                requestSelect.idu_seccion = sectionJson.idu_seccion;
                requestSelect.subseccion_nombre = @"Gerente";
                requestSelect.nombreImagen = [self getImageIcon:13];
            }
            [loadSubArrray addObject:requestSelect];
        }
        loadSubArrray = [[[loadSubArrray reverseObjectEnumerator] allObjects] mutableCopy];
    } else {
        for(int i = 0; i<2; i++) {
            WorkerRequestVO *requestSelect = [[WorkerRequestVO alloc] init];
            if (i == 0) {
                requestSelect.idu_seccion = 13;
                requestSelect.subseccion_nombre = @"Gerente";
                requestSelect.nombreImagen = [self getImageIcon:13];
            } else {
                requestSelect.idu_seccion = 12;
                requestSelect.subseccion_nombre = @"Colaborador";
                requestSelect.nombreImagen = [self getImageIcon:12];
            }
            [loadSubArrray addObject:requestSelect];
        }
    }
    [_travelManagerCollection reloadData];
}

-(NSString*)getImageIcon:(int)IDTravel {
    NSString *imageName = @"";
    switch (IDTravel){
        case 12: imageName = @"icono_colaborador";
        break;
        case 13: imageName = @"icono_gerente";
        break;
        break;
    }
    return imageName;
}


#pragma mark - UICollectionView Delegate

- (NSInteger)collectionView:(UICollectionView *)collectionView numberOfItemsInSection:(NSInteger)section {
    return loadSubArrray.count;
}

- (UICollectionViewCell *)collectionView:(UICollectionView *)collectionView cellForItemAtIndexPath:(NSIndexPath *)indexPath {
    static NSString* cellIdentifier = @"ManagerCell";
    ManagerOptionCollectionViewCell * cell = [_travelManagerCollection dequeueReusableCellWithReuseIdentifier:cellIdentifier forIndexPath:indexPath];
    WorkerRequestVO *managerVO = loadSubArrray[indexPath.row];
    cell.travelOptionImage.image = [UIImage imageNamed:managerVO.nombreImagen];
    cell.travelOptionLabel.text = managerVO.subseccion_nombre;
    cell.tag = managerVO.idu_seccion;
    return cell;
}

//Seleccion de Celda en el collectionView.
-(void)collectionView:(UICollectionView *)collectionView didSelectItemAtIndexPath:(NSIndexPath *)indexPath {
    WorkerRequestVO *managerVO = loadSubArrray[indexPath.row];
    if (managerVO.idu_seccion == 13) {
        ManagerOptionsViewController *solicitud = [[ManagerOptionsViewController alloc]initWithNibName:@"ManagerOptionsViewController" bundle:[NSBundle mainBundle]];
        [self.navigationController pushViewController:solicitud animated:YES];
    } else {
        RequestControlsViewController *solicitud = [[RequestControlsViewController alloc]initWithNibName:@"RequestControlsViewController" bundle:[NSBundle mainBundle]];
        solicitud.fromManagerOptions= true;
        [self.navigationController pushViewController:solicitud animated:YES];
    }
}


@end
