//
//  LetterDetailWSFacade.m
//  KokoTemplate
//
//  Created by Sergio on 7/31/18.
//  Copyright © 2018 Kokonut. All rights reserved.
//

#import "LetterDetailWSFacade.h"
#import "ConfiguracionEndPointsStatic.h"
#import "FirebaseRC.h"

@implementation LetterDetailWSFacade

+(void)employmentLetterWithEmployeeNumber:(NSString *)number letterType:(NSString *)type successBlock:(ResponseBlock)onSuccess errorBlock:(ResponseBlock)onError {
    
    NSString *apiVersion = [FirebaseRC apiVersionForModule:@"clb-cartas"];
        NSString *urlFirebase = @"";
        
        urlFirebase = [NSString stringWithFormat:@"%@%@", URL_MAINV2, ENDPOINT_CARTASCONFIG];
    NSURL *url = [NSURL URLWithString:[NSString stringWithFormat:@"%@",urlFirebase]];
    

    NSMutableURLRequest *request = [NSMutableURLRequest requestWithURL:url];
    [request setHTTPMethod:@"POST"];
    NSString *accept = @"application/json";
    [request addValue:accept forHTTPHeaderField:@"Content-Type"];
    [request addValue:apiVersion forHTTPHeaderField:@"X-Coppel-Version"];

    
    NSMutableDictionary *RequestDict = [[NSMutableDictionary alloc] init];
    [RequestDict setObject:number forKey:@"num_empleado"];
    [RequestDict setObject:[NSNumber numberWithInteger:[type intValue]] forKey:@"tipo_carta"];
    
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
