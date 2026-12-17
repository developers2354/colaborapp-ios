//
//  LoginViewController.m
//  KokoTemplate
//
//  Created by Erick on 27/11/17.
//  Copyright © 2017 Kokonut. All rights reserved.
//

#import "LoginViewController.h"
#import "TopicsHandler.h"
#import "ProfileCoppelFacade.h"
#import "ProfileVO.h"
#import <FirebaseAnalytics/FIRAnalytics.h>
#import <MSAL/MSAL.h>
#import "SampleMSALUtil.h"
#import "KokoTemplate-Swift.h"
#import <LocalAuthentication/LocalAuthentication.h>

@interface LoginViewController () {
    YBHud *hud;
}

@property(weak, nonatomic, readwrite) IBOutlet UIButton *loginButton;
@property (nonatomic, strong) AppDelegate *app;
@property (weak, nonatomic) IBOutlet UILabel *lblWellcome;
@property (weak, nonatomic) IBOutlet UILabel *lblMessage;

@end

@implementation LoginViewController

- (void)viewDidLoad {
    [super viewDidLoad];
    // Do any additional setup after loading the view from its nib.

    UIGestureRecognizer *tapper;
    tapper = [[UITapGestureRecognizer alloc]
              initWithTarget:self action:@selector(handleSingleTap:)];
    tapper.cancelsTouchesInView = NO;
    [self.view addGestureRecognizer:tapper];
    self.icono_gafeteV2.userInteractionEnabled = YES;
    self.gafeteTapper = [[UITapGestureRecognizer alloc] initWithTarget:self action:@selector(abrirGafeteAccion:)];
    [self.icono_gafeteV2 addGestureRecognizer:self.gafeteTapper];
    
    [self setStyles];
    [FIRAnalytics setUserPropertyString:@"signup" forName:@"login_on"];
    [self setData];
    /*
    int empresa = [SimplePersistance GetUserInfo].empresa;
    [ConfigManager shared].userCompanyID = [NSNumber numberWithInteger:empresa];
    [GafetePreloadService preloadGafeteImages];
     */
    if (self.iniciarDesactivado) {
            self.loginButton.enabled = NO;
            self.loginButton.alpha = 0.5;
        }
    
    self.icono_gafeteV2.hidden = YES;
    self.mensajeOffline.hidden = YES;
}
- (void)bloquearBoton:()sender {
    self.loginButton.enabled = NO;
    self.mensajeOffline.hidden = NO;
}

- (void)abrirGafeteAccion:(UITapGestureRecognizer *)sender {
    NSLog(@"Se presionó el icono del gafete");
    
    LAContext *context = [[LAContext alloc] init];
        NSError *error = nil;
        NSString *reason = @"Autentícate para ver tu gafete";

        if ([context canEvaluatePolicy:LAPolicyDeviceOwnerAuthenticationWithBiometrics error:&error]) {
            
            [context evaluatePolicy:LAPolicyDeviceOwnerAuthenticationWithBiometrics
                    localizedReason:reason
                              reply:^(BOOL success, NSError * _Nullable error) {
                
                dispatch_async(dispatch_get_main_queue(), ^{
                    if (success) {
                        // --- ÉXITO: Abrimos el gafete ---
                        GafeteViewController *gafeteVC = [[GafeteViewController alloc] init];
                        [gafeteVC configureDefault];
                        [self presentViewController:gafeteVC animated:YES completion:nil];
                    } else {
                        // --- FALLO: El usuario canceló o no reconoció el rostro ---
                        NSLog(@"Fallo en la autenticación: %@", error.localizedDescription);
                    }
                });
            }];
            
        } else {
            NSLog(@"Biometría no disponible: %@", error.localizedDescription);
            [self presentViewController:[Alerts showNewAlertWithTitle:@"Atención" andMessage:@"Por favor registras Face ID en su dispositivo" titleButton:@"Aceptar" setAcceptBlock:nil btnCancel:NO andSetCancel:nil errorCode:nil whitFontSize:14] animated:YES completion:nil];
        }
}
-(void)setStyles{
    [_lblWellcome setFont:[Fonts poppins_SemiBold:36.0f]];
    [_lblMessage setFont:[Fonts poppins_Regular:12.0f]];
}
-(void) viewDidAppear:(BOOL)animated{
    [super viewDidAppear:animated];
   
    UserSingleton *user = [UserSingleton sharedInstance];
    if(user.mainMustOpenLogin){
        user.mainMustOpenLogin = NO;
    }
}

-(void)viewWillAppear:(BOOL)animated {
    _app = (AppDelegate*)[[UIApplication sharedApplication] delegate];
    _app.delegateForNavigation = self;
    self.revealViewController.panGestureRecognizer.enabled = NO;
}

-(void)viewWillDisappear:(BOOL)animated {
    _app.delegateForNavigation = nil;
}

-(void)setData{
    hud = [[YBHud alloc] initWithHudType:DGActivityIndicatorAnimationTypeBallBeat andText:@"Cargando"];
    _vmUser = [[UserVM alloc] initWithModel:[[UserVO alloc] init]];
}

#pragma mark - Set Text
- (void)didReceiveMemoryWarning {
    [super didReceiveMemoryWarning];
    // Dispose of any resources that can be recreated.
}

#pragma mark - view did layout sub views

-(void)viewDidLayoutSubviews{
    // Metodo necesario para acomodar algunas cosas
    [super viewDidLayoutSubviews];
    self.loginButton.layer.shadowColor= [[UIColor blackColor] CGColor];
    self.loginButton.layer.shadowRadius = 2.0;
    self.loginButton.layer.shadowOpacity= 0.5;
    self.loginButton.layer.shadowOffset = CGSizeMake(0.0, 1.0); // Desplazamiento de
}

#pragma mark - IBAction
//ACCIONES DE BOTONES
- (IBAction)loginAction:(id)sender {
    [self validarStatusApp];
}

-(void)callMicroSoft{
    [hud setText:@"Iniciando Sesion"];
    [hud showInView:self.view animated:YES];
    MSALAccount* ac = [[SampleMSALUtil sharedUtil] currentAccount:nil];
    if ( ac)
    {
        [[SampleMSALUtil sharedUtil] acquireTokenSilentForCurrentAccount:^(NSString *token, NSError *error)
         {
            if (error)
            {
                [self->hud dismiss];
                // Don't bother showing an error if the user cancels the sign in flow.
                if (!([error.domain isEqualToString:MSALErrorDomain] && error.code == MSALErrorUserCanceled))
                {
                    [self showDialogForError:error];
                }
                return;
            }
            dispatch_async(dispatch_get_main_queue(), ^{
                [SimplePersistance setToken:token];
                [self callLoginService:token email:@"" numEmp:@"0"];
            });
            
            //NSLog(@"ADD-Token  %@",token);
            //[self callLoginService:token email:account.username numEmp:@"98450221"];
        }];
        // NSString* token = _vmUser.model.token;
        //[self callLoginService:token email:@"" numEmp:@"0"];

    }else{
       
        [[SampleMSALUtil sharedUtil] signInAccountWithParentController:self completion:^(MSALAccount *account, NSString *token, NSError *error)
         {
            if (error)
            {
                [self->hud dismiss];
                // Don't bother showing an error if the user cancels the sign in flow.
                if (!([error.domain isEqualToString:MSALErrorDomain] && error.code == MSALErrorUserCanceled))
                {
                    [self showDialogForError:error];
                }
                return;
            }
            dispatch_async(dispatch_get_main_queue(), ^{
                [SimplePersistance setToken:token];
                [self callLoginService:token email:@"" numEmp:@"0"];
            });
        }];
    }
}

-(void) validarStatusApp{
    NSDictionary* configuracion = [[NSUserDefaults standardUserDefaults]  dictionaryForKey:@"configuracion_general"];
    ///NSString *appIsActive = configuracion[@"Mantenimiento"][@"app"];
    BOOL appIsActive = [configuracion[@"Mantenimiento"][@"app_ios"]  boolValue];
    if(appIsActive){
        [self mensjaeAppMantenimiento];
    }else{
        NSDictionary *app_version = configuracion[@"AppVersion_Ios"];
        NSString *min = app_version[@"min"];
        NSString *max = app_version[@"max"];
        NSString *propia =  [[[NSBundle mainBundle] infoDictionary] objectForKey:@"CFBundleShortVersionString"];
        NSComparisonResult resultMin = [propia compare:min options:NSNumericSearch];
        NSComparisonResult resultMax = [propia compare:max options:NSNumericSearch];
        if(resultMin == NSOrderedAscending){
            [self mensjaeActualizar:NO];
        }else if(resultMax == NSOrderedAscending){
            NSLog(@"Se tiene la version minima, hay una actualizacion disponible");
            [self mensjaeActualizar:YES];
        }else{
            NSLog(@"Se tiene la actual");
            [self callMicroSoft];
        }
    }
}

-(void) mensjaeAppMantenimiento {
    NSDictionary* configuracion = [[NSUserDefaults standardUserDefaults]  dictionaryForKey:@"configuracion_general"];
    NSString* mensaje = configuracion[@"Mensajes"][@"Mantenimiento"][@"app"];
    UIAlertController *alertController = [UIAlertController alertControllerWithTitle:@"Aviso" message:mensaje preferredStyle:UIAlertControllerStyleAlert];

    // Crea acciones (botones) para la alerta
    UIAlertAction *Aceptar = [UIAlertAction actionWithTitle:@"Aceptar" style:UIAlertActionStyleDefault handler:^(UIAlertAction * _Nonnull action) {
        // Código a ejecutar cuando se selecciona la Opción 1
        //NSLog(@"Opción 1 seleccionada");
    }];
    // Agrega las acciones a la alerta
    [alertController addAction:Aceptar];
    // Presenta la alerta en la vista actual
    [self presentViewController:alertController animated:YES completion:nil];
}

-(void) mensjaeActualizar:(BOOL)continuarEnable {
    // Crea una instancia de UIAlertController
    
    NSDictionary* configuracion = [[NSUserDefaults standardUserDefaults]  dictionaryForKey:@"configuracion_general"];
    NSString* mensaje = configuracion[@"Mensajes"][@"Mantenimiento"][@"version"];
    NSString *appVersion =  [[[NSBundle mainBundle] infoDictionary] objectForKey:@"CFBundleShortVersionString"];
    NSString *updatedString = [mensaje stringByReplacingOccurrencesOfString:@"#" withString:appVersion];
    UIAlertController *alertController = [UIAlertController alertControllerWithTitle:@"Colaborapp desactualizada" message:updatedString preferredStyle:UIAlertControllerStyleAlert];

    // Crea acciones (botones) para la alerta
    UIAlertAction *Salir = [UIAlertAction actionWithTitle:@"Cancelar" style:UIAlertActionStyleDefault handler:^(UIAlertAction * _Nonnull action) {
        // Código a ejecutar cuando se selecciona la Opción 1
        //NSLog(@"Opción 1 seleccionada");
    }];

    UIAlertAction *actualizar = [UIAlertAction actionWithTitle:@"Actualizar" style:UIAlertActionStyleDefault handler:^(UIAlertAction * _Nonnull action) {
        // Código a ejecutar cuando se selecciona la Opción 2
        //NSLog(@"Opción 2 seleccionada");
        NSString* appLink =configuracion[@"app_links"][@"ios"];
        NSURL *url = [NSURL URLWithString:appLink];

        if ([[UIApplication sharedApplication] canOpenURL:url]) {
            [[UIApplication sharedApplication] openURL:url options:@{} completionHandler:nil];
        } else {
            //NSLog(@"No se puede abrir el URL");
        }
        //[self validateToken];
    }];

    UIAlertAction *continuar = [UIAlertAction actionWithTitle:@"Continuar" style:UIAlertActionStyleDefault handler:^(UIAlertAction * _Nonnull action) {
        // Código a ejecutar cuando se selecciona la Opción 3
        //NSLog(@"Opción 3 seleccionada");
        [self callMicroSoft];
    }];

    // Agrega las acciones a la alerta
    [alertController addAction:Salir];
    [alertController addAction:actualizar];
    if(continuarEnable){
        [alertController addAction:continuar];
    }
   

    // Presenta la alerta en la vista actual
    [self presentViewController:alertController animated:YES completion:nil];
}

//Accion para desaparecer el teclado al tocar la pantalla
- (void)handleSingleTap:(UITapGestureRecognizer *) sender {
    [self.view endEditing:YES];
    NSLog(@"Toque toque");
}

#pragma mark - Login Actions

// GRAPH ERROR SHOW
-(void)showDialogForError:(NSError *)error
    {
        (void)error;
        // Launching this UIAlert can cause problems if it happens right around the same time some other
        // UI is trying to launch, and for now is disabled.
        __block UIAlertController *alert =
        [UIAlertController alertControllerWithTitle:error.localizedDescription
                                            message:error.localizedFailureReason
                                     preferredStyle:UIAlertControllerStyleAlert];
        
        [alert addAction:[UIAlertAction actionWithTitle:@"OK"
                                                  style:UIAlertActionStyleDefault
                                                handler:nil]];
        
        [self presentViewController:alert
                           animated:YES
                         completion:nil];
        
        //NSLog(@"App error: %@", error);
        
}

//LLAMADO AL SERVICIO DE LOGIN
-(void) callLoginService:(NSString *)token email:(NSString *)email numEmp:(NSString *)numEmp {
    //[hud showInView:self.view animated:YES];
   
    [ProfileCoppelFacade profileInfoAndLogOut:numEmp mail:email option:1 so_dispositivo:[NSNumber numberWithInt:0] successBlock:^(id data) {
        BaseWSResponseVO *responseData = [Parser tryParseData:[data objectForKey:@"meta"] toObjectOfClass:[BaseWSResponseVO class]];
        if([responseData.status isEqualToString:@"ERROR"]){
            BaseWSResponseVO *errorResponse = [Parser tryParseData:[[data objectForKey:@"data"] objectForKey:@"response"] toObjectOfClass:[BaseWSResponseVO class]];
            NSMutableArray *result = [[data objectForKey:@"data"] objectForKey:@"response"];
            NSString *errorCode = [NSString stringWithFormat:@"%@", [result valueForKey:@"errorCode"]];
            if ([errorCode isEqualToString:@"-10"]) {
                [self->hud dismiss];
                [self presentViewController:[Alerts showNewAlertWithTitle:@"Atención" andMessage:errorResponse.userMessage titleButton:@"Aceptar" setAcceptBlock:nil btnCancel:NO andSetCancel:nil errorCode:errorCode whitFontSize:14] animated:YES completion:nil];
            } else{
                [self->hud dismiss];
                [self presentViewController:[Alerts showNewAlertWithTitle:@"Atención" andMessage:@"Servicio no disponible en este momento, intente más tarde" titleButton:@"Aceptar" setAcceptBlock:nil btnCancel:NO andSetCancel:nil errorCode:errorCode whitFontSize:14] animated:YES completion:nil];
            }
        }else {
            // SUCCESS PERFIL
            ProfileVO *profileNewVO = [[ProfileVO alloc] init];
            NSMutableArray *result = [[data objectForKey:@"data"] objectForKey:@"response"];
            profileNewVO = [Parser tryParseData:result[0] toObjectOfClass:[ProfileVO class]];
            [SimplePersistance setColaborador:profileNewVO];
            [TopicsHandler validarTopicos];
            [FIRAnalytics setUserPropertyString:@"login" forName:@"login_on"];
            if (profileNewVO.esFilial == 1) {
                NSMutableArray *resultsSection = [[[data objectForKey:@"data"] objectForKey:@"response"][0] objectForKey:@"seccionesApp"];
                [self setSeccionesApp:resultsSection];
            } else {
                RealmFacade *rlm = [RealmFacade sharedInstance];
                [rlm deleteAllSectionItems];
            }
            [self->hud dismissAnimated:YES];
            [self showDashboardVC];
        }
        
    } errorBlock:^(id error) {
        [self->hud dismissAnimated:YES];
        [self presentViewController:[Alerts showNewAlertWithTitle:@"Atención" andMessage:@"Servicio no disponible en este momento, intente más tarde." titleButton:@"Aceptar" setAcceptBlock:nil btnCancel:NO andSetCancel:nil errorCode:nil whitFontSize:14] animated:YES completion:nil];
    }];
}

-(void)setSeccionesApp:(NSMutableArray *)resultsSection{
    if (([resultsSection isKindOfClass:[NSArray class]] && resultsSection.count > 0)) {
        NSMutableArray *sections = [[NSMutableArray alloc] init];
        for (int i=0; i<resultsSection.count; i++) {
            SectionsVO *sectionsVO = [[SectionsVO alloc] init];
            sectionsVO = [Parser tryParseData:resultsSection[i] toObjectOfClass:[SectionsVO class]];
            NSMutableArray *subsections = [resultsSection[i] objectForKey:@"subseccion"];
            if (subsections.count > 0) {
                NSMutableArray *subsArray = [[NSMutableArray alloc] init];
                for (int j=0; j<subsections.count; j++) {
                    SubSectionVO *subVO = [[SubSectionVO alloc] init];
                    subVO = [Parser tryParseData:subsections[j] toObjectOfClass:[SubSectionVO class]];
                    [subsArray addObject:subVO];
                }
                sectionsVO.subseccion = subsArray;
            }
            [sections addObject:sectionsVO];
        }
        RealmFacade *rlm = [RealmFacade sharedInstance];
        [rlm saveSectionItems:sections];
    }
}


-(void) showDashboardVC {
    DashboardViewController *mainSlides = [[DashboardViewController alloc] initWithNibName:@"DashboardViewController" bundle:[NSBundle mainBundle]];
    [self.navigationController.view.layer addAnimation:[Animations CATransitionFade] forKey:kCATransition];
    [self.navigationController pushViewController:mainSlides animated:NO];
}

#pragma Push Navigation Delegate
-(void)openNavigation:(AlertMessageVO *)alert {
    [URLValidator openUrl:alert fromViewController:self];
}

#pragma mark - SavePhoto

- (void)saveImage: (UIImage*)image {
    if (image != nil) {
        NSArray *paths = NSSearchPathForDirectoriesInDomains(NSDocumentDirectory,  NSUserDomainMask, YES);
        NSString *documentsDirectory = [paths objectAtIndex:0];
        NSString* path = [documentsDirectory stringByAppendingPathComponent:[NSString stringWithFormat:@"%@", [SimplePersistance GetUserInfo].email ]];
        NSData* data = UIImagePNGRepresentation(image);
       // [data writeToFile:path atomically:YES];
    }
}


@end
