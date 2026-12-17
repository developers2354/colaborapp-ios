//
//  GeneralTimerWSFacade.m
//  KokoTemplate
//
//  Created by Sergio on 13/11/20.
//  Copyright © 2020 Kokonut. All rights reserved.
//

#import "GeneralTimerWSFacade.h"
#import "ConfiguracionEndPointsStatic.h"
#import "Colaborador.h"
#import "FirebaseRC.h"

@implementation GeneralTimerWSFacade
//CODIGO PARA ENVIAR EL TIEMPO DE VISITA EN SEGUNDOS

+ (void)metricsService:(NSString *)systemID seconds:(NSString *)seconds accessKey:(NSString *)accessKey successBlock:(ResponseBlock)onSuccess errorBlock:(ResponseBlock)onError {
    NSString *urlFirebase = [NSString stringWithFormat:@"%@%@", URL_MAINV2, ENDPOINT_SECTION_TIME];
    NSURL *url = [NSURL URLWithString:[NSString stringWithFormat:@"%@",urlFirebase]];
   
    
    NSMutableURLRequest *request = [NSMutableURLRequest requestWithURL:url];
    [request setHTTPMethod:@"POST"];
    NSString *accept = @"application/json";
    [request addValue:accept forHTTPHeaderField:@"Content-Type"];;
    
    NSMutableDictionary *RequestDict = [[NSMutableDictionary alloc] init];
    NSString *idUser = [NSString stringWithFormat:@"%d", [Colaborador sharedInstance].cliente];
    NSString *idCentro = [NSString stringWithFormat:@"%d", [Colaborador sharedInstance].Centro];
    NSString *clv_dispositivo = @"0";
    [RequestDict setObject:[NSNumber numberWithInteger:[idUser intValue]]  forKey:@"num_empleado"];
    [RequestDict setObject:[NSNumber numberWithInteger:[idCentro intValue]]  forKey:@"num_centro"];
    [RequestDict setObject:[NSNumber numberWithInteger:[clv_dispositivo intValue]]  forKey:@"clv_dispositivo"];
    [RequestDict setObject:[NSNumber numberWithInteger:[systemID intValue]]  forKey:@"clv_sistema"];
    if (seconds != nil && ![seconds isEqualToString:@"(null)"]) {
        [RequestDict setObject:[NSNumber numberWithInteger:[seconds intValue]]  forKey:@"seg_acceso"];
        [RequestDict setObject:[NSNumber numberWithInteger:[@"1" intValue]]  forKey:@"clv_opcion"];
    } else {
        [RequestDict setObject:[NSNumber numberWithInteger:[@"2" intValue]]  forKey:@"clv_opcion"];
        [RequestDict setObject:[NSNumber numberWithInteger:[accessKey intValue]] forKey:@"clv_acceso"];
    }
    
    NSString *version = [FirebaseRC apiVersionForModule:@"clb-metricas"];
    
    if([NSJSONSerialization isValidJSONObject:RequestDict])
    {
        // Convert the JSON object to NSData
        NSData * httpBodyData = [NSJSONSerialization dataWithJSONObject:RequestDict options:0 error:nil];
        // set the http body
        [request setHTTPBody:httpBodyData];
        [request addValue:version  forHTTPHeaderField:@"X-Coppel-Version"];
       // NSLog(@"Enviado metricas de uso idUser:%@, systemID:%@, seconds:%@, accessKey:%@", idUser, systemID, seconds, accessKey);
    }
    //onSuccess(@"true");
   
    [WSCaller executeServiceWithRequest:request successBlock:onSuccess errorBlock:onError];
}

@end
