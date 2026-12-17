//
//  WorkerRequestWSFacade.m
//  KokoTemplate
//
//  Created by Sergio on 4/11/19.
//  Copyright © 2019 Kokonut. All rights reserved.
//

#import "WorkerRequestWSFacade.h"
#import "ConfiguracionEndPointsStatic.h"
@implementation WorkerRequestWSFacade

//CODIGO PARA LLAMAR AL SERVICIO DE GASTOS DE VIAJE COLABORADOR

+ (void)workersRequests:(NSString *)employeNumber option:(NSString *)optionNumber month:(NSString *)monthCode requestCode:(NSString *)requestCode controlCode:(NSString *)controlCode successBlock:(ResponseBlock)onSuccess errorBlock:(ResponseBlock)onError {
    
    NSString *urlFirebase = @"";
    
     if ([optionNumber intValue] >= 1 && [optionNumber intValue] <= 5) {
         urlFirebase = [NSString stringWithFormat:@"%@%@", URL_MAIN, ENDPOINT_TRAVEL_EXPENSES_COLABORATOR];
     } else if ([optionNumber intValue] >= 6 && [optionNumber intValue] <= 10) {
         urlFirebase = [NSString stringWithFormat:@"%@%@", URL_MAIN, ENDPOINT_TRAVEL_EXPENSES_GTE];
     }

    
    NSURL *url = [NSURL URLWithString:[NSString stringWithFormat:@"%@",urlFirebase]];
    
    
    NSMutableURLRequest *request = [NSMutableURLRequest requestWithURL:url];
    [request setHTTPMethod:@"POST"];
    NSString *accept = @"application/json";
    [request addValue:accept forHTTPHeaderField:@"Content-Type"];
    
    //SE VALIDAN OPCIONES PARA AGREGAR AL SERVICIO
    
    NSMutableDictionary *RequestDict = [[NSMutableDictionary alloc] init];
    if ([employeNumber containsString:@","]) {
        [RequestDict setObject:employeNumber forKey:@"num_empleado"];
    } else {
        [RequestDict setObject:[NSNumber numberWithInteger:[employeNumber intValue]]  forKey:@"num_empleado"];
    }
    [RequestDict setObject:[NSNumber numberWithInteger:[optionNumber intValue]]  forKey:@"opcion"];
    
    if (monthCode != nil) {
        [RequestDict setObject:[NSNumber numberWithInteger:[monthCode intValue]] forKey:@"clv_mes"];
    }
    
    if (requestCode != nil) {
        [RequestDict setObject:[NSNumber numberWithInteger:[requestCode intValue]] forKey:@"clv_solicitud"];
    }
    
    if (controlCode != nil) {
        [RequestDict setObject:[NSNumber numberWithInteger:[controlCode intValue]] forKey:@"clv_control"];
    }
    
    if([NSJSONSerialization isValidJSONObject:RequestDict])
    {
        // Convert the JSON object to NSData
        NSData * httpBodyData = [NSJSONSerialization dataWithJSONObject:RequestDict options:0 error:nil];
        // set the http body
        [request setHTTPBody:httpBodyData];
    }
    
    [WSCaller executeServiceWithRequest:request successBlock:onSuccess errorBlock:onError];
}

@end
