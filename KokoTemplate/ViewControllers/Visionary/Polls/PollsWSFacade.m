//
//  PollsWSFacade.m
//  KokoTemplate
//
//  Created by Sergio on 3/17/20.
//  Copyright © 2020 Kokonut. All rights reserved.
//

#import "PollsWSFacade.h"
#import "ConfiguracionEndPointsStatic.h"
#import "FirebaseRC.h"
@implementation PollsWSFacade

//CODIGO PARA LLAMAR AL SERVICIO DE ENCUESTAS

+ (void)pollsServices:(NSString *)employeNumber option:(NSString *)optionNumber answers:(NSMutableArray*)answers successBlock:(ResponseBlock)onSuccess errorBlock:(ResponseBlock)onError {
    
    NSString *urlFirebase = [NSString stringWithFormat:@"%@%@", URL_MAIN, ENDPOINT_ENCUESTAS];
    NSURL *url = [NSURL URLWithString:[NSString stringWithFormat:@"%@",urlFirebase]];
    
    
    NSMutableURLRequest *request = [NSMutableURLRequest requestWithURL:url];
    [request setHTTPMethod:@"POST"];
    NSString *accept = @"application/json";
    [request addValue:accept forHTTPHeaderField:@"Content-Type"];
    
    NSMutableDictionary *RequestDict = [[NSMutableDictionary alloc] init];
    [RequestDict setObject:[NSNumber numberWithInteger:[employeNumber intValue]]  forKey:@"num_empleado"];
    [RequestDict setObject:[NSNumber numberWithInteger:[optionNumber intValue]]  forKey:@"clv_opcion"];
    
    //SE VALIDAN OPCIONES PARA AGREGAR AL SERVICIO
    
    if (answers.count != 0) {
        [RequestDict setObject:answers forKey:@"dataForm"];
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
