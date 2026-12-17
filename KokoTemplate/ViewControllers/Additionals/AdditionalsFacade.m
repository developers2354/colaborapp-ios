//
//  AdditionalsFacade.m
//  KokoTemplate
//
//  Created by Sergio on 01/03/21.
//  Copyright © 2021 Kokonut. All rights reserved.
//

#import "AdditionalsFacade.h"
#import "ConfiguracionEndPointsStatic.h"
#import "FirebaseRC.h"
@implementation AdditionalsFacade

+ (void)additionalsService:(NSString *)number option:(int)option successBlock:(ResponseBlock)onSuccess errorBlock:(ResponseBlock)onError {
    
    NSString *urlFirebase = [NSString stringWithFormat:@"%@%@", URL_MAINV2, ENDPOINT__ADDITIONALS];
    NSURL *url = [NSURL URLWithString:[NSString stringWithFormat:@"%@",urlFirebase]];
    
    
    NSMutableURLRequest *request = [NSMutableURLRequest requestWithURL:url];
    [request setHTTPMethod:@"POST"];
    NSString *accept = @"application/json";
    [request addValue:accept forHTTPHeaderField:@"Content-Type"];
    
    NSString *apiVersion = [FirebaseRC apiVersionForModule:@"clb-perfil"];
    [request addValue:apiVersion forHTTPHeaderField:@"X-Coppel-Version"];
    
    NSMutableDictionary *RequestDict = [[NSMutableDictionary alloc] init];
    [RequestDict setObject:[NSNumber numberWithInt:[number intValue]] forKey:@"num_empleado"];
    [RequestDict setObject:[NSNumber numberWithInt:option] forKey:@"clv_opcion"];
    
    if([NSJSONSerialization isValidJSONObject:RequestDict]){
        // Convert the JSON object to NSData
        NSData * httpBodyData = [NSJSONSerialization dataWithJSONObject:RequestDict options:0 error:nil];
        // set the http body
        [request setHTTPBody:httpBodyData];
        [request addValue:apiVersion forHTTPHeaderField:@"X-Coppel-Version"];
    }
    
    [WSCaller executeServiceWithRequest:request successBlock:onSuccess errorBlock:onError];
    
}

@end
