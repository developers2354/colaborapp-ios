//
//  DeskChatViewController.m
//  KokoTemplate
//
//  Created by Sergio on 14/07/22.
//  Copyright © 2022 Kokonut. All rights reserved.
//

#import "DeskChatViewController.h"
#import <sys/utsname.h>
#import "DashboardWSFacade.h"
#import "Colaborador.h"
#import <ChatSDK/ChatSDK.h>
#import "AnswerBotSDK/AnswerBotSDK.h"


@interface DeskChatViewController () {
    ZDKChatEngine *checkEngine;
    NSString *departmentString;
    UIViewController *vcStandBy;
    YBHud *hud;
}
@property (nonatomic,strong) NSTimer * timer;
@property BOOL chatActiveStart;
@property (nonatomic, assign) int count;

@end

@implementation DeskChatViewController
@synthesize delegate;

- (void)viewDidLoad {
    [super viewDidLoad];
    _count = 0;
    checkEngine = [ZDKChatEngine alloc];
    departmentString = [[NSString alloc] init];
    // Do any additional setup after loading the view.
}

- (void)startZendeskChat:(UIViewController *)viewController department:(NSString *)department {
    if ([self connected:viewController]) {
        [[NSUserDefaults standardUserDefaults] setObject:@"NO" forKey:@"PushActive"];
        [[NSUserDefaults standardUserDefaults] synchronize];
        [delegate checkPush];
        int chatOn = (int)[[NSUserDefaults standardUserDefaults] integerForKey:@"chatHome"];
        if (chatOn == 1) {
            departmentString = department;
            [self checkChatAvailable:viewController];
            /*if ([self checkServiceAvailable] == YES) {
                [self presentModally:viewController];
            } else {
                NSString *tryCheckService = [NSString stringWithFormat:@"%@", [[NSUserDefaults standardUserDefaults] stringForKey:@"checkService"]];
                NSString *chatResting = [NSString stringWithFormat:@"%@", [[NSUserDefaults standardUserDefaults] stringForKey:@"chatRestingOn"]];
                if ([tryCheckService isEqualToString:@"YES"]) {
                    if ([chatResting isEqualToString:@"YES"]) {
                        NSString *messageChat = [NSString stringWithFormat:@"%@", [[NSUserDefaults standardUserDefaults] stringForKey:@"messageChat"]];
                        int fontSize = 0;
                        if (IS_IPHONE_X || IS_IPHONE_6) {
                            fontSize = 14;
                        }
                        [viewController presentViewController:[Alerts showNewAlertWithTitle:@"Alerta" andMessage:[NSString stringWithFormat:@"%@", messageChat] titleButton:@"Aceptar" setAcceptBlock:nil btnCancel:NO andSetCancel:nil errorCode:nil whitFontSize:fontSize] animated:YES completion:nil];
                    } else {
                        [self checkChatAvailable:viewController];
                    }
                }
            }*/
        }
    } else {
        [viewController presentViewController:[Alerts showNewAlertWithTitle:@"Alerta" andMessage:@"Error, por favor verifica tu conexión a internet" titleButton:@"Aceptar" setAcceptBlock:^{
            [self.navigationController popViewControllerAnimated:YES];
        } btnCancel:NO andSetCancel:nil errorCode:nil whitFontSize:0] animated:YES completion:nil];
    }
}

- (UIViewController *) buildUI {
    [[ZDKChat instance] setConfiguration: [self chatAPIConfiguration]];
    NSError *error = nil;
    NSArray *engines = @[(id <ZDKEngine>) [ZDKChatEngine engineAndReturnError:&error],
                         (id <ZDKEngine>) [ZDKAnswerBotEngine engineAndReturnError:&error]];
    
    
    checkEngine = engines[0];
    
    
    NSArray<id<ZDKConfiguration>> *configs = @[[self messagingConfiguration], [self chatConfiguration]];
    
    return [[ZDKMessaging instance] buildUIWithEngines:engines configs:configs error:&error];
}

- (ZDKChatAPIConfiguration *) chatAPIConfiguration {
    ZDKChatAPIConfiguration *config = [ZDKChatAPIConfiguration new];
    config.departmentName = @"ColaborAPP";
    [config setDepartmentName: @"ColaborAPP"];
    Colaborador *colaborador = [Colaborador sharedInstance];
    NSString *email = [NSString stringWithFormat:@"%@", colaborador.email];
    NSString *name = [NSString stringWithFormat:@"%@", colaborador.name];
    
//    config.visitorInfo = [[ZDKVisitorInfo alloc] initWithName:name email:email phoneNumber:@""];
    NSString *employNumber = [NSString stringWithFormat:@"%d", colaborador.cliente];
    NSString *puesto = [NSString stringWithFormat:@"%@", colaborador.NombrePuesto];
    NSString *centro = [NSString stringWithFormat:@"%d", colaborador.Centro];
    NSString *deviceName;
    struct utsname systemInfo;
    uname(&systemInfo);
    deviceName = [NSString stringWithCString:systemInfo.machine encoding:NSUTF8StringEncoding];
    NSString *currSysVer = [[UIDevice currentDevice] systemVersion];
    NSString *versionApp = [[[NSBundle mainBundle] infoDictionary] objectForKey:@"CFBundleShortVersionString"];
    //departmenSting:Departamento de ColaborAPP
    //employBumber: Numero de empleado
    //puesto: Descripción del puesto
    //centro: No. de Centro
    //deviceName: Nombre del dispositivo
    //currSysVer: Versión de iOS del dispositivo
    //versionApp: Versión de la ColaborApp
//    [ZDKChat.profileProvider setVisitorInfo:visitorInfo completion:^(ZDKVisitorInfo * _Nullable complete, NSError * _Nullable error) {
//        [ZDKChat.profileProvider addTags:@[departmentString, employNumber, puesto, centro, deviceName, [NSString stringWithFormat:@"iOS version: %@", currSysVer], [NSString stringWithFormat:@"App version: %@", versionApp]] completion:nil];
//    }];
    [config setTags:@[departmentString, employNumber, puesto, centro, deviceName, [NSString stringWithFormat:@"iOS version: %@", currSysVer], [NSString stringWithFormat:@"App : %@", versionApp]]];
    ZDKVisitorInfo *visitorInfo = [[ZDKVisitorInfo alloc] initWithName:[NSString stringWithFormat:@"%@ Departamento:%@ No.Empleado:%@ Puesto:%@ Centro:%@ Dispositivo:%@, Versión sistema:%@, Versión: App:%@,", name, departmentString, employNumber, puesto, centro, deviceName, [NSString stringWithFormat:@"iOS %@", currSysVer], [NSString stringWithFormat:@"App : %@", versionApp]] email:email phoneNumber:@""];
    [config setVisitorInfo:visitorInfo];
//    [ZDKChat.profileProvider addTags:@[departmentString, employNumber, puesto, centro, deviceName, [NSString stringWithFormat:@"iOS version: %@", currSysVer], [NSString stringWithFormat:@"App version: %@", versionApp]] completion:^(NSArray *_Nullable array, NSError * _Nullable error) {
//        if (array.count > 0) {
//            //NSLog(@"tags add");
//        }
//    }];
    
    
    return config;
}

- (ZDKMessagingConfiguration *) messagingConfiguration {
    ZDKMessagingConfiguration *config = [ZDKMessagingConfiguration new];
    config.name = @"Coppel";
    return config;
}

- (ZDKChatConfiguration *) chatConfiguration {
    ZDKChatConfiguration *config = [ZDKChatConfiguration new];
    config.isAgentAvailabilityEnabled = YES;
    config.isPreChatFormEnabled = YES;
    config.isChatTranscriptPromptEnabled = YES;
    ZDKChatFormConfiguration *formConfiguration = [[ZDKChatFormConfiguration alloc] initWithName:ZDKFormFieldStatusHidden email:ZDKFormFieldStatusHidden phoneNumber:ZDKFormFieldStatusOptional department:ZDKFormFieldStatusHidden];
    config.preChatFormConfiguration =  formConfiguration;
    return config;
}

- (void) presentModally:(UIViewController *)vc {
    [checkEngine isConversationOngoing:^(BOOL succeeded) {
        if (succeeded) {
            [[NSUserDefaults standardUserDefaults] setObject:@"YES" forKey:@"chatActive"];
            [[NSUserDefaults standardUserDefaults] synchronize];
            [delegate onGoingChat:YES];
        } else {
            [delegate onGoingChat:NO];
            [[NSUserDefaults standardUserDefaults] setObject:@"NO" forKey:@"chatActive"];
            [[NSUserDefaults standardUserDefaults] synchronize];
        }
    }];
    [ZDKChat initializeWithAccountKey:@"FLDK1SpI6rKFFSCI9IyanuCN0lmq0d9k" appId:@"348147183056613377" queue:dispatch_get_main_queue()];
    UIViewController *viewController = [self buildUI];
    viewController.navigationItem.leftBarButtonItem = [[UIBarButtonItem alloc] initWithImage:[UIImage imageNamed:@"iconBackWhite"] style:UIBarButtonItemStylePlain target:vc action:@selector(dissmissModal)];
    
    [viewController.navigationController.navigationBar setTitleTextAttributes:@{ NSForegroundColorAttributeName : [UIColor whiteColor] }];
    viewController.navigationController.navigationBar.titleTextAttributes = @{ NSForegroundColorAttributeName : [UIColor whiteColor] };
     viewController.navigationItem.leftBarButtonItem.tintColor = [UIColor whiteColor];
    [[UINavigationBar appearance] setBarTintColor: [UIColor colorWithRed:43.0/255.0 green:89.0/255.0 blue:156.0/255.0 alpha:1.0]];
    [[UINavigationBar appearance] setTintColor:[UIColor whiteColor]];
    UINavigationController *chatController = [[UINavigationController alloc] init];
    [chatController addChildViewController:viewController];
    chatController.modalPresentationStyle = UIModalPresentationFullScreen;
    
    CATransition *transition = [CATransition animation];
    transition.duration = 0.35;
    transition.timingFunction =
    [CAMediaTimingFunction functionWithName:kCAMediaTimingFunctionEaseInEaseOut];
    transition.type = kCATransitionMoveIn;
    transition.subtype = kCATransitionFromRight;
    UIView *containerView = vc.view.window;
    [containerView.layer addAnimation:transition forKey:nil];
    [vc presentViewController:chatController animated:NO completion:nil];
}

-(void)dissmissModal {
    [checkEngine isConversationOngoing:^(BOOL succeeded) {
        if (succeeded) {
            [[NSUserDefaults standardUserDefaults] setObject:@"YES" forKey:@"chatActive"];
            [[NSUserDefaults standardUserDefaults] synchronize];
            _chatActiveStart = YES;
            [delegate onGoingChat:YES];
        } else {
            if (_chatActiveStart == YES) {
                [[NSUserDefaults standardUserDefaults] setObject:@"NO" forKey:@"chatActive"];
                [[NSUserDefaults standardUserDefaults] synchronize];
                [_timer invalidate];
                _timer = nil;
            }
            [delegate onGoingChat:NO];
        }
    }];
    [self dismissViewControllerAnimated:YES completion:nil];
}

-(void)resetIdentity {
    [ZDKChat.instance resetIdentity:^{
        [[NSUserDefaults standardUserDefaults] setObject:@"NO" forKey:@"chatActive"];
        [[NSUserDefaults standardUserDefaults] synchronize];
    }];
}

-(void)checkChat {
//    ZDKObservationToken *token = [ZDKChat.chatProvider observeChatState:^(ZDKChatState *chatState) {
//        // Handle chatState updates
//        if (chatState.isChatting) {
//            [[NSUserDefaults standardUserDefaults] setObject:@"YES" forKey:@"chatActive"];
//            [[NSUserDefaults standardUserDefaults] synchronize];
//            _chatActiveStart = YES;
//            [delegate onGoingChat:YES];
//        } else {
//            if (_chatActiveStart == YES) {
//                [[NSUserDefaults standardUserDefaults] setObject:@"NO" forKey:@"chatActive"];
//                [[NSUserDefaults standardUserDefaults] synchronize];
//                _chatEnded = YES;
////                [ZDKChat.chatProvider sendChatRating:ZDKRatingGood completion:nil];
//                [_timer invalidate];
//            } else {
//                if (_count == 10) {
//                    [[NSUserDefaults standardUserDefaults] setObject:@"NO" forKey:@"chatActive"];
//                    [[NSUserDefaults standardUserDefaults] synchronize];
//                    _chatEnded = YES;
//                    [_timer invalidate];
//                    _count = 0;
//                } else {
//                    _count = _count + 1;
//                }
//            }
//            [delegate onGoingChat:NO];
//        }
//    }];
//
//    if (_chatEnded == YES) {
//        [token cancel];
//    }
    
//    ZDKObservationToken *token = [ZDKChat.connectionProvider observeConnectionStatus:^(enum ZDKConnectionStatus status) {
//        switch (status) {
//            case ZDKConnectionStatusConnected:
//                break;
//            case ZDKConnectionStatusDisconnected:
//                break;
//            default:
//            break;
//
//        }
//    }];
    [checkEngine isConversationOngoing:^(BOOL succeeded) {
        if (succeeded) {
            [[NSUserDefaults standardUserDefaults] setObject:@"YES" forKey:@"chatActive"];
            [[NSUserDefaults standardUserDefaults] setObject:@"YES" forKey:@"onGoingChat"];
            _chatActiveStart = YES;
            [delegate onGoingChat:YES];
        } else {
            [ZDKChat.chatProvider endChat:^(BOOL didEndChat, NSError *error) {
                if (didEndChat) {
                    // The chat was successfully ended
                    [delegate onGoingChat:NO];
                    [[NSUserDefaults standardUserDefaults] setObject:@"NO" forKey:@"onGoingChat"];
                    [[NSUserDefaults standardUserDefaults] setObject:@"NO" forKey:@"chatActive"];
                    [[NSUserDefaults standardUserDefaults] synchronize];
                    [_timer invalidate];
                    _timer = nil;
                    _count = 0;
                }}];
            if (_chatActiveStart == YES) {
                [[NSUserDefaults standardUserDefaults] setObject:@"NO" forKey:@"onGoingChat"];
                [[NSUserDefaults standardUserDefaults] setObject:@"NO" forKey:@"chatActive"];
                [[NSUserDefaults standardUserDefaults] synchronize];
                [delegate onGoingChat:NO];
                [_timer invalidate];
                _timer = nil;
            } else {
                if (_count == 10) {
                    [delegate onGoingChat:NO];
                    [[NSUserDefaults standardUserDefaults] setObject:@"NO" forKey:@"onGoingChat"];
                    [[NSUserDefaults standardUserDefaults] setObject:@"NO" forKey:@"chatActive"];
                    [[NSUserDefaults standardUserDefaults] synchronize];
                    [_timer invalidate];
                    _timer = nil;
                    _count = 0;
                } else {
                    _count = _count + 1;
                    [[NSUserDefaults standardUserDefaults] setObject:@"NO" forKey:@"chatActive"];
                    [[NSUserDefaults standardUserDefaults] synchronize];
                }
            }
            [delegate onGoingChat:NO];
        }
    }];
}

-(void)closeChatWithAnimation:(UIViewController *)vc {
    CATransition *transition = [CATransition animation];
    transition.duration = 0.35;
    transition.timingFunction =
    [CAMediaTimingFunction functionWithName:kCAMediaTimingFunctionEaseInEaseOut];
    transition.type = kCATransitionMoveIn;
    transition.subtype = kCATransitionFromLeft;

    UIView *containerView = vc.view.window;
    [containerView.layer addAnimation:transition forKey:nil];
    [vc dismissViewControllerAnimated:NO completion:nil];
}

- (NSInteger)obtenerDiaDeLaSemana {
    NSCalendar *calendar = [NSCalendar currentCalendar];
    NSDate *hoy = [NSDate date]; // Esto representa la fecha actual.

    // Configura el calendario para que la semana comience en domingo.
    calendar.firstWeekday = 1;

    NSDateComponents *components = [calendar components:NSCalendarUnitWeekday fromDate:hoy];
    NSInteger diaDeLaSemana = [components weekday];

    return diaDeLaSemana;
}
-(NSDictionary *)obtenerConfiguracionPorDia {
    NSDictionary *config =  [[NSUserDefaults standardUserDefaults] dictionaryForKey:@"ZENDEX_HORARIO_CONFIG"];
    NSString *key = [NSString stringWithFormat:@"dia_%ld", (long)[self obtenerDiaDeLaSemana]];
    NSDictionary *dayConfig = config[key];
    return dayConfig;
}

-(void)checkChatAvailable: (UIViewController *)vc {
    BOOL isActivo = NO;
    NSString *employNumber = [NSString stringWithFormat:@"%d", [Colaborador sharedInstance].cliente];
    NSDictionary *data = [self obtenerConfiguracionPorDia];
    NSNumber *clv_activo = (NSNumber *)data[@"clv_activo"];
    NSString *inicio = data[@"inicio"];
    NSString *fin = data[@"fin"];
    NSString *messageChat = data[@"mensaje"];
    int fontSize = 0;
    if (IS_IPHONE_X || IS_IPHONE_6) {
        fontSize = 14;
    }

    if([clv_activo intValue]  == 1){
        
        NSDate *fechaActual = [NSDate date];
        NSDateFormatter* extrarFecha = [[NSDateFormatter alloc] init];
        [extrarFecha setDateFormat:@"yyyy-MM-dd"];
       
        NSString *Input_Date_inicio =[NSString stringWithFormat:@"%@ %@",[extrarFecha stringFromDate:fechaActual],inicio];
        NSString *Input_Date_fin =[NSString stringWithFormat:@"%@ %@",[extrarFecha stringFromDate:fechaActual],fin];
        NSDateFormatter *dateFormatter = [[NSDateFormatter alloc] init];
        [dateFormatter setDateFormat:@"yyyy-MM-dd HH:mm:ss"];
        NSDate * Format_date_inicio = [dateFormatter dateFromString:Input_Date_inicio];
        NSDate * Format_date_fin = [dateFormatter dateFromString:Input_Date_fin];
   
        NSString *Change_date_inicio = [dateFormatter stringFromDate:Format_date_inicio];
        NSString *Change_date_fin = [dateFormatter stringFromDate:Format_date_fin];
        NSString *fech2 = [dateFormatter stringFromDate:fechaActual];
        ////NSLog(@"Final Change Date :-  %@ - %@ -- %@",Change_date_inicio,Change_date_fin, fech2);
        

        NSComparisonResult inicioElDia = [Format_date_inicio compare:fechaActual];
        NSComparisonResult FinalizoELDia = [Format_date_fin compare:fechaActual];
        
        if (inicioElDia == NSOrderedAscending && FinalizoELDia == NSOrderedDescending) {
            ////NSLog(@"Estamos en horario activo.");
            isActivo = YES;
        }else if(inicioElDia == NSOrderedSame || FinalizoELDia == NSOrderedSame){
            ////NSLog(@"Estamos en horario activo.");
            isActivo = YES;
        }else{
           // //NSLog(@"NO estamos en horario activo.");
        }
        
        // Compara las dos fechas
  
        if (isActivo) {
            [self presentModally:vc];
        } else {
            NSString *checkOnChat = [NSString stringWithFormat:@"%@", [[NSUserDefaults standardUserDefaults] stringForKey:@"onGoingChat"]];
            if ([checkOnChat isEqualToString:@"YES"]) {
                [[NSUserDefaults standardUserDefaults] setObject:@"NO" forKey:@"chatRestingOn"];
                [[NSUserDefaults standardUserDefaults] setObject:@"YES" forKey:@"checkService"];
            } else {
                [vc presentViewController:[Alerts showNewAlertWithTitle:@"Alerta" andMessage:[NSString stringWithFormat:@"%@", messageChat] titleButton:@"Aceptar" setAcceptBlock:nil btnCancel:NO andSetCancel:nil errorCode:nil whitFontSize:fontSize] animated:YES completion:nil];
            }
        }
    }else{
        [vc presentViewController:[Alerts showNewAlertWithTitle:@"Alerta" andMessage:[NSString stringWithFormat:@"%@", messageChat] titleButton:@"Aceptar" setAcceptBlock:nil btnCancel:NO andSetCancel:nil errorCode:nil whitFontSize:fontSize] animated:YES completion:nil];
    }
}
-(BOOL)checkTimeFormat
{
    // Crea un objeto NSDateFormatter
    NSDateFormatter *dateFormatter = [[NSDateFormatter alloc] init];

    // Configura el estilo de hora
    [dateFormatter setDateStyle:NSDateFormatterNoStyle];
    [dateFormatter setTimeStyle:NSDateFormatterShortStyle];

    // Obtiene la cadena de hora actual en el formato configurado
    NSString *cadenaHora = [dateFormatter stringFromDate:[NSDate date]];

    // Verifica si la cadena de hora contiene "AM" o "PM"
    BOOL formato12Horas = ([cadenaHora rangeOfString:@"AM"].location != NSNotFound) || ([cadenaHora rangeOfString:@"a.m."].location != NSNotFound) || ([cadenaHora rangeOfString:@"PM"].location != NSNotFound)||([cadenaHora rangeOfString:@"p.m."].location != NSNotFound);

    if (formato12Horas) {
        ////NSLog(@"El dispositivo está configurado en formato de 12 horas.");
    } else {
        ////NSLog(@"El dispositivo está configurado en formato de 24 horas.");
    }
    return formato12Horas;
}
-(BOOL)checkServiceAvailable {
    NSString *getCheckDateString = [NSString stringWithFormat:@"%@", [[NSUserDefaults standardUserDefaults] stringForKey:@"officialDateConvert"]];
    NSDateFormatter *formatter = [[NSDateFormatter alloc] init];
    [formatter setTimeZone:[NSTimeZone systemTimeZone]];
    [formatter setDateFormat:@"yyyy/MM/dd HH:mm:ss"];
    NSDate *date = [NSDate date];
    NSString *actualDateString = [formatter stringFromDate:date];
    NSDateFormatter* formatterUtc = [[NSDateFormatter alloc] init];
    [formatterUtc setDateFormat:@"yyyy/MM/dd HH:mm:ss"];
    [formatterUtc setTimeZone:[NSTimeZone timeZoneForSecondsFromGMT:0]];
    NSDate *dateFromCheckString = [formatterUtc dateFromString:getCheckDateString];
    NSDate *actualDate = [formatterUtc dateFromString:actualDateString];
    if (dateFromCheckString == nil) {
        [[NSUserDefaults standardUserDefaults] setObject:@"YES" forKey:@"checkService"];
        [[NSUserDefaults standardUserDefaults] setObject:@"NO" forKey:@"chatRestingOn"];
        [[NSUserDefaults standardUserDefaults] synchronize];
        return NO;
    } else {
        NSString *chatResting = [NSString stringWithFormat:@"%@", [[NSUserDefaults standardUserDefaults] stringForKey:@"chatRestingOn"]];
        if (([dateFromCheckString compare:actualDate] == NSOrderedDescending)) {
            if ([chatResting isEqualToString:@"YES"]) {
                [[NSUserDefaults standardUserDefaults] setObject:@"YES" forKey:@"checkService"];
                [[NSUserDefaults standardUserDefaults] synchronize];
                return  NO;
            } else {
                ////NSLog(@"date1 is later than date2");
                [[NSUserDefaults standardUserDefaults] setObject:@"NO" forKey:@"chatRestingOn"];
                [[NSUserDefaults standardUserDefaults] synchronize];
                return YES;
            }
        } else if ([dateFromCheckString compare:actualDate] == NSOrderedAscending) {
            [[NSUserDefaults standardUserDefaults] setObject:@"YES" forKey:@"checkService"];
            [[NSUserDefaults standardUserDefaults] setObject:@"NO" forKey:@"chatRestingOn"];
            [[NSUserDefaults standardUserDefaults] synchronize];
            ////NSLog(@"date1 is earlier than date2");
            return NO;
        } else {
            ////NSLog(@"dates are the same");
            return YES;
        }
    }
}

- (BOOL)connected:(UIViewController*)vc {
    //SE REVISA CONEXIÓN A INTERNET
    Reachability *reach = [Reachability reachabilityForInternetConnection];
    
    if ([reach currentReachabilityStatus]) {
        return YES;
    } else {
        return NO;
    }
}

@end
