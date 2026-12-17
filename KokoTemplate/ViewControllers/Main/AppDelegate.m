//
//  AppDelegate.m
//  KokoTemplate
//
//  Created by Christian on 09/11/17.
//  Copyright © 2017 Kokonut. All rights reserved.
//

#import "AppDelegate.h"
#import <MSAL/MSAL.h>
#import "SampleMSALUtil.h"
#import <SDWebImage/SDWebImage.h>
#import "KokoTemplate-Swift.h"
#import "SecurityUtils.h"
@import SDWebImageSVGCoder;

#if defined(__IPHONE_10_0) && __IPHONE_OS_VERSION_MAX_ALLOWED >= __IPHONE_10_0
@import UserNotifications;
#endif

// Implement UNUserNotificationCenterDelegate to receive display notification via APNS for devices
// running iOS 10 and above.
#if defined(__IPHONE_10_0) && __IPHONE_OS_VERSION_MAX_ALLOWED >= __IPHONE_10_0
@interface AppDelegate () <UNUserNotificationCenterDelegate>
@end
#endif

// Copied from Apple's header in case it is missing in some cases (e.g. pre-Xcode 8 builds).
#ifndef NSFoundationVersionNumber_iOS_9_x_Max
#define NSFoundationVersionNumber_iOS_9_x_Max 1299
#endif

NSString *const kGCMMessageIDKey = @"gcm.message_id";

@import FirebaseCore;
@import FirebaseCrashlytics;

@interface AppDelegate (){
    UIViewController *_rootController;
    UIViewController *_currentController;
}

@end

@implementation AppDelegate

@synthesize viewController = _viewController;
@synthesize window = _window;
@synthesize revealController = _revealController;
@synthesize menuViewController = _menuViewController;
@synthesize delegateForNavigation;

- (BOOL)application:(UIApplication *)application didFinishLaunchingWithOptions:(NSDictionary *)launchOptions {
    SDImageSVGCoder *SVGCoder = [SDImageSVGCoder sharedCoder];
    [[SDImageCodersManager sharedManager] addCoder:SVGCoder];
    
    [SampleMSALUtil setup];
    if (floor(NSFoundationVersionNumber) <= NSFoundationVersionNumber_iOS_9_x_Max) {
        UIUserNotificationType allNotificationTypes =
        (UIUserNotificationTypeSound | UIUserNotificationTypeAlert | UIUserNotificationTypeBadge);
        UIUserNotificationSettings *settings =
        [UIUserNotificationSettings settingsForTypes:allNotificationTypes categories:nil];
        [[UIApplication sharedApplication] registerUserNotificationSettings:settings];
    } else {
        // iOS 10 or later
#if defined(__IPHONE_10_0) && __IPHONE_OS_VERSION_MAX_ALLOWED >= __IPHONE_10_0
        // For iOS 10 display notification (sent via APNS)
        [UNUserNotificationCenter currentNotificationCenter].delegate = self;
        UNAuthorizationOptions authOptions =
        UNAuthorizationOptionAlert
        | UNAuthorizationOptionSound
        | UNAuthorizationOptionBadge;
        [[UNUserNotificationCenter currentNotificationCenter] requestAuthorizationWithOptions:authOptions completionHandler:^(BOOL granted, NSError * _Nullable error) {
        }];
#endif
    }
    
    [[UIApplication sharedApplication] registerForRemoteNotifications];
    
    
    //    [FIROptions defaultOptions].deepLinkURLScheme = FIR_BASE_SCHEME;
    [FIRApp configure];
    [FIRMessaging messaging].delegate = self;
    
    // Security validation before initializing the app UI
    if ([SecurityUtils isJailbroken]) {
        [self showSecurityAlert:@"Dispositivo no seguro"
                        message:@"Esta aplicación no puede ejecutarse en dispositivos modificados"];
        return NO;
    }
    
    if (![SecurityUtils isDeviceSecure]) {
        [self showSecurityAlert:@"Seguridad requerida"
                        message:@"Debes configurar bloqueo de pantalla para usar la app"];
        return NO;
    }

    // Override point for customization after application launch.
    [self openMainConfiguredWindow];
    
    // REALM MIGRATIONS
    // Inside your [AppDelegate didFinishLaunchingWithOptions:]
    
    RLMRealmConfiguration *config = [RLMRealmConfiguration defaultConfiguration];
    // Set the new schema version. This must be greater than the previously used
    // version (if you've never set a schema version before, the version is 0).
    config.schemaVersion = 6;
    
    // Si el schema del archivo en disco no coincide con el del código
    // (por ejemplo, el usuario instaló una versión más nueva y luego una más vieja),
    // Realm borra el archivo y lo recrea en lugar de crashear.
    // Los datos almacenados (orden del dashboard, secciones, idiomas) son caché
    // no crítica que se recarga del servidor en el próximo login.
    config.deleteRealmIfMigrationNeeded = YES;
    
    // Set the block which will be called automatically when opening a Realm with a
    // schema version lower than the one set above
    config.migrationBlock = ^(RLMMigration *migration, uint64_t oldSchemaVersion) {
        // We haven’t migrated anything yet, so oldSchemaVersion == 0
        if (oldSchemaVersion < 1) {
            // Nothing to do!
            // Realm will automatically detect new properties and removed properties
            // And will update the schema on disk automatically
        }
    };
    
    // Tell Realm to use this new configuration object for the default Realm
    [RLMRealmConfiguration setDefaultConfiguration:config];
    
    // Now that we've told Realm how to handle the schema change, opening the file
    // will automatically perform the migration
    [RLMRealm defaultRealm];
    
    
    [self startZendesk];
    //[SecurityActivator activatePermanentSecurity];

    return YES;
}


-(void) startZendesk {
    [ZDKZendesk initializeWithAppId: @"348147183056613377" clientId:@"mobile_sdk_client_7f9c479e7ec3964c697a" zendeskUrl:@"https://mesadeservicio.coppel.com/"];
    [ZDKSupport initializeWithZendesk: [ZDKZendesk instance]];
    [ZDKAnswerBot initializeWithZendesk:[ZDKZendesk instance] support:[ZDKSupport instance]];
    [ZDKChat initializeWithAccountKey:@"FLDK1SpI6rKFFSCI9IyanuCN0lmq0d9k" appId:@"348147183056613377" queue:dispatch_get_main_queue()];
}

- (void)application:(UIApplication *)application didReceiveRemoteNotification:(NSDictionary *)userInfo {
    [ZDKChat didReceiveRemoteNotification:userInfo in:application];
    if ([ZDKChat.pushNotificationsProvider isChatPushNotification:userInfo]) {
        // handle push notification sent by Chat
        [[NSUserDefaults standardUserDefaults] setObject:@"YES" forKey:@"PushActive"];
        [[NSUserDefaults standardUserDefaults] synchronize];
    }
}

- (void)application:(UIApplication *)application didRegisterForRemoteNotificationsWithDeviceToken:(NSData *)deviceToken {
    [ZDKChat registerPushToken:deviceToken];
    const unsigned *tokenBytes = [deviceToken bytes];
        NSString *hexToken = [NSString stringWithFormat:@"%08x%08x%08x%08x%08x%08x%08x%08x",
                             ntohl(tokenBytes[0]), ntohl(tokenBytes[1]), ntohl(tokenBytes[2]),
                             ntohl(tokenBytes[3]), ntohl(tokenBytes[4]), ntohl(tokenBytes[5]),
                             ntohl(tokenBytes[6]), ntohl(tokenBytes[7])];
    [ZDKChat registerPushTokenString:hexToken];
    [FIRMessaging messaging].APNSToken = deviceToken;
    dispatch_after(dispatch_time(DISPATCH_TIME_NOW, (int64_t)(1.5 * NSEC_PER_SEC)), dispatch_get_main_queue(), ^{
        [[FIRMessaging messaging] tokenWithCompletion:^(NSString *token, NSError *error) {
            if (error != nil) {
                //NSLog(@"Error fetching remote instance ID: %@", error);
            } else {
                UserVM *vmUser = [[UserVM alloc] initWithModel:[[UserVO alloc] init]];
                [SimplePersistance setTokenFirebase:token];
            }
        }];
    });
    [[FIRMessaging messaging] subscribeToTopic:@"general" completion:^(NSError * _Nullable error) {
        if (error != nil) {
            //NSLog(@"Error al registrar");
        } else {
            //NSLog(@"Device registrado");
        }
    }];
    
}

- (void)userNotificationCenter:(UNUserNotificationCenter *)center didReceiveNotificationResponse:(UNNotificationResponse *)response withCompletionHandler:(void (^)(void))completionHandler {
    [ZDKChat didReceiveRemoteNotification:response.notification.request.content.userInfo in:[UIApplication sharedApplication]];
    if ([ZDKChat.pushNotificationsProvider isChatPushNotification:response.notification.request.content.userInfo]) {
        // handle push notification sent by Chat
        [[NSUserDefaults standardUserDefaults] setObject:@"YES" forKey:@"PushActive"];
        [[NSUserDefaults standardUserDefaults] synchronize];
    }
    completionHandler();
}
// mps movido por seguridads
-(BOOL)application:(UIApplication *)application shouldAllowExtensionPointIdentifier:(NSString *)extensionPointIdentifier
{

    if (extensionPointIdentifier == UIApplicationKeyboardExtensionPointIdentifier)
    {
        return NO;
    }

    return YES;
}

- (void)application:(UIApplication *)application didReceiveRemoteNotification:(NSDictionary *)userInfo fetchCompletionHandler:(void (^)(UIBackgroundFetchResult))completionHandler {
    if ([ZDKChat.pushNotificationsProvider isChatPushNotification:userInfo]) {
        // handle push notification sent by Chat
        [[NSUserDefaults standardUserDefaults] setObject:@"YES" forKey:@"PushActive"];
        [[NSUserDefaults standardUserDefaults] synchronize];
        [delegateForNavigation updatePush];
    }
    NSString *token = [NSString stringWithFormat:@"%@", [SimplePersistance getTokenUser]];
    if ((token == nil) || [token isEqualToString:@""]) {
    } else {
        NSString *clv = [NSString stringWithFormat:@"%@", [userInfo objectForKey:@"id_sistema"]];
        if ([clv isEqualToString:@"10"]) {
            //Vacaciones
            _holidaysOn = YES;
            int firstValue = 0;
            NSString *savedValue = [NSString stringWithFormat:@"%@", [[NSUserDefaults standardUserDefaults] stringForKey:@"HOLIDAY_NUMBER"]];
            if (savedValue == nil || [savedValue isEqualToString:@"0"]) {
                firstValue = 1;
            } else {
                firstValue = [savedValue intValue];
                firstValue = firstValue + 1;
            }
            NSString *holidaysNumber = [NSString stringWithFormat:@"%d", firstValue];
            [[NSUserDefaults standardUserDefaults] setObject:holidaysNumber forKey:@"HOLIDAY_NUMBER"];
            [[NSUserDefaults standardUserDefaults] synchronize];
            
            [SimplePersistance setBeneficiosDesdeMenu:true];
            // Fondo de Ahorro
            int manager = [SimplePersistance GetUserInfo].EsGte;
            int substitute = [SimplePersistance GetUserInfo].EsSuplente;
            if ((manager == 1 || substitute == 1)) {
                
                UINavigationController *navigationViewController = nil;
                DashboardHolidayModuleViewController *holidayOptions = [[DashboardHolidayModuleViewController alloc]initWithNibName:@"DashboardHolidayModuleViewController" bundle:[NSBundle mainBundle]];
                navigationViewController = [[UINavigationController alloc]initWithRootViewController:holidayOptions];
                [navigationViewController setNavigationBarHidden:YES];
                //NSLog(@"VIEWC %@", _revealController.navigationController.viewControllers);
                [_revealController pushFrontViewController:navigationViewController animated:YES];
            } else {
                UINavigationController *navigationViewController = nil;
                WorkerHolidayDashboardViewController *holidayModule = [[WorkerHolidayDashboardViewController alloc]initWithNibName:@"WorkerHolidayDashboardViewController" bundle:[NSBundle mainBundle]];
                navigationViewController = [[UINavigationController alloc]initWithRootViewController:holidayModule];
                [navigationViewController setNavigationBarHidden:YES];
                //NSLog(@"VIEWC %@", _revealController.navigationController.viewControllers);
                [_revealController pushFrontViewController:navigationViewController animated:YES];
                
            }
        } else if ([clv isEqualToString:@"11"]) {
            //Gastos de viaje
            _travelExpensesOn = YES;
            int firstValue = 0;
            NSString *savedValue = [NSString stringWithFormat:@"%@", [[NSUserDefaults standardUserDefaults] stringForKey:@"TRAVEL_NUMBER"]];
            if (savedValue == nil || [savedValue isEqualToString:@"0"]) {
                firstValue = 1;
            } else {
                firstValue = [savedValue intValue];
                firstValue = firstValue + 1;
            }
            NSString *travelNumber = [NSString stringWithFormat:@"%d", firstValue];
            [[NSUserDefaults standardUserDefaults] setObject:travelNumber forKey:@"TRAVEL_NUMBER"];
            [[NSUserDefaults standardUserDefaults] synchronize];
            NSString *idScreen =  [NSString stringWithFormat:@"%@", [userInfo objectForKey:@"id_pantalla"]];
            [SimplePersistance setBeneficiosDesdeMenu:true];
            // Fondo de Ahorro
            int manager = [SimplePersistance GetUserInfo].EsGte;
            int substitute = [SimplePersistance GetUserInfo].EsSuplente;
            if ((manager == 1 || substitute == 1)) {
                if ([idScreen isEqualToString:@"2"]) {
                    UINavigationController *navigationViewController = nil;
                    RequestControlsViewController *holidayOptions = [[RequestControlsViewController alloc]initWithNibName:@"RequestControlsViewController" bundle:[NSBundle mainBundle]];
                    navigationViewController = [[UINavigationController alloc]initWithRootViewController:holidayOptions];
                    [navigationViewController setNavigationBarHidden:YES];
                    holidayOptions.fromRequestAuthorization = YES;
                    holidayOptions.fromManagerAuto = YES;
                    holidayOptions.fromPush = YES;
                    //NSLog(@"VIEWC %@", _revealController.navigationController.viewControllers);
                    [_revealController pushFrontViewController:navigationViewController animated:YES];
                } else {
                    UINavigationController *navigationViewController = nil;
                    GastosDeViajeViewController *contentView = [[GastosDeViajeViewController alloc]initWithNibName:@"GastosDeViajeViewController" bundle:[NSBundle mainBundle]];
                    navigationViewController = [[UINavigationController alloc]initWithRootViewController:contentView];
                    [navigationViewController setNavigationBarHidden:YES];
                    //NSLog(@"VIEWC %@", _revealController.navigationController.viewControllers);
                    [_revealController pushFrontViewController:navigationViewController animated:YES];
                }
            } else {
                UINavigationController *navigationViewController = nil;
                RequestControlsViewController *contentView = [[RequestControlsViewController alloc]initWithNibName:@"RequestControlsViewController" bundle:[NSBundle mainBundle]];
                navigationViewController = [[UINavigationController alloc]initWithRootViewController:contentView];
                [navigationViewController setNavigationBarHidden:YES];
                //NSLog(@"VIEWC %@", _revealController.navigationController.viewControllers);
                [_revealController pushFrontViewController:navigationViewController animated:YES];
            }
            
        } else if ([clv isEqualToString:@"9"]) {
            //Fondo de ahorro
            _loanSavingsOn = YES;
            int firstValue = 0;
            NSString *savedValue = [NSString stringWithFormat:@"%@", [[NSUserDefaults standardUserDefaults] stringForKey:@"SAVINGS_NUMBER"]];
            if (savedValue == nil || [savedValue isEqualToString:@"0"]) {
                firstValue = 1;
            } else {
                firstValue = [savedValue intValue];
                firstValue = firstValue + 1;
            }
            NSString *savingsNumber = [NSString stringWithFormat:@"%d", firstValue];
            [[NSUserDefaults standardUserDefaults] setObject:savingsNumber forKey:@"SAVINGS_NUMBER"];
            [[NSUserDefaults standardUserDefaults] synchronize];
            
            [SimplePersistance setBeneficiosDesdeMenu:true];
            // Fondo de Ahorro
//            SWRevealViewController *revealController = [revealViewController];
            UINavigationController *navigationViewController = nil;
            LoansSavingFoundViewController *fond = [[LoansSavingFoundViewController alloc]initWithNibName:@"LoansSavingFoundViewController" bundle:[NSBundle mainBundle]];
            navigationViewController = [[UINavigationController alloc]initWithRootViewController:fond];
            [navigationViewController setNavigationBarHidden:YES];
            //NSLog(@"VIEWC %@", _revealController.navigationController.viewControllers);
            [_revealController pushFrontViewController:navigationViewController animated:YES];
        } else if ([clv isEqualToString:@"17"]) {
            //Colaborador en casa
            [SimplePersistance setBeneficiosDesdeMenu:true];
            UINavigationController *navigationViewController = nil;
            UIStoryboard *main = [UIStoryboard storyboardWithName:@"Main" bundle:nil];
            UIViewController *vc = [main instantiateViewControllerWithIdentifier:@"stayHomeController"];
            StayHomeViewController *visionario = (StayHomeViewController *) vc;
            visionario.accessOption = @"3";
            navigationViewController = [[UINavigationController alloc]initWithRootViewController:visionario];
            [navigationViewController setNavigationBarHidden:YES];
            //NSLog(@"VIEWC %@", _revealController.navigationController.viewControllers);
            [_revealController pushFrontViewController:navigationViewController animated:YES];
        } else if ([clv isEqualToString:@"18"]) {
            //Visionarios
            [SimplePersistance setBeneficiosDesdeMenu:true];
            UINavigationController *navigationViewController = nil;
            UIStoryboard *main = [UIStoryboard storyboardWithName:@"Main" bundle:nil];
            UIViewController *vc = [main instantiateViewControllerWithIdentifier:@"visionaryController"];
            VisionaryViewController *visionario = (VisionaryViewController *) vc;
            visionario.accessOption = @"3";
            navigationViewController = [[UINavigationController alloc]initWithRootViewController:visionario];
            [navigationViewController setNavigationBarHidden:YES];
            //NSLog(@"VIEWC %@", _revealController.navigationController.viewControllers);
            [_revealController pushFrontViewController:navigationViewController animated:YES];
        } else if ([clv isEqualToString:@"19"]) {
            //Comunicados
            [SimplePersistance setBeneficiosDesdeMenu:true];
            UINavigationController *navigationViewController = nil;
            UIStoryboard *main = [UIStoryboard storyboardWithName:@"Main" bundle:nil];
            UIViewController *vc = [main instantiateViewControllerWithIdentifier:@"comunicationController"];
            NoticesViewController *visionario = (NoticesViewController *) vc;
            visionario.accessOption = @"3";
            navigationViewController = [[UINavigationController alloc]initWithRootViewController:visionario];
            [navigationViewController setNavigationBarHidden:YES];
            //NSLog(@"VIEWC %@", _revealController.navigationController.viewControllers);
            [_revealController pushFrontViewController:navigationViewController animated:YES];
        } else if ([clv isEqualToString:@"20"]){
            //Encuestas
            UINavigationController *navigationViewController = nil;
            DashboardViewController *dashVC = [[DashboardViewController alloc]initWithNibName:@"DashboardViewController" bundle:[NSBundle mainBundle]];
            dashVC.pushPolls = YES;
            navigationViewController = [[UINavigationController alloc]initWithRootViewController:dashVC];
            [navigationViewController setNavigationBarHidden:YES];
            //NSLog(@"VIEWC %@", _revealController.navigationController.viewControllers);
            [_revealController pushFrontViewController:navigationViewController animated:YES];
        } else {
            UINavigationController *navigationViewController = nil;
            DashboardViewController *dashVC = [[DashboardViewController alloc]initWithNibName:@"DashboardViewController" bundle:[NSBundle mainBundle]];
            navigationViewController = [[UINavigationController alloc]initWithRootViewController:dashVC];
            [navigationViewController setNavigationBarHidden:YES];
            //NSLog(@"VIEWC %@", _revealController.navigationController.viewControllers);
            [_revealController pushFrontViewController:navigationViewController animated:YES];
        }
    }
    
    completionHandler(UIBackgroundFetchResultNewData);
}

- (void)userNotificationCenter:(UNUserNotificationCenter* )center willPresentNotification:(UNNotification* )notification withCompletionHandler:(void (^)(UNNotificationPresentationOptions options))completionHandler {
    completionHandler(UNNotificationPresentationOptionAlert | UNNotificationPresentationOptionSound);
    if ([ZDKChat.pushNotificationsProvider isChatPushNotification:notification.request.content.userInfo]) {
        // handle push notification sent by Chat
        [[NSUserDefaults standardUserDefaults] setObject:@"YES" forKey:@"PushActive"];
        [[NSUserDefaults standardUserDefaults] synchronize];
        [delegateForNavigation updatePush];
    }
    NSString *token = [NSString stringWithFormat:@"%@", [SimplePersistance getTokenUser]];
    if ((token == nil) || [token isEqualToString:@""]) {
    } else {
        NSString *clv = [NSString stringWithFormat:@"%@", [notification.request.content.userInfo objectForKey:@"id_sistema"]];
        if ([clv isEqualToString:@"10"]) {
            //Vacaciones
            _holidaysOn = YES;
            int firstValue = 0;
            NSString *savedValue = [NSString stringWithFormat:@"%@", [[NSUserDefaults standardUserDefaults] stringForKey:@"HOLIDAY_NUMBER"]];
            if (savedValue == nil || [savedValue isEqualToString:@"0"]) {
                firstValue = 1;
            } else {
                firstValue = [savedValue intValue];
                firstValue = firstValue + 1;
            }
            NSString *holidaysNumber = [NSString stringWithFormat:@"%d", firstValue];
            [[NSUserDefaults standardUserDefaults] setObject:holidaysNumber forKey:@"HOLIDAY_NUMBER"];
            [[NSUserDefaults standardUserDefaults] synchronize];
        } else if ([clv isEqualToString:@"11"]) {
            //Gastos de viaje
            _travelExpensesOn = YES;
            int firstValue = 0;
            NSString *savedValue = [NSString stringWithFormat:@"%@", [[NSUserDefaults standardUserDefaults] stringForKey:@"TRAVEL_NUMBER"]];
            if (savedValue == nil || [savedValue isEqualToString:@"0"]) {
                firstValue = 1;
            } else {
                firstValue = [savedValue intValue];
                firstValue = firstValue + 1;
            }
            NSString *travelNumber = [NSString stringWithFormat:@"%d", firstValue];
            [[NSUserDefaults standardUserDefaults] setObject:travelNumber forKey:@"TRAVEL_NUMBER"];
            [[NSUserDefaults standardUserDefaults] synchronize];
        } else if ([clv isEqualToString:@"9"]) {
            //Fondo de ahorro
            _loanSavingsOn = YES;
            int firstValue = 0;
            NSString *savedValue = [NSString stringWithFormat:@"%@", [[NSUserDefaults standardUserDefaults] stringForKey:@"SAVINGS_NUMBER"]];
            if (savedValue == nil || [savedValue isEqualToString:@"0"]) {
                firstValue = 1;
            } else {
                firstValue = [savedValue intValue];
                firstValue = firstValue + 1;
            }
            NSString *savingsNumber = [NSString stringWithFormat:@"%d", firstValue];
            [[NSUserDefaults standardUserDefaults] setObject:savingsNumber forKey:@"SAVINGS_NUMBER"];
            [[NSUserDefaults standardUserDefaults] synchronize];
        }
        [delegateForNavigation updatePush];
    }
}

- (BOOL)application:(UIApplication *)application openURL:(NSURL *)url options:(NSDictionary<UIApplicationOpenURLOptionsKey,id> *)options {

  
    UserSingleton *get = [UserSingleton sharedInstance];
    get.externUrl = @"";
    
    if ([MSALPublicClientApplication handleMSALResponse:url sourceApplication:options[UIApplicationOpenURLOptionsSourceApplicationKey]])
    {
        //NSLog(@"This URL is handled by MSAL");
    }
    return YES;
}


- (BOOL)application:(UIApplication *)application continueUserActivity:(NSUserActivity *)userActivity restorationHandler:(void (^)(NSArray *))restorationHandler {
    
    return YES;
}


- (void)applicationWillResignActive:(UIApplication *)application {
    // Sent when the application is about to move from active to inactive state. This can occur for certain types of temporary interruptions (such as an incoming phone call or SMS message) or when the user quits the application and it begins the transition to the background state.
    // Use this method to pause ongoing tasks, disable timers, and invalidate graphics rendering callbacks. Games should use this method to pause the game.
}


- (void)applicationDidEnterBackground:(UIApplication *)application {
    // Use this method to release shared resources, save user data, invalidate timers, and store enough application state information to restore your application to its current state in case it is terminated later.
    // If your application supports background execution, this method is called instead of applicationWillTerminate: when the user quits.
}


- (void)applicationWillEnterForeground:(UIApplication *)application {
    // Called as part of the transition from the background to the active state; here you can undo many of the changes made on entering the background.
}


- (void)applicationDidBecomeActive:(UIApplication *)application {
    // Restart any tasks that were paused (or not yet started) while the application was inactive. If the application was previously in the background, optionally refresh the user interface.
    [self.window makeSecure];
}

- (void)applicationWillTerminate:(UIApplication *)application {
    // Called when the application is about to terminate. Save data if appropriate. See also applicationDidEnterBackground:.
}

-(void) openMainConfiguredWindow{
    UIStoryboard *storyboard = [UIStoryboard storyboardWithName:@"Main" bundle:nil];
    
    _viewController = [storyboard instantiateViewControllerWithIdentifier:@"InitView"];
    
    //Here we created all the view objects
    _window = [[UIWindow alloc]initWithFrame:[UIScreen mainScreen].bounds];
    _menuViewController = [[MenuViewController alloc]initWithNibName:@"MenuViewController" bundle:[NSBundle mainBundle]];
    UINavigationController *navigationController = [[UINavigationController alloc]initWithRootViewController:_viewController];
    
    navigationController.navigationBarHidden = YES;
    
    SWRevealViewController *revealController = [[SWRevealViewController alloc] initWithRearViewController:_menuViewController frontViewController:navigationController];
    
    revealController.rearViewRevealWidth = _window.bounds.size.width - 60;
    
    
    _revealController = revealController;
    
    //And initialize the window
    [_window setRootViewController:_revealController];
    [_window makeKeyAndVisible];
}

#pragma mark - Security Alert

-(void)showSecurityAlert:(NSString *)title message:(NSString *)message {
    
    // Create alert controller
    UIAlertController *alert = [UIAlertController alertControllerWithTitle:title
                                                                   message:message
                                                            preferredStyle:UIAlertControllerStyleAlert];
    
    // Action that terminates the app
    UIAlertAction *okAction = [UIAlertAction actionWithTitle:@"Ok" style:UIAlertActionStyleDefault handler:^(UIAlertAction *action) {
        exit(0);
    }];
    
    [alert addAction:okAction];
    
    // Ensure there is a root view controller available to present the alert
    self.window = [[UIWindow alloc] initWithFrame:[UIScreen mainScreen].bounds];
    UIViewController *rootVC = [[UIViewController alloc] init];
    self.window.rootViewController = rootVC;
    [self.window makeKeyAndVisible];
    
    // Present alert
    [rootVC presentViewController:alert animated:YES completion:nil];
}

@end
