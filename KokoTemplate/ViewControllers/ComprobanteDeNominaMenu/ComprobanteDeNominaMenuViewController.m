//
//  ComprobanteDeNominaMenuViewController.m
//  KokoTemplate
//
//  Created by Christian Fernandez on 06/07/18.
//  Copyright © 2018 Kokonut. All rights reserved.
//

#import "ComprobanteDeNominaMenuViewController.h"

@interface ComprobanteDeNominaMenuViewController () <PushNavigationDelegate> {
    PollsCheck *pollCheck;
    AppDelegate *appDel;
}
@property (weak, nonatomic) IBOutlet UIButton *backButton;

@property (weak, nonatomic) IBOutlet UIButton *reloadButton;
@property (weak, nonatomic) IBOutlet UILabel *errorTitleLabel;
@property (weak, nonatomic) IBOutlet UILabel *errorMessageLabel;
@property (weak, nonatomic) IBOutlet UILabel *headerLabel;
@property (weak, nonatomic) IBOutlet UIImageView *redPointImage;
@property (weak, nonatomic) IBOutlet UIButton *chatButton;
@property (weak, nonatomic) IBOutlet UIImageView *notificationBadgeZendesk;

@end

@implementation ComprobanteDeNominaMenuViewController{
    SWRevealViewController *revealController;
    YBHud *hud;
    UserPayrollsVM *userPayrolls;
    NSMutableArray *voucherArray;
    NSArray *datosPensionados;
    NSArray *originalData;
    GetSectionIDandImage *getStuff;
    DeskChatViewController *action;
    NSString *seccion;
}

@synthesize collectionView;
@synthesize btnMenu;
@synthesize headerView;

- (void)viewDidLoad {
    [super viewDidLoad];
    // Loader view
    action = [[DeskChatViewController alloc]init];
    hud = [[YBHud alloc] initWithHudType:DGActivityIndicatorAnimationTypeBallBeat andText:@"Cargando"];
    // Do any additional setup after loading the view from its nib.
    if (IS_IPHONE_5) {
        UIFont *font = _headerLabel.font;
        _headerLabel.font = [font fontWithSize:16];
    }
    pollCheck = [[PollsCheck alloc] init];
    if ([pollCheck checkPolls]) {
        [_redPointImage setHidden:NO];
    }
    appDel = (AppDelegate*) [UIApplication sharedApplication].delegate;
    appDel.delegateForNavigation = self;
    originalData = [[NSMutableArray alloc] init];
    revealController = [self revealViewController];
    if (revealController){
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
    userPayrolls = [[UserPayrollsVM alloc] init];
    [self setData];
    [self callPayrollCatalog];
    getStuff = [[GetSectionIDandImage alloc] init];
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

-(void)viewWillDisappear:(BOOL)animated {
    app.delegateForNavigation = nil;
}

-(void)viewDidLayoutSubviews {
    [super viewDidLayoutSubviews];
   // headerView.layer.shadowColor = [UIColor colorWithRed:0.0f / 255.0f green:32.0f / 255.0f blue:56.0f / 255.0f alpha:0.60f].CGColor;
    headerView.layer.shadowOffset = CGSizeMake(1, 2);
    headerView.layer.shadowOpacity = 1;
    headerView.layer.shadowRadius = 5;
}

#pragma mark - WS User Payroll
-(void) callPayrollCatalog{
    //CODIGO PARA LLAMAR AL SERVICIO DE COLABORADOR EN CASA
    if(![[ReachabilityManager sharedInstance] isReachable]){
        [self showErrorView];
    } else{
        [self hideErrorView];
        [self wsUserPayrollList];
    }
}

-(void) wsUserPayrollList{
    [hud showInView:self.view];
    GeneralTimer *timer = [[GeneralTimer alloc] init];
    [timer startTimer];
    seccion =@"21";
    [timer sendVisits:seccion access:@"0"];
    [[NSUserDefaults standardUserDefaults] synchronize];
    UserVO *userData = [SimplePersistance GetUserInfo];
    userPayrolls.serviceMenuData = [[NSMutableArray alloc] init];
    [PayrollsWSFacade payrollUserList:userData request:@"4" type:nil successBlock:^(id data) {
        [self userPayrollListOnSuccess:data request:@"1" type:@"0" indexNumber:@"0"];
    } errorBlock:^(id data){
        [self userPayrollListOnError:data];
    }];
}

//LLAMADO DE SERVICIO
-(void) userPayrollListOnSuccess:(id) data request:(NSString*)requestNumber type:(NSString*)type indexNumber:(NSString*)index {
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
                UserVO *user = [SimplePersistance GetUserInfo];
                if(user.beneficiosDesdeMenu) {
                    LogOutHelper *navigation = [[LogOutHelper alloc] init];
                    [navigation backNavigationForMenu:self.navigationController];
                }else{
                    [self.navigationController popViewControllerAnimated:YES];
                }
            }
        } btnCancel:NO andSetCancel:nil errorCode:errorCode whitFontSize:0] animated:YES completion:nil];
    } else{
        // SUCCESS
        
        // Menu data Only
        
        /*
         Comprobantes de Nomina         Key en servicio de consulta
         1: Nómina                    -> Fechas_nominas
         2: Fondo de Ahorro            -> Fecha_Corte_Cuenta
         3: Gasolina                   -> Fecha_Gasolina
         4: PTU                        -> Fechas_Utilidades
         5: Pensión Alimenticia       -> fechasPensiones
         6: Aguinaldo                  -> Fechas_Aguinaldo
        */
        
        
        
        if ([type isEqualToString:@"0"]) {
            NSArray *opcionesNomina = [[[data objectForKey:@"data"] objectForKey:@"response"] objectForKey:@"Opciones_nomina"];
            
            for(int i = 0; i < opcionesNomina.count; i++) {
                [userPayrolls.serviceMenuData addObject: [Parser tryParseData:opcionesNomina[i] toObjectOfClass:[UserPayrollsVO class]]];
            }
            voucherArray = [[NSMutableArray alloc] init];
            RealmFacade *rlm = [RealmFacade sharedInstance];
            NSArray *getSections = [rlm getUserSections];
            
            if (getSections.count > 0) {
                NSMutableArray *subSectionsArray = [[NSMutableArray alloc] init];
                for(int h = 0; h < getSections.count; h++) {
                    SectionsVO *sectionJson = getSections[h];
                    if (sectionJson.idu_seccion == 17 && sectionJson.subseccion.count > 0) {
                        [subSectionsArray addObject:sectionJson.subseccion];
                    }
                }
                
                if (subSectionsArray.count > 0) {
                    for(int i = 0; i < userPayrolls.serviceMenuData.count; i++){
                        UserPayrollsVO *data = userPayrolls.serviceMenuData[i];
                        
                        if(![data.sfechanomina isEqualToString: @"0"]){
                            for(int j = 0; j <subSectionsArray.count; j++) {
                                SubSectionVO *subItem = subSectionsArray[0][j];
                                NSString *nameOri = subItem.subseccion_nombre;
                                NSString *nameSub = [self subSectionName:data.itipocomprobante];
                                if ([nameOri isEqualToString:nameSub]) {
                                    data.menuId = [NSString stringWithFormat:@"%d", i+1];
                                    [voucherArray addObject:data];
                                }
                            }
                        }
                    }
                }
            } else {
                for(int i = 0; i < userPayrolls.serviceMenuData.count; i++){
                    UserPayrollsVO *data = userPayrolls.serviceMenuData[i];
                    // valida si muestra los iconos de nomina
                    if(![data.sfechanomina isEqualToString: @"0"]){
                        data.menuId = [NSString stringWithFormat:@"%d", i+1];
                        [voucherArray addObject:data];
                    }
                }
            }
            if(voucherArray.count > 0){
                // Collection View
                
                collectionView.delegate = self;
                collectionView.dataSource = self;
                
                [collectionView registerNib:[UINib nibWithNibName:@"ComprobanteDeNominaItemCollectionViewCell" bundle:nil] forCellWithReuseIdentifier:@"ComprobateNominaItemCell"];
                
                [collectionView reloadData];
            }
        } else {
            GeneralTimer *timer = [[GeneralTimer alloc] init];
           
            if([type isEqualToString:@"1"]){
                // NOMINA
                [timer sendVisits:@"21" access:@"8"];
                NSArray *fechaNominas = [[[data objectForKey:@"data"] objectForKey:@"response"] objectForKey:@"Fechas_nominas"];
                [userPayrolls.serviceMenuData addObject: [Parser tryParseData:fechaNominas[0] toObjectOfClass:[UserPayrollsVO class]]];
                
                // UserData Cache
                userPayrolls.fechaNominas = [[NSMutableArray alloc] init];
                for(int i = 0; i < fechaNominas.count; i++){
                    UserPayrollsVO *data = [Parser tryParseData:fechaNominas[i] toObjectOfClass:[UserPayrollsVO class]];
                    [userPayrolls.fechaNominas addObject:data];
                }
                originalData = [[NSArray alloc] initWithArray:userPayrolls.fechaNominas];
                UserPayrollsVO* dataToSend = voucherArray[[index intValue]];
                PayrollListDetailViewController* nominaDetail = [[PayrollListDetailViewController alloc] initWithNibName:@"PayrollListDetailViewController" bundle:[NSBundle mainBundle]];
                nominaDetail.dataArray = userPayrolls.fechaNominas;
                if (originalData.count == userPayrolls.fechaNominas.count) {
                    [nominaDetail configureTableWithReceiptData:dataToSend];
                } else {
                    [userPayrolls.fechaNominas removeAllObjects];
                    [userPayrolls.fechaNominas addObjectsFromArray:originalData];
                    nominaDetail.dataArray = userPayrolls.fechaNominas;
                    [nominaDetail configureTableWithReceiptData:dataToSend];
                }
                [self.navigationController pushViewController:nominaDetail animated:YES];
            } else if([type isEqualToString:@"2"]){
                // FONDO DE AHORRO
                [timer sendVisits:@"21" access:@"10"];
                NSArray *fechaCorteCuenta = [[[data objectForKey:@"data"] objectForKey:@"response"] objectForKey:@"Fecha_Corte_Cuenta"];
                [userPayrolls.serviceMenuData addObject: [Parser tryParseData:fechaCorteCuenta[0] toObjectOfClass:[UserPayrollsVO class]]];
                
                // UserData Cache
                userPayrolls.fechaCorteCuenta = [[NSMutableArray alloc] init];
                for(int i = 0; i < fechaCorteCuenta.count; i++){
                    UserPayrollsVO *data = [Parser tryParseData:fechaCorteCuenta[i] toObjectOfClass:[UserPayrollsVO class]];
                    [userPayrolls.fechaCorteCuenta addObject:data];
                }
                UserPayrollsVO* dataToSend = voucherArray[[index intValue]];
                PayrollListDetailViewController* nominaDetail = [[PayrollListDetailViewController alloc] initWithNibName:@"PayrollListDetailViewController" bundle:[NSBundle mainBundle]];
                nominaDetail.dataArray = userPayrolls.fechaCorteCuenta;
                [nominaDetail configureTableWithReceiptData:dataToSend];
                [self.navigationController pushViewController:nominaDetail animated:YES];
            } else if([type isEqualToString:@"3"]){
                // GASOLINA
                [timer sendVisits:@"21" access:@"11"];
                NSArray *fechaGasolina = [[[data objectForKey:@"data"] objectForKey:@"response"] objectForKey:@"Fecha_Gasolina"];
                [userPayrolls.serviceMenuData addObject: [Parser tryParseData:fechaGasolina[0] toObjectOfClass:[UserPayrollsVO class]]];
                
                // UserData Cache
                userPayrolls.fechaGasolina = [[NSMutableArray alloc] init];
                for(int i = 0; i < fechaGasolina.count; i++){
                    UserPayrollsVO *data = [Parser tryParseData:fechaGasolina[i] toObjectOfClass:[UserPayrollsVO class]];
                    [userPayrolls.fechaGasolina addObject:data];
                }
                UserPayrollsVO* dataToSend = voucherArray[[index intValue]];
                PayrollListDetailViewController* nominaDetail = [[PayrollListDetailViewController alloc] initWithNibName:@"PayrollListDetailViewController" bundle:[NSBundle mainBundle]];
                nominaDetail.dataArray = userPayrolls.fechaGasolina;
                [nominaDetail configureTableWithReceiptData:dataToSend];
                [self.navigationController pushViewController:nominaDetail animated:YES];
            } else if([type isEqualToString:@"4"]){
                // PTU
                [timer sendVisits:@"21" access:@"12"];
                NSArray *fechaUtilidades = [[[data objectForKey:@"data"] objectForKey:@"response"] objectForKey:@"Fechas_Utilidades"];
                [userPayrolls.serviceMenuData addObject: [Parser tryParseData:fechaUtilidades[0] toObjectOfClass:[UserPayrollsVO class]]];
                
                // UserData Cache
                userPayrolls.fechaUtilidades = [[NSMutableArray alloc] init];
                for(int i = 0; i < fechaUtilidades.count; i++){
                    UserPayrollsVO *data = [Parser tryParseData:fechaUtilidades[i] toObjectOfClass:[UserPayrollsVO class]];
                    [userPayrolls.fechaUtilidades addObject:data];
                }
                UserPayrollsVO* dataToSend = voucherArray[[index intValue]];
                PayrollListDetailViewController* nominaDetail = [[PayrollListDetailViewController alloc] initWithNibName:@"PayrollListDetailViewController" bundle:[NSBundle mainBundle]];
                nominaDetail.dataArray = userPayrolls.fechaUtilidades;
                [nominaDetail configureTableWithReceiptData:dataToSend];
                [self.navigationController pushViewController:nominaDetail animated:YES];
            } else if([type isEqualToString:@"5"]){
                // PENSION ALIMENTICIA
                [timer sendVisits:@"21" access:@"13"];
                datosPensionados = [[[data objectForKey:@"data"] objectForKey:@"response"] objectForKey:@"DatosPencion"];
                NSArray *fechaPensiones = [[[data objectForKey:@"data"] objectForKey:@"response"] objectForKey:@"fechasPensiones"];
                [userPayrolls.serviceMenuData addObject: [Parser tryParseData:fechaPensiones[0] toObjectOfClass:[UserPayrollsVO class]]];
                
                // UserData Cache
                userPayrolls.fechaPensiones = [[NSMutableArray alloc] init];
                for(int i = 0; i < fechaPensiones.count; i++){
                    UserPayrollsVO *data = [Parser tryParseData:fechaPensiones[i] toObjectOfClass:[UserPayrollsVO class]];
                    [userPayrolls.fechaPensiones addObject:data];
                }
                UserPayrollsVO* dataToSend = voucherArray[[index intValue]];
                PensionBeneficiarioListViewController *nominaDetail = [[PensionBeneficiarioListViewController alloc] initWithNibName:@"PensionBeneficiarioListViewController" bundle:[NSBundle mainBundle]];
                nominaDetail.beneficiaryData = datosPensionados;
                nominaDetail.receiptData = dataToSend;
                nominaDetail.dataArray = userPayrolls.fechaPensiones;
                
                [self.navigationController pushViewController:nominaDetail animated:YES];
            } else{
                // AGUINALDO
                [timer sendVisits:@"21" access:@"9"];
                NSArray *fechaAguinaldo = [[[data objectForKey:@"data"] objectForKey:@"response"] objectForKey:@"Fechas_Aguinaldo"];
                [userPayrolls.serviceMenuData addObject: [Parser tryParseData:fechaAguinaldo[0] toObjectOfClass:[UserPayrollsVO class]]];
                
                // UserData Cache
                userPayrolls.fechaAguinaldo = [[NSMutableArray alloc] init];
                for(int i = 0; i < fechaAguinaldo.count; i++){
                    UserPayrollsVO *data = [Parser tryParseData:fechaAguinaldo[i] toObjectOfClass:[UserPayrollsVO class]];
                    [userPayrolls.fechaAguinaldo addObject:data];
                }
                UserPayrollsVO* dataToSend = voucherArray[[index intValue]];
                PayrollListDetailViewController* nominaDetail = [[PayrollListDetailViewController alloc] initWithNibName:@"PayrollListDetailViewController" bundle:[NSBundle mainBundle]];
                nominaDetail.dataArray = userPayrolls.fechaAguinaldo;
                [nominaDetail configureTableWithReceiptData:dataToSend];
                [self.navigationController pushViewController:nominaDetail animated:YES];
            }
            [hud dismissAnimated:YES];
        }
    }
    [hud dismissAnimated:YES];
}

-(NSString*)subSectionName:(NSString*)ID {
    NSString *nameSubSection = @"";
    int checkID = [ID intValue];
    switch (checkID) {
        case 1: nameSubSection = @"Nómina";
        break;
        case 2: nameSubSection = @"Fondo de ahorro";
        break;
        case 3: nameSubSection = @"Gas";
        break;
        case 4: nameSubSection = @"PTU";
        break;
        case 5: nameSubSection = @"Pensión alimenticia";
        break;
        case 6: nameSubSection = @"Aguinaldo";
        break;
    }
    return nameSubSection;
}
//MENSAJE DE ERROR EN SERVICIO
-(void) userPayrollListOnError:(id) error{
    [hud dismissAnimated:YES];
    [self presentViewController:[Alerts showNewAlertWithTitle:@"Alerta" andMessage:@"Servicio no disponible en este momento, intente más tarde" titleButton:@"Aceptar" setAcceptBlock:^{
         UserVO *user = [SimplePersistance GetUserInfo];
         if(user.beneficiosDesdeMenu) {
             LogOutHelper *navigation = [[LogOutHelper alloc] init];
             [navigation backNavigationForMenu:self.navigationController];
         }else{
             [self.navigationController popViewControllerAnimated:YES];
         }
    } btnCancel:NO andSetCancel:nil errorCode:@"Servicio no disponible en este momento, intente más tarde" whitFontSize:0] animated:YES completion:nil];
}

-(void) setData{
    
    //Menu
    revealController = [self revealViewController];
    if (revealController)
    {
        revealController.delegate = self;
        [revealController panGestureRecognizer];
        [revealController tapGestureRecognizer];
        //Add an image to your project & set that image here.
        
        [revealController.panGestureRecognizer setEnabled:YES];
        [revealController.tapGestureRecognizer setEnabled:YES];
        
        [btnMenu addTarget:revealController action:@selector(revealToggle:) forControlEvents:UIControlEventTouchUpInside];
        
    }
    
}

- (void)didReceiveMemoryWarning {
    [super didReceiveMemoryWarning];
    // Dispose of any resources that can be recreated.
}

- (NSInteger)collectionView:(UICollectionView *)collectionView numberOfItemsInSection:(NSInteger)section{
    return voucherArray.count;
}

// The cell that is returned must be retrieved from a call to -dequeueReusableCellWithReuseIdentifier:forIndexPath:
- (UICollectionViewCell *)collectionView:(UICollectionView *)collectionView cellForItemAtIndexPath:(NSIndexPath *)indexPath{
    static NSString* cellIdentifier = @"ComprobateNominaItemCell";
    ComprobanteDeNominaItemCollectionViewCell * cell = [collectionView dequeueReusableCellWithReuseIdentifier:cellIdentifier forIndexPath:indexPath];
    UserPayrollsVO* data = voucherArray[indexPath.row];
    if([data.menuId isEqualToString:@"1"]){
        data.imageName = @"icono_nomina_nomina";
        data.sectionTitle = @"Nómina";
    }
    else if([data.menuId isEqualToString:@"2"]){
        data.imageName = @"icono_nomina_fondo";
        data.sectionTitle = @"Fondo de ahorro";
    }
    else if([data.menuId isEqualToString:@"3"]){
        data.imageName = @"icono_nomina_gasolina";
        data.sectionTitle = @"Gasolina";
    }
    else if([data.menuId isEqualToString:@"4"]){
        data.imageName = @"icono_nomina_ptu";
        data.sectionTitle = @"PTU";
    }
    else if([data.menuId isEqualToString:@"5"]){
        data.imageName = @"icono_nomina_pension_alimenticia";
        data.sectionTitle = @"Pensión Alimenticia";
    }
    else{
        data.imageName = @"icono_nomina_aguinaldo";
        data.sectionTitle = @"Aguinaldo";
    }
    [cell configureCell:data];
    return cell;
}

-(void)collectionView:(UICollectionView *)collectionView didSelectItemAtIndexPath:(NSIndexPath *)indexPath {
    int value = 0;
    UserPayrollsVO* dataCheck = voucherArray[indexPath.row];
    if ([dataCheck.sectionTitle isEqualToString:@"Nómina"]) {
        value = 9;
    } else if ([dataCheck.sectionTitle isEqualToString:@"Fondo de ahorro"]) {
        value = 14;
    } else if ([dataCheck.sectionTitle isEqualToString:@"Gasolina"]) {
        value = 11;
    } else if ([dataCheck.sectionTitle isEqualToString:@"PTU"]) {
        value = 12;
    } else if ([dataCheck.sectionTitle isEqualToString:@"Pensión Alimenticia"]) {
        value = 13;
    } else {
        value = 10;
    }
    
    if ([ModuleCheck checkModuleActive:value]) {
        [self presentViewController:[Alerts showNewAlertWithTitle:@"Alerta" andMessage:[ModuleCheck getMessageBlock:value] titleButton:@"Aceptar" setAcceptBlock:nil btnCancel:NO andSetCancel:nil errorCode:nil whitFontSize:0] animated:YES completion:nil];
    } else {
        [hud showInView:self.view];
        UserPayrollsVO* data = voucherArray[indexPath.row];
        UserVO *userData = [SimplePersistance GetUserInfo];
        NSString *stringMenu = data.menuId;
        [PayrollsWSFacade payrollUserList:userData request:@"3" type:data.menuId successBlock:^(id data) {
            [self userPayrollListOnSuccess:data request:@"3" type:stringMenu indexNumber:[NSString stringWithFormat:@"%ld", (long)indexPath.row]];
        } errorBlock:^(id data){
            [self userPayrollListOnError:data];
        }];
    }
}

- (CGSize)collectionView:(UICollectionView *)collectionView layout:(UICollectionViewLayout *)collectionViewLayout sizeForItemAtIndexPath:(NSIndexPath *)indexPath;{
    if (IS_IPHONE_5) {
        CGSize defaultSize = defaultSize = CGSizeMake((collectionView.frame.size.width/2)-40, (collectionView.frame.size.width/2)-10);
        return defaultSize;
    } else {
        CGSize defaultSize = defaultSize = CGSizeMake((collectionView.frame.size.width/2)-80, (collectionView.frame.size.width/2)-30);
        return defaultSize;
    }
}

//ACCIONES BOTONES
- (IBAction)backToHomeAction:(id)sender {
    UserVO *user = [SimplePersistance GetUserInfo];
    if([[ReachabilityManager sharedInstance] isReachable] && !user.beneficiosDesdeMenu) {
        NSNumber *timeNumber = [NSNumber numberWithInteger:[[NSUserDefaults standardUserDefaults] integerForKey:@"time"]];
        GeneralTimer *timer = [[GeneralTimer alloc] init];
        [timer sendMetrics:seccion seconds:[NSString stringWithFormat:@"%@", timeNumber] access:nil];
    }
    [self.navigationController popViewControllerAnimated:YES];
}

- (IBAction)pollsAction:(id)sender {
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

- (IBAction)reloadAction:(id)sender {
    [self callPayrollCatalog];
}

- (IBAction)chatButtonAction:(id)sender {
    action.delegate = self;
    [action startZendeskChat:self department:@"Comprobante de nomina menú"];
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

#pragma mark - Error View

-(void)showErrorView {
    [_reloadButton setHidden:NO];
    [_reloadButton setUserInteractionEnabled:YES];
    [_errorTitleLabel setHidden:NO];
    [_errorMessageLabel setHidden:NO];
    [collectionView setHidden:YES];
    [collectionView setUserInteractionEnabled:NO];
    dispatch_after(dispatch_time(DISPATCH_TIME_NOW, (int64_t)(1.0 * NSEC_PER_SEC)), dispatch_get_main_queue(), ^{
        [hud dismiss];
    });
}

-(void)hideErrorView {
    [_reloadButton setHidden:YES];
    [_reloadButton setUserInteractionEnabled:NO];
    [_errorTitleLabel setHidden:YES];
    [_errorMessageLabel setHidden:YES];
    [collectionView setHidden:NO];
    [collectionView setUserInteractionEnabled:YES];
}

- (void)changePollUI {
    [_redPointImage setHidden:YES];
}

@end
