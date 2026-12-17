//
//  ProfileOptionsViewController.m
//  KokoTemplate
//
//  Created by Sergio on 25/02/21.
//  Copyright © 2021 Kokonut. All rights reserved.
//

#import "ProfileOptionsViewController.h"
#import "OptionProfileTableViewCell.h"
#import "AdditionalsFacade.h"
#import "ProfileCoppelViewController.h"
#import "AdditionalFootprintsViewController.h"
#import <SDWebImage/SDWebImageDownloader.h>
#import <SDWebImage/SDImageCache.h>
#import "Colaborador.h"
#define CELL_LIST_ID @"OptionProfileCell"

@interface ProfileOptionsViewController () <PushNavigationDelegate> {
    YBHud *hud;
    PollsCheck *pollCheck;
    GetSectionIDandImage *getStuff;
    DeskChatViewController *action;
    AppDelegate *appDel;
    SDWebImageDownloader *manager;
}
@property (weak, nonatomic) IBOutlet UIImageView *userImage;
@property (weak, nonatomic) IBOutlet UILabel *nameLabel;
@property (weak, nonatomic) IBOutlet UILabel *userNumberLabel;
@property (weak, nonatomic) IBOutlet UITableView *profileOptionsTableView;
@property (weak, nonatomic) IBOutlet UIView *headerView;
@property (nonatomic) BOOL additionalsOn;
@property (weak, nonatomic) IBOutlet UIImageView *redDotImage;
@property (weak, nonatomic) IBOutlet UIButton *pollButton;
@property (weak, nonatomic) IBOutlet UIButton *chatButton;
@property (weak, nonatomic) IBOutlet UIImageView *notificationBadgeZendesk;

@end

@implementation ProfileOptionsViewController

- (void)viewDidLoad {
    [super viewDidLoad];
    manager = [SDWebImageDownloader sharedDownloader];
    action = [[DeskChatViewController alloc]init];
    appDel = (AppDelegate*) [UIApplication sharedApplication].delegate;
    appDel.delegateForNavigation = self;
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
    _additionalsOn = NO;
    pollCheck = [[PollsCheck alloc] init];
    if ([pollCheck checkPolls]) {
        [_redDotImage setHidden:NO];
    }
    _profileOptionsTableView.delegate = self;
    _profileOptionsTableView.dataSource = self;
    _profileOptionsTableView.tableFooterView = [[UIView alloc] init];
    // Do any additional setup after loading the view from its nib.
    [self setStyles];
    hud = [[YBHud alloc] initWithHudType:DGActivityIndicatorAnimationTypeBallBeat andText:@"Cargando"];
    [hud showInView:self.view animated:YES];
    getStuff = [[GetSectionIDandImage alloc] init];
    [self connected];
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

#pragma mark - Styles

-(void)setStyles {
    Colaborador *colaborador = [Colaborador sharedInstance];
    _userImage.clipsToBounds = YES;
    _userImage.layer.cornerRadius = _userImage.frame.size.width/2;
    [self loadImage];
    _nameLabel.text = [NSString stringWithFormat:@"%@", colaborador.name];
    UIFont *font = _nameLabel.font;
    if (_nameLabel.text.length > 30) {
        _nameLabel.font = [font fontWithSize:22];
    }
    _userNumberLabel.text =  [NSString stringWithFormat:@"%d", [SimplePersistance GetUserInfo].cliente];
    //_headerView.layer.shadowColor = [UIColor colorWithRed:0.0f / 255.0f green:32.0f / 255.0f blue:56.0f / 255.0f alpha:0.60f].CGColor;
    _headerView.layer.shadowOffset = CGSizeMake(1, 2);
    _headerView.layer.shadowOpacity = 0.5;
    _headerView.layer.shadowRadius = 5;
}

#pragma mark - IBAction

- (IBAction)backAction:(id)sender {
    //Regresa al dashboard
    SWRevealViewController *revealController = [self revealViewController];
    UINavigationController *navigationViewController = nil;
    
    DashboardViewController *dashBoard = [[DashboardViewController alloc]initWithNibName:@"DashboardViewController" bundle:[NSBundle mainBundle]];
    navigationViewController = [[UINavigationController alloc]initWithRootViewController:dashBoard];
    [navigationViewController setNavigationBarHidden:YES];
    dashBoard.checkFromMenu = YES;
    ////NSLog(@"VIEWC %@", revealController.navigationController.viewControllers);
    [revealController pushFrontViewController:navigationViewController animated:YES];
}

- (IBAction)pollButtonACTION:(id)sender {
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
    [action startZendeskChat:self department:@"Perfil huellas adicionales"];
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
//DELEGADOS DE TABLEVIEW

- (NSInteger)tableView:(nonnull UITableView *)tableView numberOfRowsInSection:(NSInteger)section {
    return 1;
}

-(NSInteger)numberOfSectionsInTableView:(UITableView *)tableView {
    if (_additionalsOn != YES) {
        return  1;;
    } else {
        return 2;
    }
}

-(CGFloat)tableView:(UITableView *)tableView heightForRowAtIndexPath:(NSIndexPath *)indexPath {
    return 56;
}

-(UIView*)tableView:(UITableView *)tableView viewForHeaderInSection:(NSInteger)section {
    UIView *viewHeader = [[UIView alloc]initWithFrame:CGRectMake(0, 0, _profileOptionsTableView.frame.size.width, 1.0)];
    viewHeader.backgroundColor = [UIColor clearColor];
    return viewHeader;
}

-(CGFloat)tableView:(UITableView *)tableView heightForHeaderInSection:(NSInteger)section {
    return 0;
}

-(UITableViewCell *)tableView:(UITableView *)tableView cellForRowAtIndexPath:(NSIndexPath *)indexPath {
    return [self getCellForTableView:indexPath.section withTableView:tableView];
}

-(void)tableView:(UITableView *)tableView didSelectRowAtIndexPath:(NSIndexPath *)indexPath {
    if (indexPath.section == 0) {
        ProfileCoppelViewController *navigation = [[ProfileCoppelViewController alloc]initWithNibName:@"ProfileCoppelViewController" bundle:[NSBundle mainBundle]];
        [self.navigationController pushViewController:navigation animated:YES];
    } else {
        AdditionalFootprintsViewController *navigation = [[AdditionalFootprintsViewController alloc]initWithNibName:@"AdditionalFootprintsViewController" bundle:[NSBundle mainBundle]];
        [self.navigationController pushViewController:navigation animated:YES];
    }
}

//Configuracion de la celda
-(UITableViewCell *)getCellForTableView:(NSInteger)position withTableView:(UITableView *)tableView {
    [tableView registerNib:[UINib nibWithNibName:@"OptionProfileTableViewCell" bundle:[NSBundle mainBundle]] forCellReuseIdentifier:CELL_LIST_ID];
    OptionProfileTableViewCell *listCell = [tableView dequeueReusableCellWithIdentifier:CELL_LIST_ID];
    if(!listCell) {
        listCell = [[OptionProfileTableViewCell alloc]initWithStyle:UITableViewCellStyleDefault reuseIdentifier:CELL_LIST_ID];
    }
    listCell.selectionStyle = UITableViewCellSelectionStyleNone;
    
    if (position == 0) {
        listCell.optionNameLabel.text = @"Mis datos";
    } else {
        listCell.optionNameLabel.text = @"Huellas adicionales";
    }
    
    return listCell;
}

//Carga la imagen de perfil
-(void)loadImage {
    NSString* urlString = [SimplePersistance GetUserInfo].photoUrl;
    NSURL *url = [NSURL URLWithString:urlString];
    BOOL imageInCache = [[SDImageCache sharedImageCache] diskImageDataExistsWithKey:urlString];

    if (imageInCache) {
        // La imagen está en la caché, cargarla desde allí
        [_userImage sd_setImageWithURL:url
                       placeholderImage:[UIImage imageNamed:@"imgBeneficiosPlaceholder"]];
    } else {
        [manager downloadImageWithURL:url  completed:^(UIImage *image, NSData *data, NSError *error, BOOL finished) {
             if (image) {
                 NSLog(@"finish... loading image %@",urlString);
                 [[SDImageCache sharedImageCache] storeImage:image forKey:url.absoluteString completion:nil];
                 [self->_userImage setImage:image];
               
             } else {
                 NSLog(@"%@ : flowing-Url:- %@", error, urlString);
             }
        }];
    }
    
    return ;
}


#pragma mark - Recheability
//Validacion conexion a internet
- (void)connected {
    //SE REVISA CONEXIÓN A INTERNET
    Reachability *reach = [Reachability reachabilityForInternetConnection];
    if ([reach currentReachabilityStatus]) {
        [self startService];
    } else {
        [hud dismiss];
        [self presentViewController:[Alerts showNewAlertWithTitle:@"Alerta" andMessage:@"Error, por favor verifica tu conexión a internet" titleButton:@"Aceptar" setAcceptBlock:^{
            [self dismissViewControllerAnimated:YES completion:nil];
        } btnCancel:NO andSetCancel:nil errorCode:nil whitFontSize:0] animated:YES completion:nil];
    }
}

-(void)startService {

    bool usuarioAdmin = [Utils validarUsuario];
    NSString *checkModule = [NSString stringWithFormat:@"%@", [[NSUserDefaults standardUserDefaults] stringForKey:@"BLOCK_HUELLASAD"]];
    if ([checkModule containsString:@"NO"] || usuarioAdmin) {
        NSString *idUser = [NSString stringWithFormat:@"%d", [SimplePersistance GetUserInfo].cliente];
        [AdditionalsFacade additionalsService:idUser option:1 successBlock:^(id data) {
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
                NSNumber *clv = [[[data objectForKey:@"data"] objectForKey:@"response"] objectForKey:@"clv_estatus"];
                if ([clv intValue] == 0) {
                    RealmFacade *rlm = [RealmFacade sharedInstance];
                    NSArray *getSections = [rlm getUserSections];
                    if (getSections.count > 0) {
                        NSMutableArray *subSectionsArray = [[NSMutableArray alloc] init];
                        for(int h = 0; h < getSections.count; h++) {
                            SectionsVO *sectionJson = getSections[h];
                            if (sectionJson.idu_seccion == 8) {
                                if (sectionJson.subseccion != nil) {
                                    [subSectionsArray addObject:sectionJson.subseccion];
                                }
                            }
                        }
                        for(int i = 0; i <subSectionsArray.count; i++) {
                            SubSectionVO *subItem = subSectionsArray[i][i];
                            NSString *nameOri = subItem.subseccion_nombre;
                            if ([nameOri isEqualToString:@"Huellas Adicionales"]) {
                                _additionalsOn = YES;
                            }
                        }
                    } else {
                        _additionalsOn = YES;
                    }
                } else {
                    _additionalsOn = NO;
                }
                [_profileOptionsTableView reloadData];
                dispatch_after(dispatch_time(DISPATCH_TIME_NOW, (int64_t)(1.0 * NSEC_PER_SEC)), dispatch_get_main_queue(), ^{
                    [hud dismiss];
                });
            }
        } errorBlock:^(id error) {
            [hud dismiss];
            [self presentViewController:[Alerts showNewAlertWithTitle:@"Alerta" andMessage:@"Servicio no disponible en este momento, intente más tarde" titleButton:@"Aceptar" setAcceptBlock:^{
                [self dismissViewControllerAnimated:YES completion:nil];
            } btnCancel:NO andSetCancel:nil errorCode:nil whitFontSize:0] animated:YES completion:nil];
        }];
    }else{
        [hud dismiss];
    }
}

//Encuesta se oculta icono rojo
- (void)changePollUI {
    [_redDotImage setHidden:YES];
}


@end
