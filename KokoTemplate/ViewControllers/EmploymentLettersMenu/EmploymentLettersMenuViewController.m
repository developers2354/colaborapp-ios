//
//  EmploymentLettersMenuViewController.m
//  KokoTemplate
//
//  Created by Sergio on 7/3/18.
//  Copyright © 2018 Kokonut. All rights reserved.
//

#import "EmploymentLettersMenuViewController.h"
#import "EmploymentLetterListTableViewCell.h"
#import "LetterDetailViewController.h"
#import "LetterMenuVO.h"
#import "LetterDetailOptionsVO.h"
#import "EmploymentLetterMenuWSFacade.h"
#import "GeneralTimer.h"
#import "LetterDetailWSFacade.h"
#import "EmplomentLetterCollectionViewCell.h"

@interface EmploymentLettersMenuViewController () <PushNavigationDelegate> {
    YBHud *hud;
    NSMutableArray*menuItemsDetail;
    NSMutableDictionary *optionsData;
    NSMutableArray *kinderGartenItems;
    NSMutableArray *workTimeItems;
    SWRevealViewController *revealController;
    NSMutableArray<NSString*> *menuItems;
    NSMutableArray *completeResults;
    PollsCheck *pollCheck;
    GetSectionIDandImage *getStuff;
    NSMutableArray *loadSubSectionsArrray;
    DeskChatViewController *action;
    AppDelegate *appDel;
    NSString *seccion;
}

@property (weak, nonatomic) IBOutlet UILabel *emplymentLetterLabel;
@property (weak, nonatomic) IBOutlet UIView *iconView;
@property (weak, nonatomic) IBOutlet UIButton *backToHomeButton;
@property (weak, nonatomic) IBOutlet UIButton *reloadButton;
@property (weak, nonatomic) IBOutlet UILabel *errorTitleLabel;
@property (weak, nonatomic) IBOutlet UILabel *errorMessageLabel;
@property (weak, nonatomic) IBOutlet UILabel *seleccionInfoLabel;

@property (weak, nonatomic) IBOutlet UILabel *infoLabel;

@property (weak, nonatomic) IBOutlet UIView *headerView;

@property (nonatomic, assign) BOOL typeList;
@property (weak, nonatomic) IBOutlet UIImageView *redPointImage;
@property (weak, nonatomic) IBOutlet UIButton *chatButton;
@property (weak, nonatomic) IBOutlet UIImageView *notificationBadgeZendesk;

@end

@implementation EmploymentLettersMenuViewController

- (void)viewDidLoad {
    [super viewDidLoad];
    appDel = (AppDelegate*) [UIApplication sharedApplication].delegate;
    appDel.delegateForNavigation = self;
    action = [[DeskChatViewController alloc]init];
    hud = [[YBHud alloc] initWithHudType:DGActivityIndicatorAnimationTypeBallBeat andText:@"Cargando"];
    [hud showInView:self.view animated:YES];
    _typeList = YES;
    completeResults = [[NSMutableArray alloc] init];
    menuItemsDetail = [[NSMutableArray alloc] init];
    kinderGartenItems = [[NSMutableArray alloc] init];
    workTimeItems = [[NSMutableArray alloc] init];
    optionsData = [[NSMutableDictionary alloc] init];
    getStuff = [[GetSectionIDandImage alloc] init];
    loadSubSectionsArrray = [[NSMutableArray alloc] init];
    [self loadSubSections];
    //Menu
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
            [_backToHomeButton addTarget:revealController action:@selector(revealToggle:) forControlEvents:UIControlEventTouchUpInside];
        }
    }
    completeResults = [[NSMutableArray alloc] init];
    menuItems = [[NSMutableArray alloc]initWithObjects:@"Constancia Laboral",@"Visa Pasaporte", @"Credito Bancario",@"IMSS", @"Infonavit", @"Guarderia", nil];
    _letterCollection.delegate = self;
    _letterCollection.dataSource = self;
    [_letterCollection registerNib:[UINib nibWithNibName:@"EmplomentLetterCollectionViewCell" bundle:nil] forCellWithReuseIdentifier:@"LetterCell"];
    pollCheck = [[PollsCheck alloc] init];
    if ([pollCheck checkPolls]) {
        [_redPointImage setHidden:NO];
    }
    GeneralTimer *timer = [[GeneralTimer alloc] init];
    [timer startTimer];
    seccion =  @"22" ;
    [timer sendVisits:seccion access:@"0"];
    [[NSUserDefaults standardUserDefaults] synchronize];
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
    //_headerView.layer.shadowColor = [UIColor colorWithRed:0.0f / 255.0f green:32.0f / 255.0f blue:56.0f / 255.0f alpha:0.60f].CGColor;
    _headerView.layer.shadowOffset = CGSizeMake(1, 2);
    _headerView.layer.shadowOpacity = 0.5;
    _headerView.layer.shadowRadius = 5;
}

- (void)didReceiveMemoryWarning {
    [super didReceiveMemoryWarning];
    // Dispose of any resources that can be recreated.
}

#pragma mark - Load subsections
-(void)loadSubSections {
    RealmFacade *rlm = [RealmFacade sharedInstance];
    NSArray *getSections = [rlm getUserSections];
    if (getSections.count > 0) {
        NSMutableArray *subSectionsArray = [[NSMutableArray alloc] init];
        for(int h = 0; h < getSections.count; h++) {
            SectionsVO *sectionJson = getSections[h];
            if (sectionJson.idu_seccion == 10) {
                [subSectionsArray addObject:sectionJson.subseccion];
            }
        }
        NSArray *checkArray = subSectionsArray[0];
        for(int i = 0; i <checkArray.count; i++) {
            SubSectionVO *subItem = subSectionsArray[0][i];
            LetterMenuVO *letterVO = [[LetterMenuVO alloc] init];
            letterVO.idu_seccion = subItem.idu_subseccion;
            letterVO.subseccion_nombre = subItem.subseccion_nombre;
            letterVO.nombreImagen = [self getImageIconLoan:subItem.idu_subseccion];
            [loadSubSectionsArrray addObject:letterVO];
        }
        [_letterCollection reloadData];
    } else {
        for(int i = 0; i<6; i++) {
            LetterMenuVO *letterVO = [[LetterMenuVO alloc] init];
            if (i == 0) {
                letterVO.idu_seccion = 5;
                letterVO.subseccion_nombre = @"Constancia laboral";
                letterVO.nombreImagen = [self getImageIconLoan:5];
            } else if (i == 1) {
                letterVO.idu_seccion = 6;
                letterVO.subseccion_nombre = @"Visa o Pasaporte";
                letterVO.nombreImagen = [self getImageIconLoan:6];
            } else if (i == 2) {
                letterVO.idu_seccion = 7;
                letterVO.subseccion_nombre = @"Crédito bancario";
                letterVO.nombreImagen = [self getImageIconLoan:7];
            } else if (i == 3) {
                letterVO.idu_seccion = 8;
                letterVO.subseccion_nombre = @"Infonavit";
                letterVO.nombreImagen = [self getImageIconLoan:8];
            } else if (i == 4) {
                letterVO.idu_seccion = 9;
                letterVO.subseccion_nombre = @"IMSS";
                letterVO.nombreImagen = [self getImageIconLoan:9];
            } else {
                letterVO.idu_seccion = 10;
                letterVO.subseccion_nombre = @"Guardería";
                letterVO.nombreImagen = [self getImageIconLoan:10];
            }
            [loadSubSectionsArrray addObject:letterVO];
        }
    }
}

-(NSString*)getImageIconLoan:(int)IDLoan {
    NSString *imageName = @"";
    switch (IDLoan){
        case 5: imageName = @"icono_cartas_laborales_laboral";
        break;
        case 6: imageName = @"icono_cartas_laborales_visa_pasaporte";
        break;
        case 7: imageName = @"icono_cartas_laborales_bancaria";
        break;
        case 8: imageName = @"icono_cartas_laborales_infonavit";
        break;
        case 9: imageName = @"icono_cartas_laborales_imss";
        break;
        case 10: imageName = @"icono_cartas_laborales_guarderia";
        break;
    }
    return imageName;
}

- (IBAction)messageCenterNavigation:(id)sender {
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
            }
        }
    } else {
    }
}

- (IBAction)backAction:(id)sender {
    UserVO *user = [SimplePersistance GetUserInfo];
    if([[ReachabilityManager sharedInstance] isReachable] && !user.beneficiosDesdeMenu) {
        NSNumber *timeNumber = [NSNumber numberWithInteger:[[NSUserDefaults standardUserDefaults] integerForKey:@"time"]];
        GeneralTimer *timer = [[GeneralTimer alloc] init];
        [timer sendMetrics:seccion seconds:[NSString stringWithFormat:@"%@", timeNumber] access:nil];
    }
    [self.navigationController popViewControllerAnimated:YES];
}

- (IBAction)reloadAction:(id)sender {
    hud = [[YBHud alloc] initWithHudType:DGActivityIndicatorAnimationTypeBallBeat andText:@"Cargando"];
    [hud showInView:self.view animated:YES];
    [self connected];
}

- (IBAction)chatButtonAction:(id)sender {
    action.delegate = self;
    [action startZendeskChat:self department:@"Cartas laborales menú"];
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
        [self hideErrorView];
        [self getData];
    } else {
        [self showErrorView];
    }
}

//llamado al tiempo vistas seccion
- (void)registrarVisita:(int)cve {
    NSString *nombre;
    NSString *categoria;
    GeneralTimer *timer = [[GeneralTimer alloc] init];
    switch (cve) {
        case 1:
            nombre = @"laboral";
            categoria = @"14";
            break;
        case 2:
            nombre = @"Visa pasaporte";
            categoria = @"15";
            break;
        case 3:
            nombre = @"Credito Bancario";
            categoria = @"16";
            break;
        case 4:
            nombre = @"infonavit";
            categoria = @"18";
            break;
        case 5:
            nombre = @"Imss";
            categoria = @"17";
            break;
        case 6:
            nombre = @"Guarderia";
            categoria = @"19";
            break;
        default:
            nombre = @"Categoría no encontrada";
            categoria = @"99";
            break;
    }
    [timer sendVisits:@"22" access:categoria];
    NSLog(@"Categoría para CV %d: %@", cve, nombre);
}
//Set de acciones para los botones, dependiendo el numero de tag que tenga cada uno. (Ver los tags en el Xib de EmploymentLettersMenuViewController)
-(void)goToOption:(int)tag {
    hud = [[YBHud alloc] initWithHudType:DGActivityIndicatorAnimationTypeBallBeat andText:@"Cargando"];
    [hud showInView:self.view animated:YES];
    NSString *idUser = [NSString stringWithFormat:@"%d", [SimplePersistance GetUserInfo].cliente];
    NSUInteger count = tag - 4;
    [self registrarVisita:tag - 4];
    [LetterDetailWSFacade employmentLetterWithEmployeeNumber:idUser letterType:[NSString stringWithFormat:@"%d", (int)count] successBlock:^(id data) {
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
            NSString *clave = [NSString stringWithFormat:@"%@", [[[data valueForKey:@"data"] valueForKey:@"response"] valueForKey:@"Clave"]];
            if ([clave containsString:@"null"]) {
                NSMutableArray *results = [[NSMutableArray alloc] init];
                NSMutableArray *result = [[[data objectForKey:@"data"] objectForKey:@"response"] objectForKey:@"datosCarta"];
                NSMutableArray *resultWithTime = [[[data objectForKey:@"data"] objectForKey:@"response"] objectForKey:@"DatosGuarderia"];
                NSMutableArray *resultWorkTime = [[[[data objectForKey:@"data"] objectForKey:@"response"] objectForKey:@"DatosGuarderia"] objectForKey:@"datoshorario"];
                NSString *message = [[[data objectForKey:@"data"] objectForKey:@"response"] objectForKey:@"mensajeSello"];
                
                [self->hud dismiss];
                NSUInteger tagNumber = tag - 5;
                LetterMenuVO *prints = self->completeResults[(int)tagNumber];
                //NSLog(@"%d", prints.Restantes);
                LetterDetailViewController *letterDetail = [[LetterDetailViewController alloc]initWithNibName:@"LetterDetailViewController" bundle:[NSBundle mainBundle]];
                NSUInteger count = tag - 4;
                letterDetail.tipoCarta = (int)count;
                letterDetail.message = message;
                letterDetail.titleHeaderLabel = [self getHeaderName:(int)tag];
                [self->optionsData removeAllObjects];
                for(int i=0;i<result.count;i++) {
                    LetterDetailOptionsVO *optionsVO = [[LetterDetailOptionsVO alloc] init];
                    optionsVO = [Parser tryParseData:result[i] toObjectOfClass:[LetterDetailOptionsVO class]];
                    int iduValue = optionsVO.idu_datoscartas;
                    if ((iduValue == 16 || iduValue == 15 || iduValue == 12) && (int)count == 6) {
                        optionsVO.idu_defaultdatoscarta = 0;
                    } else {
                        [optionsData setValue:[NSString stringWithFormat:@"%d", optionsVO.idu_defaultdatoscarta] forKey:[NSString stringWithFormat:@"%d", optionsVO.idu_datoscartas]];
                    }
                    
                    if ((int)count == 6) {
                        self->kinderGartenItems = resultWithTime;
                        self->workTimeItems = resultWorkTime;
                    }
                    [results addObject:optionsVO];
                }
                self->menuItemsDetail = results;
                
                letterDetail.optionsData = self->optionsData;
                letterDetail.menuItems = self->menuItemsDetail;
                letterDetail.kinderGartenItems = self->kinderGartenItems;
                letterDetail.workTimeItems = self->workTimeItems;
                [self.navigationController pushViewController:letterDetail animated:YES];
            } else {
                NSString *message = [NSString stringWithFormat:@"%@", [[[data valueForKey:@"data"] valueForKey:@"response"] valueForKey:@"Mensaje"]];
                [self->hud dismiss];
                [self showPrintsAlert:message setAcceptBlock:nil andSetCancel:nil];
            }
        }
    } errorBlock:^(id error) {
        //NSLog(@"%@", error);
        [hud dismiss];
        GeneralTimer *timer = [[GeneralTimer alloc] init];
        [timer stopTimer];
        [self presentViewController:[Alerts showNewAlertWithTitle:@"Alerta" andMessage:@"Servicio no disponible en este momento, intente más tarde" titleButton:@"Aceptar" setAcceptBlock:nil btnCancel:NO andSetCancel:nil errorCode:nil whitFontSize:0] animated:YES completion:nil];
    }];
}

-(void)getData {
    NSString *idUser = [NSString stringWithFormat:@"%d", [SimplePersistance GetUserInfo].cliente];
    [EmploymentLetterMenuWSFacade employmentLetterWithEmployeeNumber:idUser successBlock:^(id data) {
        NSMutableArray *results = [[NSMutableArray alloc] init];
        NSMutableArray *check = [[data objectForKey:@"data"] objectForKey:@"response"];
        NSMutableArray *result = [[[data objectForKey:@"data"] objectForKey:@"response"] objectForKey:@"CartasRestantes"];
        LetterMenuVO *checkVO = [[LetterMenuVO alloc] init];
        [hud dismiss];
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
                    [self backNavigation];
                }
            } btnCancel:NO andSetCancel:nil errorCode:errorCode whitFontSize:0] animated:YES completion:nil];
        } else {
                checkVO = [Parser tryParseData:check toObjectOfClass:[LetterMenuVO class]];
                if (checkVO.Clave == 5) {
                    [hud dismiss];
                    [self showErrorView];
                    [_reloadButton setUserInteractionEnabled:NO];
                    _errorMessageLabel.text = checkVO.Mensaje;
                } else if (checkVO.Clave == 9) {
                    [hud dismiss];
                    [self showErrorView];
                    [_reloadButton setUserInteractionEnabled:NO];
                    _errorMessageLabel.text = checkVO.Mensaje;
                } else if (checkVO.Clave != 0) {
                    [hud dismiss];
                    [self showErrorView];
                    [_reloadButton setUserInteractionEnabled:NO];
                    _errorMessageLabel.text = checkVO.Mensaje;
                } else if (checkVO.Clave == 0) {
                    for(int i=0;i<result.count;i++) {
                        LetterMenuVO *optionsVO = [[LetterMenuVO alloc] init];
                        optionsVO = [Parser tryParseData:result[i] toObjectOfClass:[LetterMenuVO class]];
                        [results addObject:optionsVO];
                    }
                    completeResults = results;
                    [hud dismiss];
                }
            }
        
    } errorBlock:^(id error) {
        //NSLog(@"%@", error);
        [hud dismiss];
        GeneralTimer *timer = [[GeneralTimer alloc] init];
        [timer stopTimer];
        [self presentViewController:[Alerts showNewAlertWithTitle:@"Alerta" andMessage:@"Servicio no disponible en este momento, intente más tarde" titleButton:@"Aceptar" setAcceptBlock:^{[self backNavigation];} btnCancel:NO andSetCancel:nil errorCode:nil whitFontSize:0] animated:YES completion:nil];
    }];
}

-(NSString*)getHeaderName:(int)tag {
    if (tag == 5) {
        return @"Constancia laboral";
    } else if (tag == 6) {
        return @"Visa o Pasaporte";
    } else if (tag == 7) {
        return @"Crédito bancario";
    } else if (tag == 8) {
        return @"Infonavit";
    } else if (tag == 9) {
        return @"IMSS";
    } else if (tag == 10) {
        return @"Guardería";
    }
    return @"";
}

#pragma mark - Show Alert

-(void) showPrintsAlert:(NSString*)message setAcceptBlock:(void(^)(void))accept andSetCancel:(void(^)(void))cancel{
    dispatch_async(dispatch_get_main_queue(), ^(void){
        AlertViewController *alertPrint = [[AlertViewController alloc] initWithNibName:@"AlertViewController" bundle:[NSBundle mainBundle]];
        [alertPrint restartView];
        [alertPrint setAcceptBlock:accept];
        [alertPrint setCancelBlock:cancel];
        alertPrint.newStyle = YES;
        alertPrint.lblTitle.text = @"Atención";
        alertPrint.lblMessage.text = message;
        UIFont *font = alertPrint.lblMessage.font;
        alertPrint.lblMessage.font = [font fontWithSize:12];
        alertPrint.modalPresentationStyle = UIModalPresentationFullScreen;
        alertPrint.modalPresentationStyle = UIModalPresentationCustom;
        [self presentViewController:alertPrint animated:YES completion:nil];
        [alertPrint buttonCancelHidden];
        [alertPrint imageHidden];
        [hud dismiss];
    });
}

#pragma mark - Error View

-(void)showErrorView {
    [_reloadButton setHidden:NO];
    [_reloadButton setUserInteractionEnabled:YES];
    [_letterCollection setHidden:YES];
    [_infoLabel setHidden:YES];
    [_errorTitleLabel setHidden:NO];
    [_errorMessageLabel setHidden:NO];
    [_seleccionInfoLabel setHidden:YES];
    dispatch_after(dispatch_time(DISPATCH_TIME_NOW, (int64_t)(1.0 * NSEC_PER_SEC)), dispatch_get_main_queue(), ^{
        [hud dismiss];
    });
}

-(void)hideErrorView {
    [_reloadButton setHidden:YES];
    [_reloadButton setUserInteractionEnabled:NO];
    [_letterCollection setHidden:NO];
    [_infoLabel setHidden:NO];
    [_errorTitleLabel setHidden:YES];
    [_errorMessageLabel setHidden:YES];
    [_seleccionInfoLabel setHidden:NO];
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

- (void)changePollUI {
    [_redPointImage setHidden:YES];
}

#pragma mark - UICollectionView Delegate


- (NSInteger)collectionView:(UICollectionView *)collectionView numberOfItemsInSection:(NSInteger)section {
    return loadSubSectionsArrray.count;
}

- (UICollectionViewCell *)collectionView:(UICollectionView *)collectionView cellForItemAtIndexPath:(NSIndexPath *)indexPath {
    static NSString* cellIdentifier = @"LetterCell";
    EmplomentLetterCollectionViewCell * cell = [_letterCollection dequeueReusableCellWithReuseIdentifier:cellIdentifier forIndexPath:indexPath];
    LetterMenuVO *letterVO = loadSubSectionsArrray[indexPath.row];
    cell.letterImage.image = [UIImage imageNamed:letterVO.nombreImagen];
    cell.letterNameLabel.text = letterVO.subseccion_nombre;
    cell.letterNameLabel.numberOfLines = 2;
    [Styles setLabelDashboardCell:cell.letterNameLabel];
    cell.tag = letterVO.idu_seccion;
    return cell;
}

//Seleccion de Celda en el collectionView.
-(void)collectionView:(UICollectionView *)collectionView didSelectItemAtIndexPath:(NSIndexPath *)indexPath {
    [collectionView setUserInteractionEnabled:NO];
    LetterMenuVO *letterVO = loadSubSectionsArrray[indexPath.row];
    if ([self checkFirebaseValdiation:letterVO.idu_seccion]) {
        [self goToOption:letterVO.idu_seccion];
    }
    dispatch_after(dispatch_time(DISPATCH_TIME_NOW, (int64_t)(1.2 * NSEC_PER_SEC)), dispatch_get_main_queue(), ^{
        [collectionView setUserInteractionEnabled:YES];
    });
}

-(BOOL)checkFirebaseValdiation:(int)IDFirebase {
    int firebaseValue = 0;
    switch (IDFirebase){
        case 5: firebaseValue = 3;
        break;
        case 6: firebaseValue = 4;
        break;
        case 7: firebaseValue = 5;
        break;
        case 8: firebaseValue = 6;
        break;
        case 9: firebaseValue = 7;
        break;
        case 10: firebaseValue = 8;
        break;
    }
    if ([ModuleCheck checkModuleActive:firebaseValue]) {
        [self presentViewController:[Alerts showNewAlertWithTitle:@"Alerta" andMessage:[ModuleCheck getMessageBlock:firebaseValue] titleButton:@"Aceptar" setAcceptBlock:nil btnCancel:NO andSetCancel:nil errorCode:nil whitFontSize:0] animated:YES completion:nil];
        return NO;
    } else {
        return YES;
    }
}

@end
