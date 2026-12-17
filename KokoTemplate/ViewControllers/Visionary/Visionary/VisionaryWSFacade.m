//
//  VisionaryWSFacade.m
//  KokoTemplate
//
//  Created by Sergio on 3/17/20.
//  Copyright © 2020 Kokonut. All rights reserved.
//

#import "VisionaryWSFacade.h"
#import "ConfiguracionEndPointsStatic.h"
#import "FirebaseRC.h"
@implementation VisionaryWSFacade

//CODIGO PARA LLAMAR AL SERVICIO DE VISIONARIOS

+ (void)visionaryServices:(NSString *)employeNumber option:(NSString *)optionNumber iduVideo:(NSString *)iduVideo type:(NSString *)type access:(NSString *)access value:(NSString *)value successBlock:(ResponseBlock)onSuccess errorBlock:(ResponseBlock)onError {
    
    NSString *urlFirebase = [NSString stringWithFormat:@"%@%@", URL_MAINV2, ENDPOINT_VISIONARIOS];
    NSURL *url = [NSURL URLWithString:[NSString stringWithFormat:@"%@",urlFirebase]];
  
    
    NSMutableURLRequest *request = [NSMutableURLRequest requestWithURL:url];
    [request setHTTPMethod:@"POST"];
    NSString *accept = @"application/json";
    [request addValue:accept forHTTPHeaderField:@"Content-Type"];
    
    NSMutableDictionary *RequestDict = [[NSMutableDictionary alloc] init];
    [RequestDict setObject:employeNumber  forKey:@"num_empleado"];
    [RequestDict setObject:[NSNumber numberWithInteger:[optionNumber intValue]]  forKey:@"clv_opcion"];
    
    //SE VALIDAN OPCIONES PARA AGREGAR AL SERVICIO
    
    if (iduVideo != nil) {
        [RequestDict setObject: [NSString stringWithFormat:@"%@",iduVideo]  forKey:@"idu_videos"];
    }
    
    if (type != nil) {
        [RequestDict setObject:[NSNumber numberWithInteger:[type intValue]] forKey:@"clv_tipolog"];
    }
    
    if (access != nil) {
        [RequestDict setObject:[NSNumber numberWithInteger:[access intValue]]  forKey:@"opc_acceso"];
    }
    
    if (value != nil) {
        [RequestDict setObject: [NSString stringWithFormat:@"%@",value] forKey:@"opc_calificar"];
    }
    
    NSString *version = [FirebaseRC apiVersionForModule:@"clb-visionarios"];
    
    if([NSJSONSerialization isValidJSONObject:RequestDict])
    {
        // Convert the JSON object to NSData
        NSData * httpBodyData = [NSJSONSerialization dataWithJSONObject:RequestDict options:0 error:nil];
        // set the http body
        [request setHTTPBody:httpBodyData];
        [request addValue:version  forHTTPHeaderField:@"X-Coppel-Version"];
    }
    
    [WSCaller executeServiceWithRequest:request successBlock:onSuccess errorBlock:onError];
}

@end
