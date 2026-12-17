//
//  ViewController.m
//  KokoTemplate
//
//  Created by Christian on 09/11/17.
//  Copyright © 2017 Kokonut. All rights reserved.
//

#import "ViewController.h"
#import "YBHud.h"
#import "ProfileCoppelFacade.h"
#import "LoginWSFacade.h"
#import "ProfileVO.h"
#import "FirebaseRC.h"
#import "TopicsHandler.h"
#import "SampleMSALUtil.h"
#import "KokoTemplate-Swift.h"
//#import "Lottie.h"

@interface ViewController (){
    SWRevealViewController *revealController;
    YBHud *hud;
    NSString *seccion;
   // LOTAnimationView * loader;
}
@property (weak, nonatomic) IBOutlet UILabel *lblTitle;
// Constraints
@property (weak, nonatomic) IBOutlet NSLayoutConstraint *topImageConstraint;
@property (weak, nonatomic) IBOutlet NSLayoutConstraint *leftImageConstraint;
@property (weak, nonatomic) IBOutlet NSLayoutConstraint *bottomImageConstraint;
@property (weak, nonatomic) IBOutlet NSLayoutConstraint *rightImageConstraint;
@property (weak, nonatomic) IBOutlet UILabel *lblAppName;
@property (weak, nonatomic) IBOutlet UIActivityIndicatorView *spin;
@property (weak, nonatomic) IBOutlet UIView *ViewAnimationLoading;
@end

@implementation ViewController

- (void)viewDidLoad {
    [super viewDidLoad];
    NSLog(@"Se carga la app");
    seccion=@"Home";
    NSString *version = [[[NSBundle mainBundle] infoDictionary] objectForKey:@"CFBundleShortVersionString"];
    _lblTitle.text = [NSString stringWithFormat:@"V. %@", version];
    
    //dispatch_after(dispatch_time(DISPATCH_TIME_NOW, (int64_t)(1.5 * NSEC_PER_SEC)), dispatch_get_main_queue(), ^{
    FirebaseRC *firebaseConfig = [[FirebaseRC alloc] init];
      
   
    hud = [[YBHud alloc] initWithHudType:DGActivityIndicatorAnimationTypeThreeDots andText:@"Obteniendo sesión..."];
    
    [[ReachabilityManager sharedInstance] setupReachability];
    
    //[hud showInView:self.view animated:YES];
    
  /*  dispatch_after(dispatch_time(DISPATCH_TIME_NOW, (int64_t)(2.0 * NSEC_PER_SEC)), dispatch_get_main_queue(), ^{
        [hud dismiss];
    });*/
    
    [[ReachabilityManager sharedInstance] setupReachability];
   // [hud showInView:self.view animated:YES];
    //LLamado Firebase para obtener el firebase remote config
    //[self performSelector:@selector(pushInitView) withObject:nil afterDelay:1];
    
    [firebaseConfig remoteConfigCall:^(NSError *error) {
        if (error)
        {
            [self showFatalmessage];
            return;
        }
       dispatch_async(dispatch_get_main_queue(), ^(void) {
           [self checkAnalytics];
           [self validarStatusApp];
           [firebaseConfig setListener];
       });
    }];
    
    //});

} 

-(void) viewWillAppear:(BOOL)animated{
    [Styles setAppNameMain:_lblAppName];
    [_lblTitle setFont:[Fonts mainTitleFont]];
    ManejadorDeAnimaciones *mda = [[ManejadorDeAnimaciones alloc] init];
    [mda setLoadAnimationWithViewAnimationLoading:_ViewAnimationLoading animationName:@"ColaborApp_Splash"];
    [super viewWillAppear:animated];
}

-(void) pushInitView {
    [hud dismissAnimated:YES];
    LoginViewController *mainSlides = [[LoginViewController alloc] initWithNibName:@"LoginViewController" bundle:[NSBundle mainBundle]];
    //self.navigationController.navigationBar.barStyle = UIBarStyleBlackTranslucent;
    [self.navigationController.view.layer addAnimation:[Animations CATransitionFade] forKey:kCATransition];
    [self.navigationController pushViewController:mainSlides animated:YES];
}

-(void) pushDashboard{
    [hud dismissAnimated:YES];
    DashboardViewController *mainSlides = [[DashboardViewController alloc] initWithNibName:@"DashboardViewController" bundle:[NSBundle mainBundle]];
    self.navigationController.navigationBar.barStyle = UIBarStyleBlackTranslucent;
    [self.navigationController.view.layer addAnimation:[Animations CATransitionFade] forKey:kCATransition];
    [self.navigationController pushViewController:mainSlides animated:NO];
}

- (void)didReceiveMemoryWarning {
    [super didReceiveMemoryWarning];
    // Dispose of any resources that can be recreated.
}
-(void) showFatalmessage{
    // Crear una instancia de UIAlertController
    UIAlertController *alertController = [UIAlertController alertControllerWithTitle:@"Error"
                                                                             message:@"Servicio de colaborapp no disponible disculpe las molestias."
                                                                      preferredStyle:UIAlertControllerStyleAlert];

    // Crear acciones (botones) para la alerta
    UIAlertAction *okAction = [UIAlertAction actionWithTitle:@"OK"
                                                       style:UIAlertActionStyleDefault
                                                     handler:^(UIAlertAction *action) {
        /*
        LoginViewController *mainSlides = [[LoginViewController alloc] initWithNibName:@"LoginViewController" bundle:[NSBundle mainBundle]];
        (void)mainSlides.view;
        [mainSlides bloquearBoton:nil];
        [self.navigationController.view.layer addAnimation:[Animations CATransitionFade] forKey:kCATransition];
        [self.navigationController pushViewController:mainSlides animated:YES]; */
                                                      // Código a ejecutar cuando el usuario toca el botón OK
                                                     }];

    // Agregar las acciones a la alerta
    [alertController addAction:okAction];

    // Presentar la alerta en el controlador de vista actual
    UIViewController *viewController = [[[[UIApplication sharedApplication] delegate] window] rootViewController];
    if (viewController) {
            [viewController presentViewController:alertController animated:YES completion:nil];
        }
}
-(void) validarStatusApp{
    NSDictionary* configuracion = [[NSUserDefaults standardUserDefaults]  dictionaryForKey:@"configuracion_general"];
    NSDictionary *app_version = configuracion[@"AppVersion_Ios"];
    NSString *min = app_version[@"min"];
    NSString *max = app_version[@"max"];
    NSString *propia =  [[[NSBundle mainBundle] infoDictionary] objectForKey:@"CFBundleShortVersionString"];
    NSComparisonResult resultMin = [propia compare:min options:NSNumericSearch];
    NSComparisonResult resultMax = [propia compare:max options:NSNumericSearch];
    if(resultMin == NSOrderedAscending){
        //NSLog(@"No se tiene la version minima");
        [self cerrarSesion];
        [self gtoLogin];
    }else{
        //NSLog(@"Se tiene la minima o mayor");
        [self validateToken];
    }
}

-(void) cerrarSesion{
    [[SampleMSALUtil sharedUtil] signOut];
    [SimplePersistance resetColaborador];
    NSArray *paths = NSSearchPathForDirectoriesInDomains(NSDocumentDirectory, NSUserDomainMask, YES);
    NSString *documentsDirectory = [paths objectAtIndex:0];
    NSString* path = [documentsDirectory stringByAppendingPathComponent:@"profileImage.png"];
    NSError *error;
    [[NSFileManager defaultManager] removeItemAtPath:path error:&error];
    if (error){
        NSLog(@"%@", error);
    }
    
}
-(void) gtoLogin{
    dispatch_after(dispatch_time(DISPATCH_TIME_NOW, (int64_t)(2.0 * NSEC_PER_SEC)), dispatch_get_main_queue(), ^{
        [self pushInitView];
    });
}
-(void) validateToken{
    // VALIDACION TOKEN, LLAMADO A SERVCIO DE LOGIN
    NSString *token = [SimplePersistance getTokenUser];
    //NSLog(@"sso - token %@",token);
    if([[ReachabilityManager sharedInstance] isReachable]){
       
        if(token && ![token isEqualToString:@""]) {
            Colaborador *colaborador = [Colaborador sharedInstance];
            NSString *idUser = [NSString stringWithFormat:@"%d", colaborador.cliente];
            NSString *email = [NSString stringWithFormat:@"%@", colaborador.email];
            [ProfileCoppelFacade profileInfoAndLogOut:@"0" mail:email option:1 so_dispositivo:[NSNumber numberWithInt:0] successBlock:^(id data) {
                BaseWSResponseVO *responseData = [Parser tryParseData:[data objectForKey:@"meta"] toObjectOfClass:[BaseWSResponseVO class]];
                if([responseData.status isEqualToString:@"ERROR"]) {
                    // ERROR
                    [self cerrarSesion];
                    [self gtoLogin];
                }else{
                    [self->_spin stopAnimating];
                    self->hud.text = @"Obteniendo sesión...";
                    [self->hud showInView:self.view animated:YES];
                    // SUCCESS
                    ProfileVO *profileNewVO = [[ProfileVO alloc] init];
                    NSMutableArray *result = [[data objectForKey:@"data"] objectForKey:@"response"];
                    profileNewVO = [Parser tryParseData:result[0] toObjectOfClass:[ProfileVO class]];
                    [SimplePersistance setColaborador: profileNewVO];
                    [TopicsHandler validarTopicos];
                    if (profileNewVO.esFilial == 1) {
                        [self validarFiliales: [[[data objectForKey:@"data"] objectForKey:@"response"][0] objectForKey:@"seccionesApp"]];
                    } else {
                        RealmFacade *rlm = [RealmFacade sharedInstance];
                        [rlm deleteAllSectionItems];
                    }
                    [self->hud dismissAnimated:YES];
                    [self pushDashboard];
                }
            } errorBlock:^(id error) {
                [self cerrarSesion];
                [self gtoLogin];
            }];
        }else{
            [self gtoLogin];
        }
    } else{
        [self gtoLogin];
    }
}
-(void)validarFiliales:(NSMutableArray *)resultsSection{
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
    } else {
        RealmFacade *rlm = [RealmFacade sharedInstance];
        [rlm deleteAllSectionItems];
    }
}

-(void) setAppOnMantainance{
    [UIView animateWithDuration:0.5 animations:^(){
        _leftImageConstraint.constant += 100;
        _rightImageConstraint.constant += 100;
        _topImageConstraint.constant += 30;
        _bottomImageConstraint.constant += 160;
        
        // Make the animation happen
        [self.view setNeedsLayout];
        [self.view layoutIfNeeded];
    } completion:^(BOOL complete){
        _lblTitle.text = @"La Aplicación se encuentra en mantenimiento en este momento, por favor, regrese mas tarde.";
    }];
}

#pragma mark - Show AlertMessage
-(void) showAlertMessage{
    UserSingleton *user = [UserSingleton sharedInstance];
    if ([user.currentMessage.message_active isEqualToString:@"1"]) {
        if([user.currentMessage.type isEqualToString:@"1"]){
            [self showAlertContent];
        } else {
            NSObject *object = [[NSUserDefaults standardUserDefaults] objectForKey:[NSString stringWithFormat:@"%@%@", user.currentMessage.timestamp, [SimplePersistance GetUserInfo].email]];
            if(object == nil){
                [[NSUserDefaults standardUserDefaults] setBool:YES forKey:[NSString stringWithFormat:@"%@%@", user.currentMessage.timestamp, [SimplePersistance GetUserInfo].email]];
                [[NSUserDefaults standardUserDefaults] synchronize];
                [self showAlertMessage];
            }
        }
    }
}

-(void) showAlertContent {
    UserSingleton *user = [UserSingleton sharedInstance];
    AlertMessageVO *message = user.currentMessage;
    AlertMessageViewController *vc = [[AlertMessageViewController alloc] initWithNibName:@"AlertMessageViewController" bundle:[NSBundle mainBundle]];
    
    [self presentViewController:vc animated:YES completion:nil];
    
    [vc hideActionButton:!message.has_btn_close];
    [vc setTitleText:message.title];
    [vc.lblDescription setText:message.desc];
    [vc hideCloseButton:message.type];
    [vc setAlertAction:message.btnAction];
    dispatch_async(dispatch_get_main_queue(), ^(void) {
        if ([message.url_image isEqualToString:@""]) {
            [vc showImage:message.url_image];
        }else{
            [vc.imgMain sd_setImageWithURL:[NSURL URLWithString:message.url_image] placeholderImage:[UIImage imageNamed:@"Mighty K black"]];
            [vc showImage:message.url_image];
        }
        });
    [vc setCompletioningHandler:nil];
}

-(void)checkAnalytics {
    BOOL check = [[NSUserDefaults standardUserDefaults] boolForKey:@"close"];
    if (check == YES) {
        NSNumber *timeNumber = [NSNumber numberWithInteger:[[NSUserDefaults standardUserDefaults] integerForKey:@"time"]];
        GeneralTimer *timer = [[GeneralTimer alloc] init];
        [timer sendMetrics:seccion seconds:[NSString stringWithFormat:@"%@", timeNumber] access:@"1"];
    } else {
        [[NSUserDefaults standardUserDefaults] removeObjectForKey:@"time"];
        [[NSUserDefaults standardUserDefaults] removeObjectForKey:@"close"];
        [[NSUserDefaults standardUserDefaults] synchronize];
    }
}

-(void)checkFirebase {
    dispatch_after(dispatch_time(DISPATCH_TIME_NOW, (int64_t)(3.0 * NSEC_PER_SEC)), dispatch_get_main_queue(), ^{
        [[FIRMessaging messaging] tokenWithCompletion:^(NSString *token, NSError *error) {
            if (error != nil) {
                //NSLog(@"Error fetching remote instance ID: %@", error);
            } else {
                [[NSUserDefaults standardUserDefaults] setValue:token forKey:@"firebaseID"];
                [[NSUserDefaults standardUserDefaults] synchronize];
            }
        }];
    });
}

@end
