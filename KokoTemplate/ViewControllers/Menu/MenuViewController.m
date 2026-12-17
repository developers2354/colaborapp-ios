//
//  MenuViewController.m
//  KokoTemplate
//
//  Created by Christian on 09/11/17.
//  Copyright © 2017 Kokonut. All rights reserved.
//

#import "MenuViewController.h"
#import "EmploymentLettersMenuViewController.h"
#import "LoansSavingFoundViewController.h"
#import "GastosDeViajeViewController.h"
#import "ProfileCoppelFacade.h"
#import "ManagerRequestWSFacade.h"
#import "DashboardHolidayModuleViewController.h"
#import "WorkerHolidayDashboardViewController.h"
#import "DashboardHolidayModuleViewController.h"
#import "ManagerHolidaysWS.h"
#import "DashboardWSFacade.h"
#import "VisionaryViewController.h"
#import "NoticesViewController.h"
#import "StayHomeViewController.h"
#import "ProfileOptionsViewController.h"
#import "QRCodeReaderViewController.h"
#import "QRCodeReader.h"
#import "QRWSFacade.h"
#import "WelcomeCalculatorViewController.h"
#import "SampleMSALUtil.h"
#import <SDWebImage/SDWebImageDownloader.h>
#import <SDWebImage/SDImageCache.h>
#import "KokoTemplate-Swift.h"
@interface MenuViewController (){
    SWRevealViewController *revealController;
    YBHud *hud;
    GetSectionIDandImage *getStuff;
    SDWebImageDownloader *manager;
    NSString *seccion ;
}

@property (weak, nonatomic) IBOutlet UIButton *btnImgProfile;
@property (weak, nonatomic) IBOutlet UITableView *navigationTable;
@property (weak, nonatomic) IBOutlet UILabel *lblUserName;
@property (weak, nonatomic) IBOutlet UILabel *lblVersion;
@property (weak, nonatomic) IBOutlet UILabel *lblDeveloper;
@property (weak, nonatomic) IBOutlet UILabel *lblVerPerfil;
@property (weak, nonatomic) IBOutlet UILabel *lblColaborador;

@property (nonatomic, assign) BOOL multipleLegals;
@property (nonatomic, assign) BOOL twoLegals;
@property (nonatomic, assign) BOOL oneLegal;
@property (weak, nonatomic) IBOutlet UIImageView *imageCerrarSesion;
@property UITapGestureRecognizer *tapper;
@property UITapGestureRecognizer *profileTapper;
@property (nonatomic, assign) NSInteger contador;
@property (weak, nonatomic) IBOutlet UIView *profileView;
@property (weak, nonatomic) IBOutlet NSLayoutConstraint *profileToNumberConstraint;
@property (weak, nonatomic) IBOutlet NSLayoutConstraint *userNumberWidthConstraint;

@end

@implementation MenuViewController{
    NSMutableArray<NSString*> *menuItems;
    NSMutableArray<NSString*> *menuItemsImage;
    int numeroEmpleado;
    NSString *emailEmpleado;
    NSUserDefaults *defaults;
    NSString *uuid;
}

- (void)viewDidLoad {
    [super viewDidLoad];
    manager = [SDWebImageDownloader sharedDownloader];
    // Do any additional setup after loading the view from its nib.
    [Styles setLabelNameColaborador:_lblUserName];
    [Styles setLabelbtnVerPerfil:_lblVerPerfil];
    [Styles setLabelNumColaborador:_lblColaborador];
    _lblColaborador.adjustsFontSizeToFitWidth = YES;
    _lblColaborador.minimumScaleFactor = 0.8;
    _btnImgProfile.imageView.contentMode = UIViewContentModeScaleAspectFill;
    [Styles setSmallLabelGray192:_lblVersion];
    [Styles setSmallLabelGray192:_lblDeveloper];
    _tapper = [[UITapGestureRecognizer alloc] initWithTarget:self action:@selector(handleSingleTap:)];
    [_tapper setNumberOfTouchesRequired:1];
    _tapper.cancelsTouchesInView = NO;
    
    _profileTapper = [[UITapGestureRecognizer alloc] initWithTarget:self action:@selector(goToProfileOptions:)];
    [_profileTapper setNumberOfTouchesRequired:1];
    _profileTapper.cancelsTouchesInView = NO;
    
    [_profileView addGestureRecognizer:_profileTapper];
    numeroEmpleado = [SimplePersistance GetUserInfo].cliente;
    emailEmpleado  = [NSString stringWithFormat:@"%@", [SimplePersistance GetUserInfo].email];
    uuid           = [[NSString alloc] initWithString:[[[UIDevice currentDevice] identifierForVendor] UUIDString]];
    
    NSInteger empresa = [SimplePersistance GetUserInfo].empresa;
    ConfigManager *manager = [ConfigManager shared];
    NSNumber *companyID = [NSNumber numberWithLong:empresa];
    manager.userCompanyID = companyID;
    [[GafetePrefetcher shared] prefetchGafeteImages];
}

#pragma mark - Set Data

-(void)setData{
    
    _btnImgProfile.clipsToBounds = YES;
    _btnImgProfile.layer.cornerRadius = _btnImgProfile.frame.size.width/2;
    [self loadImage];
    getStuff = [[GetSectionIDandImage alloc] init];
    menuItems = [[NSMutableArray alloc] init];
    [menuItems addObject:@"Inicio"];
    menuItemsImage = [[NSMutableArray alloc] init];
    RealmFacade *rlm = [RealmFacade sharedInstance];
    NSArray *getSections = [rlm getUserSections];
    
    if (getSections.count > 0 || [SimplePersistance GetUserInfo].EsFilial == 1) {
        
        for (int h=0; h<getSections.count; h++) {
            SectionsVO *sectionJson = getSections[h];
            if (![sectionJson.seccion_nombre isEqualToString:@"Encuestas"] && ![sectionJson.seccion_nombre isEqualToString:@"Perfil"]) {
                [menuItems addObject:sectionJson.seccion_nombre];
            }
        }
        NSArray *copyMenuArray = [getStuff sectionArray:menuItems];
        [menuItems removeAllObjects];
        [menuItems addObjectsFromArray:copyMenuArray];
        
        for (int i=0; i<menuItems.count; i++) {
            if (i == 0) {
                [menuItemsImage addObject:@"icono_Inicio"];
            } else {
                [menuItemsImage addObject: [getStuff getImageName:menuItems[i]]];
            }
        }
        
    } else {
        [menuItemsImage addObject:@"icono_Inicio"];
        bool isAdmin = [Utils validarUsuario];
        
        NSString *checkGafeteDigital = [NSString stringWithFormat:@"%@", [[NSUserDefaults standardUserDefaults] stringForKey:@"BLOCK_BADGE"]];
        NSInteger empresa = [SimplePersistance GetUserInfo].empresa;
        FIRRemoteConfig *remoteConfig = [FIRRemoteConfig remoteConfig];
        FIRRemoteConfigValue *configValue = [remoteConfig configValueForKey:@"configuracion_general"];
        
        NSString *jsonString = configValue.stringValue;
        NSError *error;
        NSData *data = [jsonString dataUsingEncoding:NSUTF8StringEncoding];
        NSDictionary *configDict = [NSJSONSerialization JSONObjectWithData:data options:0 error:&error];
        
        NSString *allowedCompaniesString = configDict[@"Empresas_Gafete"];
        if (!allowedCompaniesString || [allowedCompaniesString length] == 0) {
            NSLog(@"Empresas_Gafete no se encontró o está vacía.");
            return;
        }
        NSString *companiesWithSeparators = [NSString stringWithFormat:@",%@,", allowedCompaniesString];
        NSString *searchString = [NSString stringWithFormat:@",%ld,", (long)empresa];
        BOOL isCompanyAllowed = [companiesWithSeparators containsString:searchString];
        
        if (([checkGafeteDigital containsString:@"NO"] && isCompanyAllowed) || isAdmin) {
            [menuItems addObject:@"Mi Gafete"];
            [menuItemsImage addObject:@"icono_gafeteV2"];
        }
        
        NSString *checkModuleFondo = [NSString stringWithFormat:@"%@", [[NSUserDefaults standardUserDefaults] stringForKey:@"BLOCK_SAVINGS"]];
        if ([checkModuleFondo containsString:@"NO"] || isAdmin) {
            [menuItems addObject:@"Fondo de ahorro"];
            [menuItemsImage addObject:@"icono_Fondo_de_Ahorro"];
        }
        NSString *checkModuleNomina = [NSString stringWithFormat:@"%@", [[NSUserDefaults standardUserDefaults] stringForKey:@"BLOCK_PAYSHEET"]];
        if ([checkModuleNomina containsString:@"NO"]|| isAdmin) {
            [menuItems addObject:@"Comprobante de pago"];
            [menuItemsImage addObject:@"icono_Comprobante_de_pago"];
        }
        NSString *checkModuleCartasLaborales = [NSString stringWithFormat:@"%@", [[NSUserDefaults standardUserDefaults] stringForKey:@"BLOCK_CARTASCONFIG"]];
        if ([checkModuleCartasLaborales containsString:@"NO"]|| isAdmin) {
            [menuItems addObject:@"Cartas laborales"];
            [menuItemsImage addObject:@"icono_Cartas _laborales"];
        }
        NSString *checkModuleDenuncia = [NSString stringWithFormat:@"%@", [[NSUserDefaults standardUserDefaults] stringForKey:@"BLOCK_LINEA_DE_DENUNCIA"]];
        if ([checkModuleDenuncia containsString:@"NO"]|| isAdmin) {
            [menuItems addObject:@"Línea de denuncia"];
            [menuItemsImage addObject:@"icono_Línea_de _denuncia"];
        }
        
        NSString *checkModuleBeneficios = [NSString stringWithFormat:@"%@", [[NSUserDefaults standardUserDefaults] stringForKey:@"BLOCK_BENEFICIOS"]];
        if ([checkModuleBeneficios containsString:@"NO"]|| isAdmin) {
            [menuItems addObject:@"Beneficios"];
            [menuItemsImage addObject:@"icono_Beneficios"];
        }
        
        NSString *checkModuleVisionarios = [NSString stringWithFormat:@"%@", [[NSUserDefaults standardUserDefaults] stringForKey:@"BLOCK_VISIONARIOS"]];
        if ([checkModuleVisionarios containsString:@"NO"]|| isAdmin) {
            [menuItems addObject:@"Visionarios"];
            [menuItemsImage addObject:@"icono_Visionarios"];
        }
        
        NSString *checkModuleComunicados = [NSString stringWithFormat:@"%@", [[NSUserDefaults standardUserDefaults] stringForKey:@"BLOCK_COMUNICADOS"]];
        if ([checkModuleComunicados containsString:@"NO"]|| isAdmin) {
            [menuItems addObject:@"Comunicados"];
            [menuItemsImage addObject:@"icono_Comunicados"];
        }
        
        NSString *checkModuleGastosDeViaje = [NSString stringWithFormat:@"%@", [[NSUserDefaults standardUserDefaults] stringForKey:@"BLOCK_TRAVEL_EXPENSES"]];
        if ([checkModuleGastosDeViaje containsString:@"NO"]|| isAdmin) {
            [menuItems addObject:@"Gastos de viaje"];
            [menuItemsImage addObject:@"icono_Gastos_de_viaje"];
        }
        NSString *checkModuleVacaciones = [NSString stringWithFormat:@"%@", [[NSUserDefaults standardUserDefaults] stringForKey:@"BLOCK_HOLIDAYS"]];
        if ([checkModuleVacaciones containsString:@"NO"]|| isAdmin) {
            [menuItems addObject:@"Solicitud de vacaciones"];
            [menuItemsImage addObject:@"icono_Solicitud_de _vacaciones"];
        }
            
        NSString *checkModuleUniversidad = [NSString stringWithFormat:@"%@", [[NSUserDefaults standardUserDefaults] stringForKey:@"BLOCK_COLLAGE"]];
        if ([checkModuleUniversidad containsString:@"NO"]|| isAdmin) {
            [menuItems addObject:@"Universidad Coppel"];
            [menuItemsImage addObject:@"icono_Universidad"];
        }
        NSString *checkModuleIne = [NSString stringWithFormat:@"%@", [[NSUserDefaults standardUserDefaults] stringForKey:@"BLOCK_INE"]];
        if ([checkModuleIne containsString:@"NO"]) {
            [menuItems addObject:@"Ine"];
            [menuItemsImage addObject:@"iconIdentity"];
        }
        
        NSString *checkModule = [NSString stringWithFormat:@"%@", [[NSUserDefaults standardUserDefaults] stringForKey:@"BLOCK_STAYHOME"]];
        if ([checkModule isEqualToString:@"NO"]|| isAdmin) {
            [menuItems addObject:@"Videos"];
            [menuItemsImage addObject:@"icono_Videos"];
        }
        
        NSString *checkModuleCovid = [NSString stringWithFormat:@"%@", [[NSUserDefaults standardUserDefaults] stringForKey:@"BLOCK_COVID_SURVEY"]];
        if ([checkModuleCovid containsString:@"NO"]) {
            [menuItems addObject:@"COVID-19 GC"];
            [menuItemsImage addObject:@"icono_covid19"];
        }
        
        NSString *checkModuleQR = [NSString stringWithFormat:@"%@", [[NSUserDefaults standardUserDefaults] stringForKey:@"BLOCK_QR"]];
        if ([checkModuleQR containsString:@"NO"]) {
            //Agregar icono de QR a Menu
            [menuItems addObject:@"Lectura de QR"];
            [menuItemsImage addObject:@"icono_lectura_qr"];
        }
        
        NSString *checkModuleWheather = [NSString stringWithFormat:@"%@", [[NSUserDefaults standardUserDefaults] stringForKey:@"BLOCK_WHEATER"]];
        if ([checkModuleWheather containsString:@"NO"]|| isAdmin) {
            [menuItems addObject:@"Clima Organizacional"];
            [menuItemsImage addObject:@"icono_clima_organizacional"];
        }
        
        NSString *checkModuleCoCrea = [NSString stringWithFormat:@"%@", [[NSUserDefaults standardUserDefaults] stringForKey:@"BLOCK_COCREA"]];
        if ([checkModuleCoCrea containsString:@"NO"]|| isAdmin) {
            [menuItems addObject:@"CoCrea"];
            [menuItemsImage addObject:@"icono_cocrea"];
        }
        NSString *checkModuleBienestarDeeplink = [NSString stringWithFormat:@"%@", [[NSUserDefaults standardUserDefaults] stringForKey:@"BLOCK_BIENESTAR_INTEGRAL"]];
        if ([checkModuleBienestarDeeplink containsString:@"NO"]|| isAdmin) {
            [menuItems addObject:@"Bienestar Integral"];
            [menuItemsImage addObject:@"icono_bienestar_integral"];
        }
        NSString *checkModuleVacant = [NSString stringWithFormat:@"%@", [[NSUserDefaults standardUserDefaults] stringForKey:@"BLOCK_VACANT"]];
        if ([checkModuleVacant containsString:@"NO"]|| isAdmin) {
            [menuItems addObject:@"Oportunidades Internas"];
            [menuItemsImage addObject:@"icono_oportunidades_internas"];
        }
        NSString *checkModuleCalculator = [NSString stringWithFormat:@"%@", [[NSUserDefaults standardUserDefaults] stringForKey:@"BLOCK_CALCULATOR"]];
        if ([checkModuleCalculator containsString:@"NO"]|| isAdmin) {
            [menuItems addObject:@"Calculadora para el retiro"];
            [menuItemsImage addObject:@"icono_calculadora_retiro"];
        }
        NSString *checkModuleCelula = [NSString stringWithFormat:@"%@", [[NSUserDefaults standardUserDefaults] stringForKey:@"BLOCK_CELULA_ICON"]];
        if ([checkModuleCelula containsString:@"NO"]|| isAdmin) {
            [menuItems addObject:@"Célula"];
            [menuItemsImage addObject:@"icono_Celula"];
        }
        
        
    }
    
    [_navigationTable registerNib:[UINib nibWithNibName:@"MenuTableViewCell" bundle:[NSBundle mainBundle]] forCellReuseIdentifier:@"cell"];
    
    _navigationTable.delegate = self;
    _navigationTable.dataSource = self;
    _lblUserName.text = [NSString stringWithFormat:@"Hola, %@", [SimplePersistance GetUserInfo].nombre];
    _lblColaborador.text =  [NSString stringWithFormat:@"Colaborador: %d", [SimplePersistance GetUserInfo].cliente];
    [_lblVersion setText:[NSString stringWithFormat:@"%@ %@",@"Versión", [[[NSBundle mainBundle] infoDictionary] objectForKey:(NSString *)kCFBundleVersionKey]]];
}

- (void)didReceiveMemoryWarning {
    [super didReceiveMemoryWarning];
    // Dispose of any resources that can be recreated.
}

#pragma mark - View Will Appear

-(void)viewWillAppear:(BOOL)animated{
    [self setData];
    [_navigationTable reloadData];
}

#pragma mark - Table Delegate

-(NSInteger)numberOfSectionsInTableView:(UITableView *)tableView {
    return 1;
}

-(NSInteger)tableView:(UITableView *)tableView numberOfRowsInSection:(NSInteger)section {
    return menuItems.count;
}

-(CGFloat)tableView:(UITableView *)tableView heightForRowAtIndexPath:(NSIndexPath *)indexPath {
    return 65.0f;
}

-(UITableViewCell*)tableView:(UITableView *)tableView cellForRowAtIndexPath:(NSIndexPath *)indexPath {
    static NSString *cellIdentifier = @"cell";
    
    MenuTableViewCell *cell = [tableView dequeueReusableCellWithIdentifier:cellIdentifier];
    
    if(!cell) {
        cell = [[MenuTableViewCell alloc] initWithStyle:UITableViewCellStyleDefault reuseIdentifier:cellIdentifier];
    }
    if ([menuItems[indexPath.row] isEqualToString:@"Clima Organizacional"]) {
        NSString *iconNmame = [NSString stringWithFormat:@"%@", [[NSUserDefaults standardUserDefaults] stringForKey:@"TITLE_WHEATHER"]];
        if ([iconNmame isEqualToString:@""] || [iconNmame containsString:@"(null)"]) {
            iconNmame = @"Clima organizacional";
        }
        cell.lblTitle.text = iconNmame;
    } else if ([menuItems[indexPath.row] isEqualToString:@"CoCrea"]) {
        NSString *coCreaName = [NSString stringWithFormat:@"%@", [[NSUserDefaults standardUserDefaults] stringForKey:@"TITLE_COCREA"]];
        if ([coCreaName isEqualToString:@""] || [coCreaName containsString:@"(null)"]) {
            coCreaName = @"CoCrea";
        }
        cell.lblTitle.text = coCreaName;
    } else {
        cell.lblTitle.text = menuItems[indexPath.row];
    }
    
    [Styles setLabelMenuHamburgesa:cell.lblTitle];
    if (IS_IPHONE_5) {
        UIFont *font = cell.lblTitle.font;
        cell.lblTitle.font = [font fontWithSize:15];
    }
    cell.imageMenuCell.image = [UIImage imageNamed:[NSString stringWithFormat:@"%@", menuItemsImage[indexPath.row]]];
    cell.selectionStyle = UITableViewCellSelectionStyleNone;
    return cell;
}

-(void)tableView:(UITableView *)tableView didSelectRowAtIndexPath:(NSIndexPath *)indexPath {
    [tableView setUserInteractionEnabled:NO];
    NSNumber *timeNumber = [NSNumber numberWithInteger:[[NSUserDefaults standardUserDefaults] integerForKey:@"time"]];
   
    if([[ReachabilityManager sharedInstance] isReachable] && ([timeNumber intValue] >= 1)) {

        GeneralTimer *timer = [[GeneralTimer alloc] init];
        // TODO no se encontro que detona este metodo para la variable seccion
        [timer sendMetrics:seccion seconds:[NSString stringWithFormat:@"%@", timeNumber] access:@"1"];
    }
    if(indexPath.row == 0){
        SWRevealViewController *revealController = [self revealViewController];
        UINavigationController *navigationViewController = nil;
        DashboardViewController *contentView = [[DashboardViewController alloc]initWithNibName:@"DashboardViewController" bundle:[NSBundle mainBundle]];
        navigationViewController = [[UINavigationController alloc]initWithRootViewController:contentView];
        [navigationViewController setNavigationBarHidden:YES];
        contentView.checkFromMenu = YES;
        //NSLog(@"VIEWC %@", revealController.navigationController.viewControllers);
        [[SDImageCache sharedImageCache] clearMemory];
        [[SDImageCache sharedImageCache] clearDiskOnCompletion:nil];
        [revealController pushFrontViewController:navigationViewController animated:YES];
    } else {
        [SimplePersistance setBeneficiosDesdeMenu:true];
        if([menuItems[indexPath.row] isEqualToString:@"Fondo de ahorro"]){
            // Fondo de Ahorro
            NSString *checkModule = [NSString stringWithFormat:@"%@", [[NSUserDefaults standardUserDefaults] stringForKey:@"BLOCK_SAVINGS"]];
            if ([checkModule containsString:@"YES"]) {
                [self presentViewController:[Alerts alertForInactiveModule:1] animated:YES completion:nil];
            } else {
                SWRevealViewController *revealController = [self revealViewController];
                UINavigationController *navigationViewController = nil;
                LoansSavingFoundViewController *fond = [[LoansSavingFoundViewController alloc]initWithNibName:@"LoansSavingFoundViewController" bundle:[NSBundle mainBundle]];
                navigationViewController = [[UINavigationController alloc]initWithRootViewController:fond];
                [navigationViewController setNavigationBarHidden:YES];
                //NSLog(@"VIEWC %@", revealController.navigationController.viewControllers);
                [revealController pushFrontViewController:navigationViewController animated:YES];
            }
        }
        if([menuItems[indexPath.row] isEqualToString:@"Comprobante de pago"]) {
            // Comprobante Nómina
            NSString *checkModule = [NSString stringWithFormat:@"%@", [[NSUserDefaults standardUserDefaults] stringForKey:@"BLOCK_PAYSHEET"]];
            if ([checkModule containsString:@"YES"]) {
                [self presentViewController:[Alerts alertForInactiveModule:2] animated:YES completion:nil];
            } else {
                SWRevealViewController *revealController = [self revealViewController];
                UINavigationController *navigationViewController = nil;
                ComprobanteDeNominaMenuViewController *contentView = [[ComprobanteDeNominaMenuViewController alloc]initWithNibName:@"ComprobanteDeNominaMenuViewController" bundle:[NSBundle mainBundle]];
                navigationViewController = [[UINavigationController alloc]initWithRootViewController:contentView];
                [navigationViewController setNavigationBarHidden:YES];
                //NSLog(@"VIEWC %@", revealController.navigationController.viewControllers);
                [revealController pushFrontViewController:navigationViewController animated:YES];
            }
        }
        
        // Cartas Laborales
        if([menuItems[indexPath.row] isEqualToString:@"Cartas laborales"] || [menuItems[indexPath.row] isEqualToString:@"Cartas Laborales"]) {
            NSString *checkModule = [NSString stringWithFormat:@"%@", [[NSUserDefaults standardUserDefaults] stringForKey:@"BLOCK_CARTASCONFIG"]];
            if ([checkModule containsString:@"YES"]) {
                [self presentViewController:[Alerts alertForInactiveModule:3] animated:YES completion:nil];
            } else {
                SWRevealViewController *revealController = [self revealViewController];
                UINavigationController *navigationViewController = nil;
                EmploymentLettersMenuViewController *letter = [[EmploymentLettersMenuViewController alloc]initWithNibName:@"EmploymentLettersMenuViewController" bundle:[NSBundle mainBundle]];
                navigationViewController = [[UINavigationController alloc]initWithRootViewController:letter];
                [navigationViewController setNavigationBarHidden:YES];
                //NSLog(@"VIEWC %@", revealController.navigationController.viewControllers);
                [revealController pushFrontViewController:navigationViewController animated:YES];
            }
        }
        // Gafete Digital
        if([menuItems[indexPath.row] isEqualToString:@"Mi Gafete"] || [menuItems[indexPath.row] isEqualToString:@"Mi Gafete"]) {
            NSString *checkModule = [NSString stringWithFormat:@"%@", [[NSUserDefaults standardUserDefaults] stringForKey:@"BLOCK_BADGE"]];
            if ([checkModule containsString:@"YES"]) {
                [self presentViewController:[Alerts alertForInactiveModule:3] animated:YES completion:nil];
            } else {
                GafeteViewController *gafeteVC = [[GafeteViewController alloc] init];
                [gafeteVC configureForCompany];
               /* GeneralTimer *timer = [[GeneralTimer alloc] init];
                [timer sendVisits:@"28" access:@"0"]; */
                [self presentViewController:gafeteVC animated:YES completion:nil];
            }
        }
        // Beneficios
        if([menuItems[indexPath.row] isEqualToString:@"Beneficios"]){
            NSString *checkModule = [NSString stringWithFormat:@"%@", [[NSUserDefaults standardUserDefaults] stringForKey:@"BLOCK_BENEFICIOS"]];
            if ([checkModule containsString:@"YES"]) {
                [self presentViewController:[Alerts alertForInactiveModule:4] animated:YES completion:nil];
            } else {
                SWRevealViewController *revealController = [self revealViewController];
                UINavigationController *navigationViewController = nil;
                BenefitsMainViewController *contentView = [[BenefitsMainViewController alloc]initWithNibName:@"BenefitsMainViewController" bundle:[NSBundle mainBundle]];
                navigationViewController = [[UINavigationController alloc]initWithRootViewController:contentView];
                [navigationViewController setNavigationBarHidden:YES];
                //NSLog(@"VIEWC %@", revealController.navigationController.viewControllers);
                [revealController pushFrontViewController:navigationViewController animated:YES];
            }
        }
        //Visionarios Video
        if([menuItems[indexPath.row] isEqualToString:@"Visionarios"]) {
            NSString *checkModule = [NSString stringWithFormat:@"%@", [[NSUserDefaults standardUserDefaults] stringForKey:@"BLOCK_VISIONARIOS"]];
            if ([checkModule containsString:@"YES"]) {
                [self presentViewController:[Alerts alertForInactiveModule:7] animated:YES completion:nil];
            } else {
                SWRevealViewController *revealController = [self revealViewController];
                UINavigationController *navigationViewController = nil;
                UIStoryboard *main = [UIStoryboard storyboardWithName:@"Main" bundle:nil];
                UIViewController *vc = [main instantiateViewControllerWithIdentifier:@"visionaryController"];
                VisionaryViewController *visionario = (VisionaryViewController *) vc;
                visionario.accessOption = @"3";
                navigationViewController = [[UINavigationController alloc]initWithRootViewController:visionario];
                [revealController pushFrontViewController:navigationViewController animated:YES];
            }
        }
        //Visionarios Comunicados
        if([menuItems[indexPath.row] isEqualToString:@"Comunicados"]) {
            NSString *checkModule = [NSString stringWithFormat:@"%@", [[NSUserDefaults standardUserDefaults] stringForKey:@"BLOCK_COMUNICADOS"]];
            if ([checkModule containsString:@"YES"]) {
                [self presentViewController:[Alerts alertForInactiveModule:8] animated:YES completion:nil];
            } else {
                SWRevealViewController *revealController = [self revealViewController];
                UINavigationController *navigationViewController = nil;
                UIStoryboard *main = [UIStoryboard storyboardWithName:@"Main" bundle:nil];
                UIViewController *vc = [main instantiateViewControllerWithIdentifier:@"comunicationController"];
                NoticesViewController *comunicacion = (NoticesViewController *) vc;
                comunicacion.accessOption = @"3";
                navigationViewController = [[UINavigationController alloc] initWithRootViewController:comunicacion];
                [revealController pushFrontViewController:navigationViewController animated:YES];
            }
        }
        // Gastos de viaje
        if([menuItems[indexPath.row] isEqualToString:@"Gastos de viaje"]){
            NSString *checkModule = [NSString stringWithFormat:@"%@", [[NSUserDefaults standardUserDefaults] stringForKey:@"BLOCK_TRAVEL_EXPENSES"]];
            if ([checkModule containsString:@"YES"]) {
                [self presentViewController:[Alerts alertForInactiveModule:5] animated:YES completion:nil];
            } else {
                if ([self checkRecheability]) {
                    int manager = [SimplePersistance GetUserInfo].EsGte;
                    int substitute = [SimplePersistance GetUserInfo].EsSuplente;
                    if (manager == 1 || substitute == 1) {
                        hud = [[YBHud alloc] initWithHudType:DGActivityIndicatorAnimationTypeBallBeat andText:@"Cargando"];
                        [hud showInView:self.view animated:YES];
                        NSString *idUser = [NSString stringWithFormat:@"%d", [SimplePersistance GetUserInfo].cliente];
                        [self managerRequest:idUser option:@"2" workersName:nil centerNumber:nil statusCode:nil requestCode:nil];
                    } else {
                        SWRevealViewController *revealController = [self revealViewController];
                        UINavigationController *navigationViewController = nil;
                        RequestControlsViewController *contentView = [[RequestControlsViewController alloc]initWithNibName:@"RequestControlsViewController" bundle:[NSBundle mainBundle]];
                        navigationViewController = [[UINavigationController alloc]initWithRootViewController:contentView];
                        [navigationViewController setNavigationBarHidden:YES];
                        //NSLog(@"VIEWC %@", revealController.navigationController.viewControllers);
                        [revealController pushFrontViewController:navigationViewController animated:YES];
                    }
                }
            }
        }
        // Solicitud de Vacaciones
        if ([self checkRecheability]) {
            GeneralTimer *timer = [[GeneralTimer alloc] init];
            if([menuItems[indexPath.row] isEqualToString:@"Solicitud de vacaciones"]){
                NSString *checkModule = [NSString stringWithFormat:@"%@", [[NSUserDefaults standardUserDefaults] stringForKey:@"BLOCK_HOLIDAYS"]];
                if ([checkModule containsString:@"YES"]) {
                    [self presentViewController:[Alerts alertForInactiveModule:6] animated:YES completion:nil];
                } else {
                    // Espejo del bloque del Dashboard: se consulta getHolidayRoleForEmployee para refrescar
                    // rol e IDs (personId, assignmentId, legalEntityId, managerId) en NSUserDefaults antes
                    // de navegar. Sin esto, el flujo entrando por el menú lateral quedaba con IDs vacíos.
                    hud = [[YBHud alloc] initWithHudType:DGActivityIndicatorAnimationTypeBallBeat andText:@"Cargando"];
                    [hud showInView:self.view animated:YES];
                    NSString *numEmpleado = [NSString stringWithFormat:@"%d", [SimplePersistance GetUserInfo].cliente];
                    // Fail-closed: mientras no llegue la respuesta, "Dias adicionales" queda oculta.
                    [ManagerHolidaysWS setAdditionalDaysEnabled:NO];
                    [ManagerHolidaysWS getHolidayRoleForEmployee:numEmpleado successBlock:^(id data) {
                        dispatch_async(dispatch_get_main_queue(), ^{
                            [self->hud dismiss];
                            int isManager = 0;
                            int isSubstituto = 0;
                            @try {
                                NSDictionary *response = data[@"data"][@"response"];
                                isManager    = [ManagerHolidaysWS holidayResponse:response hasRole:@"LIDER"] ? 1 : 0;
                                isSubstituto = [ManagerHolidaysWS holidayResponse:response hasRole:@"SUPLENTE"] ? 1 : 0;
                                id personIdRaw            = response[@"personId"];
                                id assignmentIdRaw        = response[@"assignmentId"];
                                id legalEntityIdRaw       = response[@"legalEntityId"];
                                id managerNameRaw         = response[@"managerName"];
                                id managerIdRaw           = response[@"managerId"];
                                id personIdGerenteRaw     = response[@"personIdGerente"];
                                id assignmentIdGerenteRaw = response[@"assignmentIdGerente"];
                                NSString *personId            = (personIdRaw            && personIdRaw            != [NSNull null]) ? [NSString stringWithFormat:@"%@", personIdRaw]            : @"";
                                NSString *assignmentId        = (assignmentIdRaw        && assignmentIdRaw        != [NSNull null]) ? [NSString stringWithFormat:@"%@", assignmentIdRaw]        : @"";
                                NSString *legalEntityId       = (legalEntityIdRaw       && legalEntityIdRaw       != [NSNull null]) ? [NSString stringWithFormat:@"%@", legalEntityIdRaw]       : @"";
                                NSString *managerName         = (managerNameRaw         && managerNameRaw         != [NSNull null]) ? [NSString stringWithFormat:@"%@", managerNameRaw]         : @"";
                                NSString *employeeManagerId   = (managerIdRaw           && managerIdRaw           != [NSNull null]) ? [NSString stringWithFormat:@"%@", managerIdRaw]           : @"";
                                NSString *personIdGerente     = (personIdGerenteRaw     && personIdGerenteRaw     != [NSNull null]) ? [NSString stringWithFormat:@"%@", personIdGerenteRaw]     : @"";
                                NSString *assignmentIdGerente = (assignmentIdGerenteRaw && assignmentIdGerenteRaw != [NSNull null]) ? [NSString stringWithFormat:@"%@", assignmentIdGerenteRaw] : @"";
                                if (personId.length > 0)          [[NSUserDefaults standardUserDefaults] setObject:personId          forKey:@"HOLIDAYS_PERSON_ID"];
                                if (assignmentId.length > 0)      [[NSUserDefaults standardUserDefaults] setObject:assignmentId      forKey:@"HOLIDAYS_ASSIGNMENT_ID"];
                                if (legalEntityId.length > 0)     [[NSUserDefaults standardUserDefaults] setObject:legalEntityId     forKey:@"HOLIDAYS_LEGAL_ENTITY_ID"];
                                if (managerName.length > 0)       [[NSUserDefaults standardUserDefaults] setObject:managerName       forKey:@"HOLIDAYS_MANAGER_NAME"];
                                if (employeeManagerId.length > 0) [[NSUserDefaults standardUserDefaults] setObject:employeeManagerId forKey:@"HOLIDAYS_EMPLOYEE_MANAGER_ID"];
                                // Guarda ambos roles; por defecto entra como gerente y la suplencia se activa desde
                                // la opción "Acceder como suplente" (DashboardHolidayModuleViewController).
                                [ManagerHolidaysWS saveHolidayRoleWithManager:isManager substitute:isSubstituto personIdGerente:personIdGerente assignmentIdGerente:assignmentIdGerente];
                                // Bandera global "Dias adicionales" (funcionalidades.diasAdicionales): solo en memoria.
                                [ManagerHolidaysWS setAdditionalDaysEnabled:[ManagerHolidaysWS holidayResponseAdditionalDaysEnabled:response]];
                            } @catch (NSException *e) {
                                NSLog(@"[HolidayRole] Excepcion parseando respuesta: %@", e);
                            }
                            [Colaborador sharedInstance].EsGte      = isManager;
                            [Colaborador sharedInstance].EsSuplente = isSubstituto;
                            [[NSUserDefaults standardUserDefaults] synchronize];
                            [self navigateToHolidayFromMenuManager:isManager substitute:isSubstituto];
                        });
                    } errorBlock:^(id error) {
                        dispatch_async(dispatch_get_main_queue(), ^{
                            [self->hud dismiss];
                            NSLog(@"[HolidayRole] ERROR llamando al endpoint: %@", error);
                            [ManagerHolidaysWS setAdditionalDaysEnabled:NO];
                            int manager    = [SimplePersistance GetUserInfo].EsGte;
                            int substitute = [SimplePersistance GetUserInfo].EsSuplente;
                            [self navigateToHolidayFromMenuManager:manager substitute:substitute];
                        });
                    }];
                }
            } else if ([menuItems[indexPath.row] isEqualToString:@"Universidad Coppel"]) {
                //Universidad Coppel
                if ([self checkRecheability]) {
                    NSString *checkModule = [NSString stringWithFormat:@"%@", [[NSUserDefaults standardUserDefaults] stringForKey:@"BLOCK_COLLAGE"]];
                    if ([checkModule containsString:@"YES"]) {
                        [hud dismiss];
                        [self presentViewController:[Alerts alertForInactiveModule:10] animated:YES completion:nil];
                    } else {
                        [timer sendVisits:@"24" access:@"0"];
                        [self callUrlToken:@"url_universidad"];
                    }
                }
            } else if ([menuItems[indexPath.row] isEqualToString:@"Videos"]) {
                //Videos
                NSString *checkModule = [NSString stringWithFormat:@"%@", [[NSUserDefaults standardUserDefaults] stringForKey:@"BLOCK_STAYHOME"]];
                if ([checkModule containsString:@"YES"]) {
                    [self presentViewController:[Alerts alertForInactiveModule:12] animated:YES completion:nil];
                } else {
                    SWRevealViewController *revealController = [self revealViewController];
                    UINavigationController *navigationViewController = nil;
                    UIStoryboard *main = [UIStoryboard storyboardWithName:@"Main" bundle:nil];
                    UIViewController *vc = [main instantiateViewControllerWithIdentifier:@"stayHomeController"];
                    StayHomeViewController *visionario = (StayHomeViewController *) vc;
                    visionario.accessOption = @"3";
                    navigationViewController = [[UINavigationController alloc]initWithRootViewController:visionario];
                    [revealController pushFrontViewController:navigationViewController animated:YES];
                }
            } else if ([menuItems[indexPath.row] isEqualToString:@"COVID-19 GC"]) {
                //ENCUENTA COVID
                if ([self checkRecheability]) {
                    NSString *checkModule = [NSString stringWithFormat:@"%@", [[NSUserDefaults standardUserDefaults] stringForKey:@"BLOCK_MESSAGE_COVID_SURVEY"]];
                    if ([checkModule containsString:@"YES"]) {
                        [hud dismiss];
                        [self presentViewController:[Alerts alertForInactiveModule:15] animated:YES completion:nil];
                    } else {
                        [timer sendVisits:@"25" access:@"0"];
                        [self callUrlToken:@"url_cuestionario_covid"];
                    }
                }
            } else if([menuItems[indexPath.row] isEqualToString:@"Lectura de QR"]){
                //Lectura QR
                NSString *checkModule = [NSString stringWithFormat:@"%@", [[NSUserDefaults standardUserDefaults] stringForKey:@"BLOCK_QR"]];
                
                if ([checkModule containsString:@"YES"]) {
                    [self presentViewController:[Alerts alertForInactiveModule:11] animated:YES completion:nil];
                }else{
                    QRCodeReader *reader = [QRCodeReader readerWithMetadataObjectTypes:@[AVMetadataObjectTypeQRCode]];
                    QRCodeReaderViewController *vc = [QRCodeReaderViewController readerWithCancelButtonTitle:@"Cancel" codeReader:reader startScanningAtLoad:YES showSwitchCameraButton:YES showTorchButton:YES];
                    vc.modalPresentationStyle = UIModalPresentationFormSheet;
                    vc.delegate = self;
                    NSDictionary *jsonBodyDictUno = @{@"opcion" : [NSNumber numberWithInt:3], @"empleado" : [NSNumber numberWithInt:numeroEmpleado], @"id" : uuid, @"correo" : emailEmpleado};
                    [QRWSFacade qrReadingByEmployee:numeroEmpleado andParams:jsonBodyDictUno successBlock:^(id data){
                        int estadoUno = [[[[data objectForKey:@"data"] objectForKey:@"response"] objectForKey:@"iEstado"] intValue];
                        NSString *sMensaje = [[[data objectForKey:@"data"] objectForKey:@"response"] objectForKey:@"sMensaje"];
                        if(estadoUno == 1 || estadoUno == 0){
                            [self presentViewController:vc animated:YES completion:NULL];
                        }else{
                            [self presentViewController:[Alerts showNewAlertWithTitle:@"Alerta" andMessage:sMensaje titleButton:@"OK" setAcceptBlock:nil btnCancel:NO andSetCancel:nil errorCode:0 whitFontSize:13] animated:YES completion:nil];
                        }
                    } errorBlock:^(id error){
                        [self presentViewController:[Alerts showNewAlertWithTitle:@"Alerta" andMessage:@"Ocurrió un error inesperado" titleButton:@"Aceptar" setAcceptBlock:nil btnCancel:NO andSetCancel:nil errorCode:@"-13" whitFontSize:0] animated:YES completion:nil];
                    }];
                }
            } else if ([menuItems[indexPath.row] isEqualToString:@"Clima Organizacional"]) {
                //Clima organizacional
                if ([self checkRecheability]) {
                    [self callUrl:@"url_cima_organizacional"];
                }
            } else if ([menuItems[indexPath.row] isEqualToString:@"CoCrea"]) {
                if ([self checkRecheability]) {
                    [self callUrl:@"url_cocrea_app"];
                }
            } else if ([menuItems[indexPath.row] isEqualToString:@"Oportunidades Internas"]) {
                //Mis vacantes
                NSString *checkModule = [NSString stringWithFormat:@"%@", [[NSUserDefaults standardUserDefaults] stringForKey:@"BLOCK_VACANT"]];
                if ([checkModule containsString:@"YES"]) {
                    [self presentViewController:[Alerts alertForInactiveModule:14] animated:YES completion:nil];
                } else  {
                    [timer sendVisits:@"26" access:@"0"];
                    [self callUrl:@"url_vacantes_internas"];
                }
            } else if ([menuItems[indexPath.row] isEqualToString:@"Calculadora para el retiro"]) {
                //Calculadora
                SWRevealViewController *revealController = [self revealViewController];
                UINavigationController *navigationViewController = nil;
                WelcomeCalculatorViewController *calculatorModule = [[WelcomeCalculatorViewController alloc]initWithNibName:@"WelcomeCalculatorViewController" bundle:[NSBundle mainBundle]];
                navigationViewController = [[UINavigationController alloc]initWithRootViewController:calculatorModule];
                [navigationViewController setNavigationBarHidden:YES];
                //NSLog(@"VIEWC %@", revealController.navigationController.viewControllers);
                [revealController pushFrontViewController:navigationViewController animated:YES];
            } else if ([menuItems[indexPath.row] isEqualToString:@"Línea de denuncia"]) {
                //Linea de denuncia
                if ([self checkRecheability]) {
                    [self callUrl:@"url_linea_de_denuncia"];
                }
            } else if ([menuItems[indexPath.row] isEqualToString:@"Célula"]) {
                //Clima organizacional
                if ([self checkRecheability]) {
                    [timer sendVisits:@"27" access:@"0"];
                    [self callUrl:@"url_celula"];
                }
            } else if ([menuItems[indexPath.row] isEqualToString:@"Bienestar Integral"]) {
                NSURL *customAppURL = [NSURL URLWithString:@"bienestarcoppel://home"];
                NSURL *appStoreURL = [NSURL URLWithString:@"https://apps.apple.com/mx/app/bienestar-integral-coppel/id1588315991"];
                
                UIApplication *application = [UIApplication sharedApplication];
                
                if ([application canOpenURL:customAppURL]) {
                    [application openURL:customAppURL options:@{} completionHandler:^(BOOL success) {
                        if (!success) {
                            [application openURL:appStoreURL options:@{} completionHandler:nil];
                        }
                    }];
                } else {
                    [application openURL:appStoreURL options:@{} completionHandler:nil];
                }
            } else {
                printf("entra al else");
            }
        }
    }
    dispatch_after(dispatch_time(DISPATCH_TIME_NOW, (int64_t)(1.0 * NSEC_PER_SEC)), dispatch_get_main_queue(), ^{
        [tableView setUserInteractionEnabled:YES];
    });
}
-(void)callUrl:(NSString *)key
{
    NSDictionary *links = [[NSUserDefaults standardUserDefaults] dictionaryForKey:@"links_externos"];
    NSString *url = [links valueForKey:key];
    [[UIApplication sharedApplication] openURL:[NSURL URLWithString:url] options:@{} completionHandler:^(BOOL success) {}];
}
-(void)callUrlToken:(NSString *)key
{
    NSDictionary *links = [[NSUserDefaults standardUserDefaults] dictionaryForKey:@"links_externos"];
    /*NSString *url = [links valueForKey:key];
    NSString *token = [NSString stringWithFormat:@"%@", [SimplePersistance GetUserInfo].token];
    url = [NSString stringWithFormat:@"%@%@", url, token];*/
    [[UIApplication sharedApplication] openURL:[NSURL URLWithString:[links valueForKey:key]] options:@{} completionHandler:^(BOOL success) {}];
}
-(void)loadImage {
    UIImage* profileImg;
    NSString* urlString = [SimplePersistance GetUserInfo].photoUrl;
    NSURL *url = [NSURL URLWithString:urlString];
    BOOL imageInCache = [[SDImageCache sharedImageCache] diskImageDataExistsWithKey:urlString];
    
    if (imageInCache) {
        profileImg = [[SDImageCache sharedImageCache] imageFromCacheForKey:url.absoluteString ];
        [_btnImgProfile setImage:profileImg forState:UIControlStateNormal];
    } else {
        [manager downloadImageWithURL:url  completed:^(UIImage *image, NSData *data, NSError *error, BOOL finished) {
             if (image) {
                 NSLog(@"finish... loading image %@",urlString);
                 [[SDImageCache sharedImageCache] storeImage:image forKey:url.absoluteString completion:nil];
                 [_btnImgProfile setImage:image forState:UIControlStateNormal];
             } else {
                 NSLog(@"%@ : flowing-Url:- %@", error, urlString);
             }
        }];
    }
    return ;
}

#pragma mark - Get Image URL

-(void)getImageWithURLString:(NSString *)urlString{
    dispatch_async(dispatch_get_main_queue(), ^(void){
        NSData * data = [[NSData alloc] initWithContentsOfURL: [NSURL URLWithString:urlString]];
        if ( data != nil ){
            [_btnImgProfile setImage:[UIImage imageWithData:data] forState:UIControlStateNormal];
        }
    });
}

#pragma mark - Close session

- (IBAction)CloseUserSession:(id)sender {
    NSString *checkChat = [NSString stringWithFormat:@"%@", [[NSUserDefaults standardUserDefaults] stringForKey:@"chatActive"]];
    if ([checkChat isEqualToString:@"YES"]) {
        int fontSize = 0;
        if (IS_IPHONE_X || IS_IPHONE_6) {
            fontSize = 15;
        }
        [self presentViewController:[Alerts showNewAlertWithTitle:@"Alerta" andMessage:@"Tienes un chat activo en Mesa de Ayuda, finaliza la conversación para cerrar tú sesión." titleButton:@"Aceptar" setAcceptBlock:nil btnCancel:NO andSetCancel:nil errorCode:0 whitFontSize:fontSize] animated:YES completion:nil];
    } else {
        [self presentViewController:[Alerts alertToCloseSessionOrCancelHolidays:@"Cerrar sesión" andMessage:@"¿Estás seguro de que deseas salir?" setAcceptBlock:^{
            [self closeSession];
        } andSetCancel:nil itsCancelAction:NO] animated:YES completion:nil];
    }
}

-(void)closeSession {
    hud = [[YBHud alloc] initWithHudType:DGActivityIndicatorAnimationTypeBallBeat andText:@"Cargando"];
    [hud showInView:self.view animated:YES];
    NSString *idUser = [NSString stringWithFormat:@"%d", [SimplePersistance GetUserInfo].cliente];
    NSString *email = [NSString stringWithFormat:@"%@", [SimplePersistance GetUserInfo].email];
   
    [ProfileCoppelFacade profileInfoAndLogOut:idUser mail:email option:2 so_dispositivo:nil successBlock:^(id data) {
        //NSLog(@"%@", data);
        dispatch_after(dispatch_time(DISPATCH_TIME_NOW, (int64_t)(1.0 * NSEC_PER_SEC)), dispatch_get_main_queue(), ^{
            [self->hud dismiss];
            [self singOff];
        });
    } errorBlock:^(id error) {
        [self->hud dismiss];
        [self singOff];
    }];
}

#pragma mark - Sing Off

-(void)singOff {
    [[SampleMSALUtil sharedUtil] signOut];
    [[SDImageCache sharedImageCache] clearMemory];
    [[SDImageCache sharedImageCache] clearDiskOnCompletion:nil];
    RealmFacade *rlm = [RealmFacade sharedInstance];
    [rlm deleteAllSectionItems];
    [[NSUserDefaults standardUserDefaults] setBool:NO forKey:@"CHECK_POLL"];
    [[NSUserDefaults standardUserDefaults] synchronize];
    [SimplePersistance resetColaborador];
    
    DeskChatViewController *action = [[DeskChatViewController alloc] init];
    [action resetIdentity];
    
    SWRevealViewController *revealController = [self revealViewController];
    UINavigationController *navigationViewController = nil;
    LoginViewController *contentView = [[LoginViewController alloc]initWithNibName:@"LoginViewController" bundle:[NSBundle mainBundle]];
    navigationViewController = [[UINavigationController alloc]initWithRootViewController:contentView];
    [navigationViewController setNavigationBarHidden:YES];
    
    [revealController pushFrontViewController:navigationViewController animated:YES];
}

- (void)goToProfileOptions:(UITapGestureRecognizer *) sender {
    if (![getStuff checkSectionValidation:@"Perfil"]) {
        NSString *checkModule = [NSString stringWithFormat:@"%@", [[NSUserDefaults standardUserDefaults] stringForKey:@"BLOCK_PROFILE"]];
        if ([checkModule containsString:@"YES"]) {
            [self presentViewController:[Alerts alertForInactiveModule:0] animated:YES completion:nil];
        } else {
            if(![SimplePersistance GetAppConfig].profileEnabled) {
                SWRevealViewController *revealController = [self revealViewController];
                UINavigationController *navigationViewController = nil;
                
                ProfileOptionsViewController *profileOptionsViewController = [[ProfileOptionsViewController alloc]initWithNibName:@"ProfileOptionsViewController" bundle:[NSBundle mainBundle]];
                navigationViewController = [[UINavigationController alloc]initWithRootViewController:profileOptionsViewController];
                [navigationViewController setNavigationBarHidden:YES];
                //NSLog(@"VIEWC %@", revealController.navigationController.viewControllers);
                [revealController pushFrontViewController:navigationViewController animated:YES];
            }
        }
    } else {
    }
}

- (void)handleSingleTap:(UITapGestureRecognizer *) sender {
    HandleTouchView *handle = [[HandleTouchView alloc]init];
    [handle setKeyboardActionBlock:^{
        [self presentViewController:[Alerts alertToCloseSessionOrCancelHolidays:@"Cerrar sesión" andMessage:@"¿Estás seguro de que deseas salir?" setAcceptBlock:^{
               [self closeSession];
           } andSetCancel:nil itsCancelAction:false] animated:YES completion:nil];
    }];
    [handle handleSingleTap:sender];
}

-(void)managerRequest:(NSString *)employeNumber option:(NSString *)optionNumber workersName:(NSString *)workersName centerNumber:(NSString *)centerNumber statusCode:(NSString *)statusCode requestCode:(NSString *)requestCode {
    [ManagerRequestWSFacade managerRequests:employeNumber option:optionNumber workersName:workersName centerNumber:centerNumber statusCode:statusCode requestCode:requestCode successBlock:^(id data) {
        //NSLog(@"%@", data);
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
                }
            } btnCancel:NO andSetCancel:nil errorCode:errorCode whitFontSize:0] animated:YES completion:nil];
        } else {
            NSMutableArray *result = [[data objectForKey:@"data"] objectForKey:@"response"];
            int code = [[result valueForKey:@"clv_estatus"] intValue];
            [hud dismiss];
            if (code == 1) {
                SWRevealViewController *revealController = [self revealViewController];
                UINavigationController *navigationViewController = nil;
                GastosDeViajeViewController *contentView = [[GastosDeViajeViewController alloc]initWithNibName:@"GastosDeViajeViewController" bundle:[NSBundle mainBundle]];
                navigationViewController = [[UINavigationController alloc]initWithRootViewController:contentView];
                [navigationViewController setNavigationBarHidden:YES];
                //NSLog(@"VIEWC %@", revealController.navigationController.viewControllers);
                [revealController pushFrontViewController:navigationViewController animated:YES];
            } else {
                SWRevealViewController *revealController = [self revealViewController];
                UINavigationController *navigationViewController = nil;
                RequestControlsViewController *contentView = [[RequestControlsViewController alloc]initWithNibName:@"RequestControlsViewController" bundle:[NSBundle mainBundle]];
                navigationViewController = [[UINavigationController alloc]initWithRootViewController:contentView];
                [navigationViewController setNavigationBarHidden:YES];
                //NSLog(@"VIEWC %@", revealController.navigationController.viewControllers);
                [revealController pushFrontViewController:navigationViewController animated:YES];
            }
        }
    } errorBlock:^(id error) {
        [hud dismiss];
        [self presentViewController:[Alerts showNewAlertWithTitle:@"Alerta" andMessage:@"Servicio no disponible en este momento, intente más tarde" titleButton:@"Aceptar" setAcceptBlock:nil btnCancel:NO andSetCancel:nil errorCode:0 whitFontSize:0] animated:YES completion:nil];
    }];
}

-(void)workerHoliday:(NSString *)employeNumber option:(NSString *)optionNumber folio:(NSString *)folioID managerNumber:(NSString *)managerNumber substituteNumber:(NSString *)substituteNumber replacementNumber:(NSString *)replacementNumber dates:(NSMutableDictionary*)dates {
    [WorkerHolidayWS workerHoliday:employeNumber option:optionNumber folio:folioID managerNumber:managerNumber substituteNumber:substituteNumber replacementNumber:replacementNumber dates:dates successBlock:^(id data) {
        //NSLog(@"%@", data);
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
                }
            } btnCancel:NO andSetCancel:nil errorCode:errorCode whitFontSize:0] animated:YES completion:nil];
        } else {
            [hud dismiss];
            NSMutableArray *result = [[data objectForKey:@"data"] objectForKey:@"response"];
            int gerente = [[result valueForKey:@"gerente"] intValue];
            int suplente = [[result valueForKey:@"suplente"] intValue];
            if ((gerente == 1 || suplente == 1)) {
                SWRevealViewController *revealController = [self revealViewController];
                UINavigationController *navigationViewController = nil;
                DashboardHolidayModuleViewController *holidayOptions = [[DashboardHolidayModuleViewController alloc]initWithNibName:@"DashboardHolidayModuleViewController" bundle:[NSBundle mainBundle]];
                navigationViewController = [[UINavigationController alloc]initWithRootViewController:holidayOptions];
                [navigationViewController setNavigationBarHidden:YES];
                //NSLog(@"VIEWC %@", revealController.navigationController.viewControllers);
                [revealController pushFrontViewController:navigationViewController animated:YES];
            } else {
                SWRevealViewController *revealController = [self revealViewController];
                UINavigationController *navigationViewController = nil;
                WorkerHolidayDashboardViewController *holidayModule = [[WorkerHolidayDashboardViewController alloc]initWithNibName:@"WorkerHolidayDashboardViewController" bundle:[NSBundle mainBundle]];
                navigationViewController = [[UINavigationController alloc]initWithRootViewController:holidayModule];
                [navigationViewController setNavigationBarHidden:YES];
                //NSLog(@"VIEWC %@", revealController.navigationController.viewControllers);
                [revealController pushFrontViewController:navigationViewController animated:YES];
                
            }
        }
    } errorBlock:^(id error) {
        [hud dismiss];
        [self presentViewController:[Alerts showNewAlertWithTitle:@"Alerta" andMessage:@"Servicio no disponible en este momento, intente más tarde" titleButton:@"Aceptar" setAcceptBlock:nil btnCancel:NO andSetCancel:nil errorCode:0 whitFontSize:0] animated:YES completion:nil];
    }];
}

-(void)collageOptions:(NSString *)employeNumber option:(NSString *)optionNumber {
    [DashboardWSFacade collageService:employeNumber option:optionNumber successBlock:^(id data) {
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
                }
            } btnCancel:NO andSetCancel:nil errorCode:errorCode whitFontSize:0] animated:YES completion:nil];
        } else {
            [hud dismiss];
            UserVO *oldUserData = [SimplePersistance GetUserInfo];
            NSString *clv = [NSString stringWithFormat:@"%@", [[[data objectForKey:@"data"] objectForKey:@"response"][0] objectForKey:@"clv_urlservicio"]];
            NSString *token = [NSString stringWithFormat:@"%@", [SimplePersistance GetUserInfo].token_bass];
            clv = [NSString stringWithFormat:@"%@%@", clv, token];
            //[[UIApplication sharedApplication] openURL:[NSURL URLWithString:clv] options:@{} completionHandler:^(BOOL success) {}];
        }
    } errorBlock:^(id error) {
        [hud dismiss];
        [self presentViewController:[Alerts showNewAlertWithTitle:@"Alerta" andMessage:@"Servicio no disponible en este momento, intente más tarde" titleButton:@"Aceptar" setAcceptBlock:nil btnCancel:NO andSetCancel:nil errorCode:nil whitFontSize:0] animated:YES completion:nil];
    }];
}


#pragma mark Vacants Service.
//LLAMADO AL SERVICIO DE Vacantes

-(void)requestVacantsService:(NSString *)employeNumber option:(NSString *)optionNumber {
    
  [DashboardWSFacade vacantsServices:employeNumber option:optionNumber successBlock:^(id data) {
    BaseWSResponseVO *responseData = [Parser tryParseData:[data objectForKey:@"meta"] toObjectOfClass:[BaseWSResponseVO class]];
    if ([responseData.status isEqualToString:@"ERROR"]) {
      // ERROR
      NSMutableArray *result = [[data objectForKey:@"data"] objectForKey:@"response"];
      NSString *errorCode = [NSString stringWithFormat:@"%@", [result valueForKey:@"errorCode"]];
      [hud dismiss];
      [self presentViewController:[Alerts showNewAlertWithTitle:@"Alerta" andMessage:@"Servicio no disponible en este momento, intente más tarde" titleButton:@"Aceptar" setAcceptBlock:^{
        if ([errorCode isEqualToString:@"-6"]) {
          LogOutHelper *navigation = [[LogOutHelper alloc] init];
          [navigation logOutNavigation:self.navigationController];
        }
      } btnCancel:NO andSetCancel:nil errorCode:errorCode whitFontSize:0] animated:YES completion:nil];
    }else{
        [hud dismiss];
        NSString *clv = [NSString stringWithFormat:@"%@", [[[data objectForKey:@"data"] objectForKey:@"response"][0] objectForKey:@"clv_urlservicio"]];
        [[UIApplication sharedApplication] openURL:[NSURL URLWithString:clv] options:@{} completionHandler:^(BOOL success) {}];
    }
  } errorBlock:^(id error) {
     [hud dismiss];
     [self presentViewController:[Alerts showNewAlertWithTitle:@"Alerta" andMessage:@"Servicio no disponible en este momento, intente más tarde" titleButton:@"Aceptar" setAcceptBlock:nil btnCancel:NO andSetCancel:nil errorCode:nil whitFontSize:0] animated:YES completion:nil];
  }];
}

-(BOOL)checkRecheability {
    //SE REVISA CONEXIÓN A INTERNET
    if(![[ReachabilityManager sharedInstance] isReachable]){
         [self presentViewController:[Alerts showNewAlertWithTitle:@"Alerta" andMessage:@"Servicio no disponible en este momento, intente más tarde." titleButton:@"Aceptar" setAcceptBlock:nil btnCancel:NO andSetCancel:nil errorCode:@"-13" whitFontSize:0] animated:YES completion:nil];
        return NO;
    } else {
        return YES;
    }
}

-(void)cocreaServices {
    [DashboardWSFacade cocreaService:^(id data) {
        BaseWSResponseVO *responseData = [Parser tryParseData:[data objectForKey:@"meta"] toObjectOfClass:[BaseWSResponseVO class]];
        if([responseData.status isEqualToString:@"ERROR"]){
            // ERROR
            BaseWSResponseVO *errorResponse = [Parser tryParseData:[[data objectForKey:@"data"] objectForKey:@"response"] toObjectOfClass:[BaseWSResponseVO class]];
            NSMutableArray *result = [[data objectForKey:@"data"] objectForKey:@"response"];
            NSString *errorCode = [NSString stringWithFormat:@"%@", [result valueForKey:@"errorCode"]];
            NSString *messageError = [NSString stringWithFormat:@"%@", [result valueForKey:@"userMessage"]];
            if ([errorCode isEqualToString:@"-10"]) {
                [hud dismiss];
                [self presentViewController:[Alerts showNewAlertWithTitle:@"Atención" andMessage:errorResponse.userMessage titleButton:@"Aceptar" setAcceptBlock:nil btnCancel:NO andSetCancel:nil errorCode:errorCode whitFontSize:14] animated:YES completion:nil];
            } else if ([errorCode isEqualToString:@"-11"]) {
                [hud dismiss];
                [self presentViewController:[Alerts showNewAlertWithTitle:@"Atención" andMessage:messageError titleButton:@"Aceptar" setAcceptBlock:nil btnCancel:NO andSetCancel:nil errorCode:errorCode whitFontSize:14] animated:YES completion:nil];
            } else {
                [hud dismiss];
                [self presentViewController:[Alerts showNewAlertWithTitle:@"Atención" andMessage:@"Servicio no disponible en este momento, intente más tarde" titleButton:@"Aceptar" setAcceptBlock:nil btnCancel:NO andSetCancel:nil errorCode:nil whitFontSize:14] animated:YES completion:nil];
            }
        } else {
            [hud dismiss];
            NSString *auth = [NSString stringWithFormat:@"%@", [[[data objectForKey:@"data"] objectForKey:@"response"] objectForKey:@"authCode"]];
            NSString *customURL = [NSString stringWithFormat:@"com.coppel.cocreawer://%@", auth];
            NSURL *url = [NSURL URLWithString:customURL];
            [[UIApplication sharedApplication] openURL:url options:@{} completionHandler:^(BOOL success) {
                if (success) {
                    //NSLog(@"Opened url");
                } else {
                    NSString *idUser = [NSString stringWithFormat:@"%d", [SimplePersistance GetUserInfo].cliente];
                    [self cocreaURLServices:idUser option:@"55"];
                }
            }];
        }
    } errorBlock:^(id data) {
        [hud dismissAnimated:YES];
        [self presentViewController:[Alerts showNewAlertWithTitle:@"Atención" andMessage:@"Servicio no disponible en este momento, intente más tarde." titleButton:@"Aceptar" setAcceptBlock:nil btnCancel:NO andSetCancel:nil errorCode:nil whitFontSize:14] animated:YES completion:nil];
    }];
}


//LLAMADA AL SERVICIO DE URL COCREA

-(void)cocreaURLServices:(NSString *)employeNumber option:(NSString *)optionNumber {
    [DashboardWSFacade cocreaURLServices:employeNumber option:optionNumber successBlock:^(id data) {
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
                }
            } btnCancel:NO andSetCancel:nil errorCode:errorCode whitFontSize:0] animated:YES completion:nil];
        } else {
            [hud dismiss];
            NSMutableArray *checkEmpty = [[data objectForKey:@"data"] objectForKey:@"response"];
            if (checkEmpty.count > 0) {
                NSString *clv = [NSString stringWithFormat:@"%@", [[[data objectForKey:@"data"] objectForKey:@"response"][0] objectForKey:@"clv_urlservicio"]];
                NSURL *url2 = [NSURL URLWithString:clv];
                [[UIApplication sharedApplication] openURL:url2 options:@{} completionHandler:^(BOOL success) {}];
            }
            
        }
    } errorBlock:^(id error) {
        [hud dismiss];
        [self presentViewController:[Alerts showNewAlertWithTitle:@"Alerta" andMessage:@"Servicio no disponible en este momento, intente más tarde" titleButton:@"Aceptar" setAcceptBlock:nil btnCancel:NO andSetCancel:nil errorCode:0 whitFontSize:0] animated:YES completion:nil];
    }];
}

- (void)navigateToHolidayFromMenuManager:(int)manager substitute:(int)substitute {
    SWRevealViewController *revealController = [self revealViewController];
    UINavigationController *navigationViewController = nil;
    if (manager == 1 || substitute == 1) {
        DashboardHolidayModuleViewController *holidayOptions = [[DashboardHolidayModuleViewController alloc] initWithNibName:@"DashboardHolidayModuleViewController" bundle:[NSBundle mainBundle]];
        navigationViewController = [[UINavigationController alloc] initWithRootViewController:holidayOptions];
    } else {
        WorkerHolidayDashboardViewController *holidayModule = [[WorkerHolidayDashboardViewController alloc] initWithNibName:@"WorkerHolidayDashboardViewController" bundle:[NSBundle mainBundle]];
        navigationViewController = [[UINavigationController alloc] initWithRootViewController:holidayModule];
    }
    [navigationViewController setNavigationBarHidden:YES];
    [revealController pushFrontViewController:navigationViewController animated:YES];
}

@end
