//
//  GasNewWSFacade.m
//  KokoTemplate
//
//  Created by Sergio on 10/8/18.
//  Copyright © 2018 Kokonut. All rights reserved.
//

#import "GasNewWSFacade.h"
#import "ConfiguracionEndPointsStatic.h"
@implementation GasNewWSFacade

//CODIGO PARA LLAMAR AL SERVICIO DE COMPROBANTE DE NOMINA - GASOLINA

+(void) gasDetail:(UserPayrollRequest*) data successBlock:(ResponseBlock)onSuccess errorBlock:(ResponseBlock)onError{
    // Request build based on parameters data
    NSString *urlFirebase = [NSString stringWithFormat:@"%@%@", URL_MAIN, ENDPOINT_GAS];
    
    NSURL *url = [NSURL URLWithString:urlFirebase];
    NSMutableURLRequest *request = [NSMutableURLRequest requestWithURL:url];
    [request setHTTPMethod:@"POST"];
    NSString *accept = @"application/json";
    [request addValue:accept forHTTPHeaderField:@"Content-Type"];
    
    NSMutableDictionary *RequestDict = [[NSMutableDictionary alloc] init];
    [RequestDict setObject:data.num_empleado forKey:@"num_empleado"];
    [RequestDict setObject:data.correo forKey:@"correo"];
    [RequestDict setObject:data.tipo_Constancia forKey:@"tipo_Constancia"];
    [RequestDict setObject:data.solicitud forKey:@"opcion"];
    [RequestDict setObject:data.opcionEnvio forKey:@"opcionEnvio"];
    [RequestDict setObject:data.fecha forKey:@"fecha"];
    [RequestDict setObject:data.datos forKey:@"datos"];
    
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
