//
//  BenefitsMainViewController.m
//  KokoTemplate
//
//  Created by Sergio on 10/23/18.
//  Copyright © 2018 Kokonut. All rights reserved.
//

#import "BenefitsMainViewController.h"
#import "Reachability.h"
#import "BenefitsCategoryTableViewCell.h"
#import "BeneficioListViewController.h"
#import "BenefitsCategoryListVO.h"
#import "BenefitsCupponListVO.h"
#import "BeneficiosCuponModalViewController.h"
#import "BenefitsListCollectionViewCell.h"
#import <SDWebImage/SDWebImageDownloader.h>
#import <SDWebImage/SDImageCache.h>
#import <objc/runtime.h>

#define CELL_LIST_ID @"benefitCategoryCell"
#define CELL_COLLECTION_ID @"BenefitsListCollectionCell"

@interface BenefitsMainViewController () <PushNavigationDelegate> {
    NSMutableArray*menuItems;
    NSMutableArray*cupponSearchItems;
    YBHud *hud;
    UILabel *elbl;
    SWRevealViewController *revealController;
    PollsCheck *pollCheck;
    GetSectionIDandImage *getStuff;
    DeskChatViewController *action;
    AppDelegate *appDel;
    SDWebImageDownloader *manager;
    NSString *seccion;
}
@property (weak, nonatomic) IBOutlet UIButton *reloadButton;
@property (weak, nonatomic) IBOutlet UILabel *errorTitleLabel;
@property (weak, nonatomic) IBOutlet UILabel *errorMessageLabel;
@property (weak, nonatomic) IBOutlet UILabel *headerTitleLabel;
@property (weak, nonatomic) IBOutlet UITableView *benefitsTableView;
@property (weak, nonatomic) IBOutlet UIView *headerView;
@property (weak, nonatomic) IBOutlet UIView *searchView;
@property (weak, nonatomic) IBOutlet UITextField *searchTextField;
@property (strong, nonatomic) NSString *stateString;
@property (strong, nonatomic) NSString *cityString;
@property (weak, nonatomic) IBOutlet UILabel *cityText;
@property (weak, nonatomic) IBOutlet UIButton *backHomeButton;
@property (weak, nonatomic) IBOutlet UIButton *changeCityButton;
@property (weak, nonatomic) IBOutlet UIImageView *redIcon;
@property (weak, nonatomic) IBOutlet UIButton *chatButton;
@property (weak, nonatomic) IBOutlet UIImageView *notificationBadgeZendesk;
@property (weak, nonatomic) IBOutlet UICollectionView *searchResultsCollectionView;

@property (nonatomic) BOOL checkSearch;

@end

@implementation BenefitsMainViewController

- (void)viewDidLoad {
    [super viewDidLoad];
    appDel = (AppDelegate*) [UIApplication sharedApplication].delegate;
    appDel.delegateForNavigation = self;
    action = [[DeskChatViewController alloc]init];
    hud = [[YBHud alloc] initWithHudType:DGActivityIndicatorAnimationTypeBallBeat andText:@"Cargando"];
    [hud showInView:self.view animated:YES];
    menuItems = [[NSMutableArray alloc] init];
    cupponSearchItems = [[NSMutableArray alloc] init];
    _stateString = [[NSString alloc] init];
    _cityString = [[NSString alloc] init];
    _benefitsTableView.delegate = self;
    _benefitsTableView.dataSource = self;   
    _benefitsTableView.tableFooterView = [[UIView alloc] init];
    
    // Configuración del collection view para mostrar los cupones como resultado de búsqueda
    _searchResultsCollectionView.dataSource = self;
    _searchResultsCollectionView.delegate = self;
    [_searchResultsCollectionView registerNib:[UINib nibWithNibName:@"BenefitsListCollectionViewCell" bundle:nil] forCellWithReuseIdentifier:CELL_COLLECTION_ID];
    [_searchResultsCollectionView setHidden:YES];
    
    _searchTextField.delegate = self;
    _searchTextField.returnKeyType = UIReturnKeyDone;
    //VALIDACIÓN PARA EL PUNTO ROJO EN LA ENCUESTA
    pollCheck = [[PollsCheck alloc] init];
    if ([pollCheck checkPolls]) {
        [_redIcon setHidden:NO];
    }
    
    [self connected];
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
            [_backHomeButton addTarget:revealController action:@selector(revealToggle:) forControlEvents:UIControlEventTouchUpInside];
        }
    }
    getStuff = [[GetSectionIDandImage alloc] init];
    GeneralTimer *timer = [[GeneralTimer alloc] init];
    [timer startTimer];     
    [timer sendVisits:@"23" access:@"0"];
    seccion = @"23";
    [[NSUserDefaults standardUserDefaults] synchronize];
    
    manager = [SDWebImageDownloader sharedDownloader];
    NSString *token = [NSString stringWithFormat:@"%@", [SimplePersistance getTokenUser]];
    [manager setValue:[NSString stringWithFormat:@"Bearer %@", token ]  forHTTPHeaderField:@"Authorization"];
}

-(void)viewDidLayoutSubviews {
    [super viewDidLayoutSubviews];
    [self setStyles];
}

-(void)viewWillAppear:(BOOL)animated {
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
    [_searchTextField setText:@""];
    [self clearTextFieldValidation];
}

//ACCIONES PARA BOTONES

- (IBAction)backAction:(id)sender {
    UserVO *user = [SimplePersistance GetUserInfo];
    if([[ReachabilityManager sharedInstance] isReachable] && !user.beneficiosDesdeMenu) {
        NSNumber *timeNumber = [NSNumber numberWithInteger:[[NSUserDefaults standardUserDefaults] integerForKey:@"time"]];
        GeneralTimer *timer = [[GeneralTimer alloc] init];
        [timer sendMetrics:seccion seconds:[NSString stringWithFormat:@"%@", timeNumber] access:nil];
    }
    [self.navigationController popViewControllerAnimated:YES];
}

- (IBAction)goToPollAction:(id)sender {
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

- (IBAction)searchBenefit:(id)sender {
    [_searchTextField resignFirstResponder];
    [self searchService];
}

- (IBAction)changeCityAction:(id)sender {
    [_searchTextField resignFirstResponder];
    [self clearTextFieldValidation];
    [self startModal:YES];
}

- (IBAction)reloadAction:(id)sender {
    hud = [[YBHud alloc] initWithHudType:DGActivityIndicatorAnimationTypeBallBeat andText:@"Cargando"];
    [hud showInView:self.view animated:YES];
    [self connected];
}

- (IBAction)chatButtonAction:(id)sender {
    action.delegate = self;
    [action startZendeskChat:self department:@"Beneficios"];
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

#pragma mark - Styles

-(void)setStyles {
    //_headerView.layer.shadowColor = [UIColor colorWithRed:0.0f / 255.0f green:32.0f / 255.0f blue:56.0f / 255.0f alpha:0.60f].CGColor;
    _headerView.layer.shadowOffset = CGSizeMake(1, 2);
    _headerView.layer.shadowOpacity = 0.5;
    _headerView.layer.shadowRadius = 5;
    
    _searchView.layer.cornerRadius = 5;
    //_searchView.layer.shadowColor = [UIColor colorWithRed:0.0f / 255.0f green:32.0f / 255.0f blue:56.0f / 255.0f alpha:0.60f].CGColor;
    _searchView.layer.shadowOffset = CGSizeMake(1, 2);
    _searchView.layer.shadowOpacity = 0.5;
    _searchView.layer.shadowRadius = 5;
    
    //Gesto para desaparecer el teclado al tocar la pantalla
    UIGestureRecognizer *tapper;
    tapper = [[UITapGestureRecognizer alloc]
              initWithTarget:self action:@selector(handleSingleTap:)];
    tapper.cancelsTouchesInView = NO;
    [self.view addGestureRecognizer:tapper];
}

-(void)startModal:(BOOL)type {
    AlertBenefitsViewController *modalView = [[AlertBenefitsViewController alloc] initWithNibName:@"AlertBenefitsViewController" bundle:[NSBundle mainBundle]];
    modalView.delegate = self;
    if (type) {
        modalView.changeCityBool = type;
    }
    modalView.modalPresentationStyle = UIModalPresentationFullScreen;
    modalView.modalPresentationStyle = UIModalPresentationCustom;
    [self presentViewController:modalView animated:YES completion:nil];
}

#pragma mark - Table View Delegate
//DELEGADOS DE TABLEVIEW

- (NSInteger)tableView:(nonnull UITableView *)tableView numberOfRowsInSection:(NSInteger)section {
    return 1;
}

-(NSInteger)numberOfSectionsInTableView:(UITableView *)tableView {
    return menuItems.count;
}

-(CGFloat)tableView:(UITableView *)tableView heightForRowAtIndexPath:(NSIndexPath *)indexPath {
    return 175;
}

-(UIView*)tableView:(UITableView *)tableView viewForHeaderInSection:(NSInteger)section {
    UIView *viewHeader = [[UIView alloc]initWithFrame:CGRectMake(0, 0, _benefitsTableView.frame.size.width, 1.0)];
    
    viewHeader.backgroundColor = [UIColor clearColor];
    
    return viewHeader;
}

-(CGFloat)tableView:(UITableView *)tableView heightForHeaderInSection:(NSInteger)section {
    return 10.0;
}

-(UITableViewCell *)tableView:(UITableView *)tableView cellForRowAtIndexPath:(NSIndexPath *)indexPath {
    return [self getCellForTableView:indexPath.section withTableView:tableView];
}

-(void)tableView:(UITableView *)tableView didSelectRowAtIndexPath:(NSIndexPath *)indexPath {
    BeneficioListViewController *navigation = [[BeneficioListViewController alloc]initWithNibName:@"BeneficioListViewController" bundle:[NSBundle mainBundle]];
    BenefitsCategoryListVO *benefits = menuItems[indexPath.section];
    navigation.keyService = [NSString stringWithFormat:@"%d", benefits.cve];
    navigation.categoryTitle = benefits.nombre;
    navigation.categoryDescription = benefits.descripcion;
    navigation.stateString = _stateString;
    navigation.cityString = _cityString;
    if (benefits.servicios > 0) {
        navigation.searchData = benefits.servicios;
    }
    [self registrarVisita:benefits.cve];
    [self.navigationController pushViewController:navigation animated:YES];
}
//llamado al tiempo vistas seccion
- (void)registrarVisita:(int)cve {
    NSString *nombre;
    NSString *categoria;
    GeneralTimer *timer = [[GeneralTimer alloc] init];
    switch (cve) {
        case 1:
            nombre = @"Educación";
            categoria = @"20";
            break;
        case 2:
            nombre = @"Donde comer?";
            categoria = @"21";
            break;
        case 3:
            nombre = @"Entretenimiento";
            categoria = @"22";
            break;
        case 4:
            nombre = @"Salud";
            categoria = @"23";
            break;
        case 5:
            nombre = @"Para tu auto";
            categoria = @"24";
            break;
        case 6:
            nombre = @"Otros...";
            categoria = @"31";
            break;
        case 7:
            nombre = @"Servicio Funerario";
            categoria = @"25";
            break;
        case 8:
            nombre = @"Deporte";
            categoria = @"26";
            break;
        case 11:
            nombre = @"Vivienda";
            categoria = @"27";
            break;
        case 12:
            nombre = @"Pintura";
            categoria = @"28";
            break;
        case 14:
            nombre  = @"Agencia de viajes";
            categoria = @"29";
            break;
        case 15:
            nombre = @"Hotel";
            categoria = @"30";
            break;
        default:
            nombre = @"Categoría no encontrada";
            categoria = @"99";
            break;
    }
    [timer sendVisits:@"23" access:categoria];
    NSLog(@"Categoría para CV %d: %@", cve, nombre);
}
//Configuracion de la celda
-(UITableViewCell *)getCellForTableView:(NSInteger)position withTableView:(UITableView *)tableView {
    [tableView registerNib:[UINib nibWithNibName:@"BenefitsCategoryTableViewCell" bundle:[NSBundle mainBundle]] forCellReuseIdentifier:CELL_LIST_ID];
    BenefitsCategoryTableViewCell *listCell = [tableView dequeueReusableCellWithIdentifier:CELL_LIST_ID];
    if(!listCell) {
        listCell = [[BenefitsCategoryTableViewCell alloc]initWithStyle:UITableViewCellStyleDefault reuseIdentifier:CELL_LIST_ID];
    }
    listCell.selectionStyle = UITableViewCellSelectionStyleNone;
    BenefitsCategoryListVO *benefits = menuItems[position];
    listCell.benefitsCategoryLabel.text = benefits.nombre;
    
    listCell.benefitsCategorySubtitleLabel.text = benefits.descripcion;
    NSString *urlString = [NSString stringWithFormat:@"%@", benefits.logo];
    NSString* webStringURL = [urlString stringByAddingPercentEncodingWithAllowedCharacters:[NSCharacterSet URLFragmentAllowedCharacterSet]];
    NSURL *url = [NSURL URLWithString:webStringURL];
    
    [listCell setBackgroundColor:[UIColor clearColor]];
    listCell.selectionStyle = UITableViewCellSelectionStyleNone;
    listCell.layer.cornerRadius = 5;
    listCell.benefitsImage.layer.cornerRadius = 5;
    listCell.clipsToBounds = YES;
    //[listCell.benefitsImage setImage:[UIImage imageNamed:@"imgBeneficiosPlaceholder"]];
    // Suponiendo que 'image' es tu UIImage descargado y 'url' es la URL original
    
    // Verificar si la imagen está en la caché
    BOOL imageInCache = [[SDImageCache sharedImageCache] diskImageDataExistsWithKey:urlString];

    if (imageInCache) {
        // La imagen está en la caché, cargarla desde allí
        [listCell.benefitsImage sd_setImageWithURL:url
                       placeholderImage:[UIImage imageNamed:@"imgBeneficiosPlaceholder"]];
    } else {
        [manager downloadImageWithURL:url  completed:^(UIImage *image, NSData *data, NSError *error, BOOL finished) {
             if (image) {
                 NSLog(@"finish... loading image %@",benefits.logo);
                 [[SDImageCache sharedImageCache] storeImage:image forKey:url.absoluteString completion:nil];
                 [listCell.benefitsImage setImage:image];
               
             } else {
                 NSLog(@"%@ : flowing-Url:- %@", error, urlString);
             }
        }];
    }
    return listCell;
}

-(void)tableView:(UITableView *)tableView willDisplayCell:(UITableViewCell *)cell forRowAtIndexPath:(NSIndexPath *)indexPath
{
    [cell setBackgroundColor:[UIColor clearColor]];

    CAGradientLayer *grad = [CAGradientLayer layer];
    grad.frame = cell.bounds;
    grad.colors = [NSArray arrayWithObjects:(id)[UIColor blueColor].CGColor, [UIColor redColor].CGColor, nil];

    [cell setBackgroundView:[[UIView alloc] init]];
    [cell.backgroundView.layer insertSublayer:grad atIndex:0];

    CAGradientLayer *selectedGrad = [CAGradientLayer layer];
    selectedGrad.frame = cell.bounds;
    selectedGrad.colors = [NSArray arrayWithObjects:(id)[[UIColor blackColor] CGColor], (id)[[UIColor whiteColor] CGColor], nil];

    [cell setSelectedBackgroundView:[[UIView alloc] init]];
    [cell.selectedBackgroundView.layer insertSublayer:selectedGrad atIndex:0];
}

#pragma mark - Alert Delegate

-(void)activeLocalization:(BOOL)type {
//    if ([self connected]) {
//        if (type) {
//            [self askPermissions];
//        } else {
//            hud = [[YBHud alloc] initWithHudType:DGActivityIndicatorAnimationTypeBallBeat andText:@"Cargando"];
//            [hud showInView:self.view animated:YES];
//            int estado = [SimplePersistance GetUserInfo].estado;
//            int ciudad = [SimplePersistance GetUserInfo].ciudad;
//            //NSLog(@"Estado: %d", estado);
//            //NSLog(@"Ciudad: %d", ciudad);
//        }
//    } else {
//        
//    }
    
}

//LLAMADO AL SERVICIO
-(void)serviceParams:(NSString*)requestNumber state:(NSString *)stateNumber city:(NSString *)cityNumber service:(NSString *)keyService company:(NSString *)companyID search:(NSString *)searchText latitud:(NSString *)latitud longitude:(NSString *)longitude {
    __weak typeof(self) weakSelf = self;
    [BenefitsMainWSFacade beneficiosMain:requestNumber state:stateNumber city:cityNumber service:keyService company:companyID search:searchText latitud:latitud longitude:longitude successBlock:^(id data) {
        __strong typeof(weakSelf) strongSelf = weakSelf;
        if (!strongSelf) return;
        BaseWSResponseVO *responseData = [Parser tryParseData:[data objectForKey:@"meta"] toObjectOfClass:[BaseWSResponseVO class]];
        if([responseData.status isEqualToString:@"ERROR"]){
            // ERROR
            NSMutableArray *result = [[data objectForKey:@"data"] objectForKey:@"response"];
            NSString *errorCode = [NSString stringWithFormat:@"%@", [result valueForKey:@"errorCode"]];
            [self->hud dismiss];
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
            NSDictionary *responseDict = [[data objectForKey:@"data"] objectForKey:@"response"];
            NSMutableArray *result = [responseDict objectForKey:@"Categorias"];
            
            NSString *clv = [NSString stringWithFormat:@"%@", [responseDict objectForKey:@"Clave"]];
            
            if ([clv isEqualToString:@"1"]) {
                [self->hud dismiss];
                NSString *message = [NSString stringWithFormat:@"%@", [responseDict objectForKey:@"Mensaje"]];
                 [self presentViewController:[Alerts showNewAlertWithTitle:@"Alerta" andMessage:message titleButton:@"Aceptar" setAcceptBlock:^{
                     [self backNavigation];
                 } btnCancel:NO andSetCancel:nil errorCode:nil whitFontSize:0] animated:YES completion:nil];
            } else {
                
                if ([requestNumber isEqualToString:@"8"]) {
                    NSDictionary *responseDict = [[data objectForKey:@"data"] objectForKey:@"response"];
                    NSDictionary *datosCiudad = [responseDict objectForKey:@"datosCiudad"];
                    
                    if (datosCiudad && ![datosCiudad isKindOfClass:[NSNull class]]) {
                        // Formato con objeto datosCiudad (soporta numEstado/num_estado, etc.)
                        id stateVal = datosCiudad[@"numEstado"] ?: datosCiudad[@"num_estado"];
                        id cityVal = datosCiudad[@"numCiudad"] ?: datosCiudad[@"num_ciudad"];
                        id nameVal = datosCiudad[@"nombreCiudad"] ?: datosCiudad[@"nombre_ciudad"];
                        
                        _stateString = [NSString stringWithFormat:@"%@", stateVal];
                        _cityString = [NSString stringWithFormat:@"%@", cityVal];
                        NSString *city = [[NSString stringWithFormat:@"%@", nameVal] capitalizedString];
                        _cityText.text = [NSString stringWithFormat:@"¿No estás en %@?", city];
                    } else {
                        // Formato plano en responseDict (soporta numEstado/num_estado, etc.)
                        id stateVal = responseDict[@"numEstado"] ?: responseDict[@"num_estado"];
                        id cityVal = responseDict[@"numCiudad"] ?: responseDict[@"num_ciudad"];
                        id nameVal = responseDict[@"nombreCiudad"] ?: responseDict[@"nombre_ciudad"];
                        
                        _stateString = [NSString stringWithFormat:@"%@", stateVal];
                        _cityString = [NSString stringWithFormat:@"%@", cityVal];
                        NSString *city = [[NSString stringWithFormat:@"%@", nameVal] capitalizedString];
                        _cityText.text = [NSString stringWithFormat:@"¿No estás en %@?", city];
                    }
                }
                
                BenefitsCategoryListVO *checkVO = [[BenefitsCategoryListVO alloc] init];
                checkVO = [Parser tryParseData:result[0] toObjectOfClass:[BenefitsCategoryListVO class]];
                if (checkVO.cve == 0) {
                    [_benefitsTableView setHidden:YES];
                    [_benefitsTableView setUserInteractionEnabled:NO];
                    [strongSelf.searchResultsCollectionView setHidden:YES];
                    [self showNormalAlert:[NSString stringWithFormat:@"%@", checkVO.descripcion] setAcceptBlock:nil andSetCancel:nil];
                } else {
                    if (strongSelf.checkSearch == YES) {
                        NSMutableArray *searchCupons = [[NSMutableArray alloc] init];
                        for(int i=0;i<result.count;i++) {
                            BenefitsCategoryListVO *category = [Parser tryParseData:result[i] toObjectOfClass:[BenefitsCategoryListVO class]];
                            NSMutableArray *resultSearch = [result[i] objectForKey:@"servicios"];
                            if (resultSearch.count > 0) {
                                for(int j=0;j<resultSearch.count;j++) {
                                    BenefitsCupponListVO *benefitsListVO = [[BenefitsCupponListVO alloc] init];
                                    benefitsListVO = [Parser tryParseData:resultSearch[j] toObjectOfClass:[BenefitsCupponListVO class]];
                                    NSDictionary *benefitData = resultSearch[j];
                                    id companyID = benefitData[@"idEmpresa"] ?: benefitData[@"id_empresa"];
                                    if (companyID != nil && ![companyID isKindOfClass:[NSNull class]]) {
                                        benefitsListVO.idEmpresa = [companyID intValue];
                                    }
                                    // Guardamos y asociamos la categoría a cada cupón para la navegación al modal de detalle.
                                    objc_setAssociatedObject(benefitsListVO, @"categoryCode", @(category.cve), OBJC_ASSOCIATION_RETAIN_NONATOMIC);
                                    [searchCupons addObject:benefitsListVO];
                                }
                            }
                        }
                        
                        strongSelf->cupponSearchItems = searchCupons;
                        
                        // Muestra el collection view, oculta la tabla
                        [strongSelf.benefitsTableView setHidden:YES];
                        [strongSelf.benefitsTableView setUserInteractionEnabled:NO];
                        [strongSelf.searchResultsCollectionView setHidden:NO];
                        [strongSelf.searchResultsCollectionView setUserInteractionEnabled:YES];
                        [strongSelf.searchResultsCollectionView reloadData];
                    } else {
                        // Lista de categorías sin búsqueda
                        for(int i=0;i<result.count;i++) {
                            BenefitsCategoryListVO *benefitsCategoryVO = [[BenefitsCategoryListVO alloc] init];
                            benefitsCategoryVO = [Parser tryParseData:result[i] toObjectOfClass:[BenefitsCategoryListVO class]];
                            [results addObject:benefitsCategoryVO];
                        }

                        strongSelf->menuItems = results;
                        
                        [strongSelf.benefitsTableView setHidden:NO];
                        [strongSelf.benefitsTableView setUserInteractionEnabled:YES];
                        [strongSelf.searchResultsCollectionView setHidden:YES];
                        [strongSelf.benefitsTableView reloadData];
                    }
                }
                dispatch_after(dispatch_time(DISPATCH_TIME_NOW, (int64_t)(1.0 * NSEC_PER_SEC)), dispatch_get_main_queue(), ^{
                    [hud dismiss];
                });
            }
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

#pragma mark - Location Manager // Recheability

- (void)connected {
    //SE REVISA CONEXIÓN A INTERNET
    Reachability *reach = [Reachability reachabilityForInternetConnection];
    
    if ([reach currentReachabilityStatus]) {
        [self conexionViewSuccess];
        [self askPermissions];
//        [self startService];
    } else {
        [self conexionViewError];
    }
}

//SE PIDE PERMISOS DE LOCALIZACIÓN
-(void)askPermissions {
    self.locationManager = [[CLLocationManager alloc] init];
    self.locationManager.delegate = self;
   
    [self.locationManager requestWhenInUseAuthorization];
}

-(void)locationManager:(CLLocationManager *)manager didChangeAuthorizationStatus:(CLAuthorizationStatus)status {
    if (status == kCLAuthorizationStatusDenied) {
        [self startService];
    }
    else if (status == kCLAuthorizationStatusAuthorizedWhenInUse || status == kCLAuthorizationStatusAuthorizedAlways) {
        [self startLocation];
    }
}

//SE INICIA LOCALIZACIÓN
-(void)startLocation {
    self.locationManager.distanceFilter = kCLDistanceFilterNone;
    self.locationManager.desiredAccuracy = kCLLocationAccuracyKilometer; // 10 m
    [self.locationManager startUpdatingLocation];
    CLGeocoder *geocoder = [[CLGeocoder alloc] init];
    [geocoder reverseGeocodeLocation:self.locationManager.location completionHandler:^(NSArray<CLPlacemark *> *placemarks, NSError *error) {
       if (error == nil && placemarks.count > 0) {
           CLPlacemark *placemark = [placemarks firstObject];
           NSString *city = [placemark.locality stringByReplacingOccurrencesOfString:@"." withString:@""];
           NSString *state = placemark.administrativeArea;
           NSLog(@"City: %@, State: %@", city, state);
           [self serviceParams:@"8" state:nil city:nil service:nil company:nil search:nil latitud:city longitude:state];
       } else {
           NSLog(@"Error al obtener la ciudad: %@", error.localizedDescription);
       }
    }];
}
+(NSString *)getStateForName:(NSString *)code{
    
    // Convertimos a mayúsculas y eliminamos el punto
    code = [code uppercaseString];
    code = [code stringByReplacingOccurrencesOfString:@"." withString:@""];
           
    return [self stateNameForCode:code];
    
}
+(NSString *)stateNameForCode:(NSString *)code {
    NSDictionary *stateCodes = @{
        @"AGU": @"Aguascalientes",
        @"BCN": @"Baja California",
        @"BCS": @"Baja California Sur",
        @"CAM": @"Campeche",
        @"CHP": @"Chiapas",
        @"CHH": @"Chihuahua",
        @"CMX": @"Ciudad de México",
        @"COA": @"Coahuila de Zaragoza",
        @"COL": @"Colima",
        @"DUR": @"Durango",
        @"GUA": @"Guanajuato",
        @"GRO": @"Guerrero",
        @"HID": @"Hidalgo",
        @"JAL": @"Jalisco",
        @"MIC": @"Michoacán de Ocampo",
        @"MOR": @"Morelos",
        @"MEX": @"México",
        @"NAY": @"Nayarit",
        @"NLE": @"Nuevo León",
        @"OAX": @"Oaxaca",
        @"PUE": @"Puebla",
        @"QUE": @"Querétaro",
        @"ROO": @"Quintana Roo",
        @"SLP": @"San Luis Potosí",
        @"SIN": @"Sinaloa",
        @"SON": @"Sonora",
        @"TAB": @"Tabasco",
        @"TAM": @"Tamaulipas",
        @"TLA": @"Tlaxcala",
        @"VER": @"Veracruz de Ignacio de la Llave",
        @"YUC": @"Yucatán",
        @"ZAC": @"Zacatecas"

    };
    NSString *stateName = stateCodes[code];
    return stateName ? stateName : @"Unknown State";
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

#pragma mark - AlertBenefit Delegate

-(void)expireSession {
    LogOutHelper *navigation = [[LogOutHelper alloc] init];
    [navigation logOutNavigation:self.navigationController];
}

-(void)changeCityValues:(NSString *)state numCity:(NSString *)city nameCity:(NSString *)name {
    hud = [[YBHud alloc] initWithHudType:DGActivityIndicatorAnimationTypeBallBeat andText:@"Cargando"];
    [hud showInView:self.view animated:YES];
    _stateString = state;
    _cityString = city;
    NSString *cityName = name;
    cityName = [cityName capitalizedString];
    _cityText.text = [NSString stringWithFormat:@"¿No estás en %@?", cityName];
    _checkSearch = NO;
    [self serviceParams:@"3" state:state city:city service:nil company:nil search:nil latitud:nil longitude:nil];
}

-(BOOL)textFieldShouldReturn:(UITextField *)textField {
    
    if (textField.returnKeyType != UIReturnKeyNext) {
        [textField resignFirstResponder];
        [self searchService];
    }
    
    return NO;
}

- (BOOL)textFieldShouldEndEditing:(UITextField *)textField {
    [_benefitsTableView setUserInteractionEnabled:YES];
    [textField resignFirstResponder];
    return YES;
}

-(void)textFieldDidBeginEditing:(UITextField *)textField {
    [_benefitsTableView setUserInteractionEnabled:NO];
    [self clearTextFieldValidation];
}

-(BOOL)textField:(UITextField *)textField shouldChangeCharactersInRange:(NSRange)range replacementString:(NSString *)string {
    if ([textField isFirstResponder]) {
        if ([[[textField textInputMode] primaryLanguage] isEqualToString:@"emoji"] || ![[textField textInputMode] primaryLanguage]) {
            return NO;
        }
    }
    return YES;
}

//Accion para desaparecer el teclado al tocar la pantalla
- (void)handleSingleTap:(UITapGestureRecognizer *) sender {
    [self.view endEditing:YES];
}

-(void)searchService {
    if ([self emptyValidation]) {
        hud = [[YBHud alloc] initWithHudType:DGActivityIndicatorAnimationTypeBallBeat andText:@"Buscando"];
        [hud showInView:self.view animated:YES];
        _checkSearch = YES;
        [self serviceParams:@"6" state:_stateString city:_cityString service:nil company:nil search:_searchTextField.text latitud:nil longitude:nil];
    }
}


#pragma mark - Empty Validation
-(BOOL)emptyValidation {
    if ([_searchTextField.text isEqualToString:@""]) {
        [self showValidationError:@"El campo no puede estar vacío"];
        return NO;
    }
    
    return YES;
}

-(void)clearTextFieldValidation {
    [self.searchTextField.layer setBorderColor:[UIColor grayColor].CGColor];
    [elbl removeFromSuperview];
    elbl = nil;
}

-(void)showValidationError:(NSString*)em {
    [self clearTextFieldValidation];
    
    [self.searchTextField.layer setBorderColor:[UIColor redColor].CGColor];
    
    elbl = [[UILabel alloc]initWithFrame:CGRectMake(0, self.searchTextField.frame.size.height - 2, self.searchTextField.frame.size.width, 38)];
    [elbl setTextAlignment:NSTextAlignmentRight];
    [elbl setFont:[UIFont systemFontOfSize:11]];
    [elbl setTextColor:[Colors coppelErrorRed]];
    elbl.text = em;
    
    elbl.alpha = 0.0;
    
    [UIView animateWithDuration:1.0 animations:^
     {
        elbl.alpha = 1.0;
     }];
    
    [Animations viewVibrateAnimationForItem:self.searchTextField];
    
    [self.searchTextField addSubview:elbl];
}

#pragma mark - Show Alert

-(void) showNormalAlert:(NSString*)message setAcceptBlock:(void(^)(void))accept andSetCancel:(void(^)(void))cancel{
    dispatch_async(dispatch_get_main_queue(), ^(void) {
        AlertViewController *alert = [[AlertViewController alloc] initWithNibName:@"AlertViewController" bundle:[NSBundle mainBundle]];
        [alert restartView];
        alert.newStyle = YES;
        [alert setAcceptBlock:accept];
        [alert setCancelBlock:cancel];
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
            alert.lblMessage.font = [font fontWithSize:14];
        }
        alert.lblMessage.text = message;
        [alert titleHidden];
        [alert.alertImage setImage:[UIImage imageNamed: @"icnError"]];
        [hud dismiss];
    });
}

-(void)conexionViewError {
    [hud dismiss];
    [_benefitsTableView setHidden:YES];
    [_searchView setHidden:YES];
    [_errorTitleLabel setHidden:NO];
    [_errorMessageLabel setHidden:NO];
    [_reloadButton setHidden:NO];
    [_cityText setHidden:YES];
    [_changeCityButton setHidden:YES];
    [_reloadButton setUserInteractionEnabled:YES];
    [_changeCityButton setUserInteractionEnabled:NO];
}

-(void)conexionViewSuccess {
    [_benefitsTableView setHidden:NO];
    [_searchView setHidden:NO];
    [_errorTitleLabel setHidden:YES];
    [_errorMessageLabel setHidden:YES];
    [_reloadButton setHidden:YES];
    [_cityText setHidden:NO];
    [_changeCityButton setHidden:NO];
    [_reloadButton setUserInteractionEnabled:NO];
    [_changeCityButton setUserInteractionEnabled:YES];
}

//SE INICIA SERVICIO CON LOCALIZACIÓN
-(void)startService {
    int estado = [SimplePersistance GetUserInfo].estado;
    _stateString = [NSString stringWithFormat:@"%d", estado];
    int ciudad = [SimplePersistance GetUserInfo].ciudad;
    _cityString = [NSString stringWithFormat:@"%d", ciudad];
    [self serviceParams:@"3" state:[NSString stringWithFormat:@"%d", estado] city:[NSString stringWithFormat:@"%d", ciudad] service:nil company:nil search:nil latitud:nil longitude:nil];
}

- (void)changePollUI {
    [_redIcon setHidden:YES];
}

@end

#pragma mark - Collection View DataSource & Delegate

@interface BenefitsMainViewController (CollectionViewDelegate) <UICollectionViewDataSource, UICollectionViewDelegate, BenefitsCupponDelegate>
@end

@implementation BenefitsMainViewController (CollectionViewDelegate)

- (NSInteger)collectionView:(nonnull UICollectionView *)collectionView numberOfItemsInSection:(NSInteger)section {
    return cupponSearchItems.count;
}

- (nonnull __kindof UICollectionViewCell *)collectionView:(nonnull UICollectionView *)collectionView cellForItemAtIndexPath:(nonnull NSIndexPath *)indexPath {
    BenefitsListCollectionViewCell *cell = [collectionView dequeueReusableCellWithReuseIdentifier:CELL_COLLECTION_ID forIndexPath:indexPath];
    
    cell.contentView.layer.cornerRadius = 6;
    cell.contentView.layer.masksToBounds = YES;
    cell.layer.shadowOffset = CGSizeMake(1, 2);
    cell.layer.shadowOpacity = 0.5;
    cell.layer.shadowRadius = 6;
    cell.clipsToBounds = NO;
    cell.layer.masksToBounds = NO;
    
    BenefitsCupponListVO *benefits = cupponSearchItems[indexPath.row];
    NSString *descount = [NSString stringWithFormat:@"%@", benefits.descuento];
    cell.discountLabel.text = descount;

    NSString *urlString = [NSString stringWithFormat:@"%@", benefits.ruta];
    NSString* webStringURL = [urlString stringByAddingPercentEncodingWithAllowedCharacters:[NSCharacterSet URLFragmentAllowedCharacterSet]];
    NSURL *url = [NSURL URLWithString:webStringURL];
    
    BOOL imageInCache = [[SDImageCache sharedImageCache] diskImageDataExistsWithKey:urlString];

    if (imageInCache) {
        [cell.benefitCuponLogoImage sd_setImageWithURL:url
                       placeholderImage:[UIImage imageNamed:@"imgBeneficiosPlaceholder"]];
    } else {
        [manager downloadImageWithURL:url  completed:^(UIImage *image, NSData *data, NSError *error, BOOL finished) {
             if (image) {
                 [[SDImageCache sharedImageCache] storeImage:image forKey:url.absoluteString completion:nil];
                 [cell.benefitCuponLogoImage setImage:image];
             }
        }];
    }
    
    return cell;
}

- (void)collectionView:(UICollectionView *)collectionView didSelectItemAtIndexPath:(NSIndexPath *)indexPath {
    BenefitsCupponListVO *benefits = cupponSearchItems[indexPath.row];
    if (benefits.idEmpresa <= 0) {
        [self showNormalAlert:@"No fue posible identificar el beneficio seleccionado. Intenta nuevamente." setAcceptBlock:nil andSetCancel:nil];
        return;
    }
    
    BeneficiosCuponModalViewController *modalView = [[BeneficiosCuponModalViewController alloc] initWithNibName:@"BeneficiosCuponModalViewController" bundle:[NSBundle mainBundle]];
    modalView.delegate = self;
    // Se asigna el category code que fue guardado al buscar por cupón
    NSNumber *categoryCode = objc_getAssociatedObject(benefits, @"categoryCode");
    modalView.keyService = [NSString stringWithFormat:@"%@", categoryCode];
    modalView.idEmpresa = [NSString stringWithFormat:@"%d", benefits.idEmpresa];
    modalView.stateString = _stateString;
    modalView.cityString = _cityString;
    modalView.modalPresentationStyle = UIModalPresentationFullScreen;
    modalView.modalPresentationStyle = UIModalPresentationCustom;
    [self presentViewController:modalView animated:YES completion:nil];
}

@end
