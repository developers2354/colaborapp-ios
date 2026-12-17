//
//  ManagerRequestWSFacade.m
//  KokoTemplate
//
//  Created by Sergio on 4/11/19.
//  Copyright © 2019 Kokonut. All rights reserved.
//

#import "ManagerRequestWSFacade.h"
#import "ConfiguracionEndPointsStatic.h"
@implementation ManagerRequestWSFacade

//CODIGO PARA LLAMAR AL SERVICIO DE GASTOS DE VIAJE GERENTE

+ (void)managerRequests:(NSString *)employeNumber option:(NSString *)optionNumber workersName:(NSString *)workersName centerNumber:(NSString *)centerNumber statusCode:(NSString *)statusCode requestCode:(NSString *)requestCode successBlock:(ResponseBlock)onSuccess errorBlock:(ResponseBlock)onError {
    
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
    
    NSMutableDictionary *RequestDict = [[NSMutableDictionary alloc] init];
    [RequestDict setObject:[NSNumber numberWithInteger:[employeNumber intValue]]  forKey:@"num_empleado"];
    [RequestDict setObject:[NSNumber numberWithInteger:[optionNumber intValue]]  forKey:@"opcion"];
    
    //SE VALIDAN OPCIONES PARA AGREGAR AL SERVICIO
    
    if (workersName != nil) {
        [RequestDict setObject:workersName forKey:@"nom_empleado"];
    }
    
    if (centerNumber != nil) {
        [RequestDict setObject:[NSNumber numberWithInteger:[centerNumber intValue]] forKey:@"num_centro"];
    }
    
    if (statusCode != nil) {
        [RequestDict setObject:[NSNumber numberWithInteger:[statusCode intValue]] forKey:@"clv_estatus"];
    }
    
    if (requestCode != nil) {
        [RequestDict setObject:[NSNumber numberWithInteger:[requestCode intValue]] forKey:@"clv_solicitud"];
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


//CODIGO PARA LLAMAR AL SERVICIO DE GASTOS DE VIAJE GERENTE AUTORIZAR

+ (void)managerAuthorization:(NSString *)employeNumber option:(NSString *)optionNumber statusCode:(NSString *)statusCode requestCode:(NSString *)requestCode managerNumber:(NSString *)managerNumber controlNumber:(NSString *)controlNumber comments:(NSString *)comments rejectComment:(NSString *)rejectComment ammountAirPlane:(NSString *)ammountAirPlane ammountTravel:(NSString *)ammountTravel ammountLodging:(NSString *)ammountLodging ammountFood:(NSString *)ammountFood ammountTaxi:(NSString *)ammountTaxi ammountLaundry:(NSString *)ammountLaundry ammountOthers:(NSString *)ammountOthers ammountTotal:(NSString *)ammountTotal typeCode:(NSString *)typeCode managerCapture:(NSMutableArray*)managerCapture successBlock:(ResponseBlock)onSuccess errorBlock:(ResponseBlock)onError {
    
    NSString *urlFirebase = @"";
    
    NSNumberFormatter *f = [[NSNumberFormatter alloc] init];
    f.numberStyle = NSNumberFormatterDecimalStyle;
    
     if ([optionNumber intValue] >= 1 && [optionNumber intValue] <= 5) {
         urlFirebase = [NSString stringWithFormat:@"%@%@", URL_MAIN, ENDPOINT_TRAVEL_EXPENSES_COLABORATOR];
     } else if ([optionNumber intValue] >= 6 && [optionNumber intValue] <= 10) {
         urlFirebase = [NSString stringWithFormat:@"%@%@", URL_MAIN, ENDPOINT_TRAVEL_EXPENSES_GTE];
     }
     
    /* if ([optionNumber intValue] >= 1 && [optionNumber intValue] <= 5) {
         urlFirebase = @"http://192.168.133.70:8080/v1/gastosdeviaje/colaborador";
     } else if ([optionNumber intValue] >= 6 && [optionNumber intValue] <= 10) {
         urlFirebase = [NSString stringWithFormat:@"%@%@", URL_MAIN, ENDPOINT_TRAVEL_EXPENSES_GTE];
     }*/
    
    NSURL *url = [NSURL URLWithString:[NSString stringWithFormat:@"%@",urlFirebase]];
    
    
    NSMutableURLRequest *request = [NSMutableURLRequest requestWithURL:url];
    [request setHTTPMethod:@"POST"];
    NSString *accept = @"application/json";
    [request addValue:accept forHTTPHeaderField:@"Content-Type"];
    
    NSMutableDictionary *RequestDict = [[NSMutableDictionary alloc] init];
    [RequestDict setObject:[NSNumber numberWithInteger:[employeNumber intValue]]  forKey:@"num_empleado"];
    [RequestDict setObject:[NSNumber numberWithInteger:[optionNumber intValue]]  forKey:@"opcion"];
    
    //SE VALIDAN OPCIONES PARA AGREGAR AL SERVICIO
    
    if (managerNumber != nil) {
        [RequestDict setObject:[NSNumber numberWithInteger:[managerNumber intValue]] forKey:@"num_gerente"];
    }
    
    if (requestCode != nil) {
        [RequestDict setObject:[NSNumber numberWithInteger:[requestCode intValue]] forKey:@"clv_solicitud"];
    }
    
    if (controlNumber != nil) {
        [RequestDict setObject:[NSNumber numberWithInteger:[controlNumber intValue]] forKey:@"num_control"];
    }
    
    if (statusCode != nil) {
        [RequestDict setObject:[NSNumber numberWithInteger:[statusCode intValue]] forKey:@"clv_estatus"];
    }
    
    if (comments != nil) {
        [RequestDict setObject:comments forKey:@"des_observaciones"];
    }
    
    if (rejectComment != nil) {
        [RequestDict setObject:rejectComment forKey:@"des_motivoRechazo"];
    }
    
    if (ammountAirPlane != nil) {
        [RequestDict setObject: [f numberFromString:ammountAirPlane] forKey:@"imp_avion"];
    }
    
    if (ammountTravel != nil) {
        [RequestDict setObject:[f numberFromString:ammountTravel] forKey:@"imp_transporte"];
    }
    
    if (ammountLodging != nil) {
        [RequestDict setObject:[f numberFromString:ammountLodging] forKey:@"imp_hospedaje"];
    }
    
    if (ammountFood != nil) {
        [RequestDict setObject:[f numberFromString:ammountFood] forKey:@"imp_alimentacion"];
    }
    
    if (ammountTaxi != nil) {
        [RequestDict setObject:[f numberFromString:ammountTaxi] forKey:@"imp_taxi"];
    }
    
    if (ammountLaundry != nil) {
        [RequestDict setObject:[f numberFromString:ammountLaundry] forKey:@"imp_lavanderia"];
    }
    
    if (ammountOthers != nil) {
        [RequestDict setObject:[f numberFromString:ammountOthers] forKey:@"imp_otros"];
    }
    
    if (ammountTotal != nil) {
        [RequestDict setObject:[f numberFromString:ammountTotal] forKey:@"imp_total"];
    }
    
    if (typeCode != nil) {
        [RequestDict setObject:[NSNumber numberWithInteger:[typeCode intValue]] forKey:@"clv_tipo"];
    }
    
    if (managerCapture.count != 0) {
        [RequestDict setObject:managerCapture forKey:@"CapturaGerente"];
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
