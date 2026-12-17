//
//  EmploymentLetterMenuWSFacade.m
//  KokoTemplate
//
//  Created by Sergio on 7/24/18.
//  Copyright © 2018 Kokonut. All rights reserved.
//

#import "EmploymentLetterMenuWSFacade.h"
#import "ConfiguracionEndPointsStatic.h"
#import "FirebaseRC.h"

@implementation EmploymentLetterMenuWSFacade

//CODIGO PARA LLAMAR AL SERVICIO DE CARTAS LABORALES

+ (void)employmentLetterWithEmployeeNumber:(NSString *)number successBlock:(ResponseBlock)onSuccess errorBlock:(ResponseBlock)onError {
    NSString *urlFirebase = [NSString stringWithFormat:@"%@%@", URL_MAINV2, ENDPOINT_VALIDARFIRMA];
    NSURL *url = [NSURL URLWithString:[NSString stringWithFormat:@"%@",urlFirebase]];
    
    NSString *apiVersion = [FirebaseRC apiVersionForModule:@"clb-cartas"];

    NSMutableURLRequest *request = [NSMutableURLRequest requestWithURL:url];
    [request setHTTPMethod:@"POST"];
    NSString *accept = @"application/json";
    [request addValue:accept forHTTPHeaderField:@"Content-Type"];
    
    NSMutableDictionary *RequestDict = [[NSMutableDictionary alloc] init];
    [RequestDict setObject:number forKey:@"num_empleado"];
    
    if([NSJSONSerialization isValidJSONObject:RequestDict])
    {
        // Convert the JSON object to NSData
        NSData * httpBodyData = [NSJSONSerialization dataWithJSONObject:RequestDict options:0 error:nil];
        // set the http body
        [request addValue:apiVersion forHTTPHeaderField:@"X-Coppel-Version"];

        [request setHTTPBody:httpBodyData];
    }
    
    [WSCaller executeServiceWithRequest:request successBlock:onSuccess errorBlock:onError];
}

@end
