//
//  NoticesWSFacade.m
//  KokoTemplate
//
//  Created by Sergio on 3/17/20.
//  Copyright © 2020 Kokonut. All rights reserved.
//

#import "NoticesWSFacade.h"
#import "ConfiguracionEndPointsStatic.h"
#import "FirebaseRC.h"
@implementation NoticesWSFacade

//CODIGO PARA LLAMAR AL SERVICIO DE COMUNICADOS

+ (void)noticesRequestsByEmployee:(int)number option:(int)option detail_id:(NSString*_Nullable)detail_id access:(NSString *)access successBlock:(ResponseBlock _Nonnull   )onSuccess errorBlock:(ResponseBlock _Nonnull )onError{
    
    NSString *urlFirebase = [NSString stringWithFormat:@"%@%@", URL_MAINV2, ENDPOINT_COMUNICADOS];
    NSURL *url = [NSURL URLWithString:[NSString stringWithFormat:@"%@",urlFirebase]];
    
    
    NSMutableURLRequest *request = [NSMutableURLRequest requestWithURL:url];
    [request setHTTPMethod:@"POST"];
    NSString *accept = @"application/json";
    [request addValue:accept forHTTPHeaderField:@"Content-Type"];
    
    NSMutableDictionary *RequestDict = [[NSMutableDictionary alloc] init];
    [RequestDict setObject:[NSString stringWithFormat:@"%d", number] forKey:@"num_empleado"];
    [RequestDict setObject:[NSNumber numberWithInt:option] forKey:@"opcion"];
  
    //SE VALIDAN OPCIONES PARA AGREGAR AL SERVICIO
    
  if (detail_id != nil) {
     [RequestDict setObject:detail_id forKey:@"idu_avisos"];
  }
    
    if (access != nil) {
        [RequestDict setObject:[NSNumber numberWithInteger:[access intValue]]  forKey:@"opc_acceso"];
    }
    NSString *version = [FirebaseRC apiVersionForModule:@"clb-visionarios"];
    if([NSJSONSerialization isValidJSONObject:RequestDict]){
        // Convert the JSON object to NSData
        NSData * httpBodyData = [NSJSONSerialization dataWithJSONObject:RequestDict options:0 error:nil];
        // set the http body
        [request setHTTPBody:httpBodyData];
        [request addValue:version  forHTTPHeaderField:@"X-Coppel-Version"];
    }
    
    [WSCaller executeServiceWithRequest:request successBlock:onSuccess errorBlock:onError];
    
}

@end
