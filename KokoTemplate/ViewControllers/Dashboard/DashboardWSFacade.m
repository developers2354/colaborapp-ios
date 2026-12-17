//
//  DashboardWSFacade.m
//  KokoTemplate
//
//  Created by Erick on 18/01/18.
//  Copyright © 2018 Kokonut. All rights reserved.
//

#import "DashboardWSFacade.h"
#import "ConfiguracionEndPointsStatic.h"
#import "FirebaseRC.h"
@implementation DashboardWSFacade

//CODIGO PARA LLAMAR AL SERVICIO DE COLABORADOR EN CASA
+ (void)visionariesRequestsByEmployee:(int)number option:(int)option successBlock:(ResponseBlock)onSuccess errorBlock:(ResponseBlock)onError {
    
    NSString *urlFirebase = [NSString stringWithFormat:@"%@%@", URL_MAINV2, ENDPOINT_HOME];
    NSURL *url = [NSURL URLWithString:[NSString stringWithFormat:@"%@",urlFirebase]];
    
    
    NSMutableURLRequest *request = [NSMutableURLRequest requestWithURL:url];
    [request setHTTPMethod:@"POST"];
    NSString *accept = @"application/json";
    [request addValue:accept forHTTPHeaderField:@"Content-Type"];
    
    NSMutableDictionary *RequestDict = [[NSMutableDictionary alloc] init];
    [RequestDict setObject:[NSString stringWithFormat:@"%d",number] forKey:@"num_empleado"];
    [RequestDict setObject:[NSNumber numberWithInt:option] forKey:@"opcion"];
    
    NSString *version = [FirebaseRC apiVersionForModule:@"clb-home"];
  
    if([NSJSONSerialization isValidJSONObject:RequestDict]){
        // Convert the JSON object to NSData
        NSData * httpBodyData = [NSJSONSerialization dataWithJSONObject:RequestDict options:0 error:nil];
        // set the http body
        [request setHTTPBody:httpBodyData];
        [request addValue:version  forHTTPHeaderField:@"X-Coppel-Version"];
    }
    
    [WSCaller executeServiceWithRequest:request successBlock:onSuccess errorBlock:onError];
    
}

//CODIGO PARA LLAMAR AL SERVICIO DE UNIVERSIDAD

+ (void)collageService:(NSString *)employNumber option:(NSString *)option successBlock:(ResponseBlock)onSuccess errorBlock:(ResponseBlock)onError {
    
    NSString *urlFirebase = [NSString stringWithFormat:@"%@%@", URL_MAIN, ENDPOINT_COLLAGE];
    NSURL *url = [NSURL URLWithString:[NSString stringWithFormat:@"%@",urlFirebase]];
    
    
    NSMutableURLRequest *request = [NSMutableURLRequest requestWithURL:url];
    [request setHTTPMethod:@"POST"];
    NSString *accept = @"application/json";
    [request addValue:accept forHTTPHeaderField:@"Content-Type"];;
    NSMutableDictionary *RequestDict = [[NSMutableDictionary alloc] init];
    if ([option isEqualToString:@"58"]) {
        [RequestDict setObject:[NSNumber numberWithInteger:[employNumber intValue]]  forKey:@"num_empleado"];
        
        [RequestDict setObject:[NSNumber numberWithInteger:[option intValue]]  forKey:@"opcion"];
        
        if([NSJSONSerialization isValidJSONObject:RequestDict])
        {
            // Convert the JSON object to NSData
            NSData * httpBodyData = [NSJSONSerialization dataWithJSONObject:RequestDict options:0 error:nil];
            // set the http body
            [request setHTTPBody:httpBodyData];
        }
        
        [WSCaller executeServiceWithRequest:request successBlock:onSuccess errorBlock:onError];
        
    } 
}


+ (void)vacantsServices:(NSString *)employNumber option:(NSString *)option successBlock:(ResponseBlock)onSuccess errorBlock:(ResponseBlock)onError {
    
    NSString *urlFirebase = [NSString stringWithFormat:@"%@%@", URL_MAIN, ENDPOINT_COLLAGE];
    NSURL *url = [NSURL URLWithString:[NSString stringWithFormat:@"%@",urlFirebase]];
    
    
    NSMutableURLRequest *request = [NSMutableURLRequest requestWithURL:url];
    [request setHTTPMethod:@"POST"];
    NSString *accept = @"application/json";
    [request addValue:accept forHTTPHeaderField:@"Content-Type"];;
    
    NSMutableDictionary *RequestDict = [[NSMutableDictionary alloc] init];
    [RequestDict setObject:[NSNumber numberWithInteger:[employNumber intValue]]  forKey:@"num_empleado"];
    
    [RequestDict setObject:[NSNumber numberWithInteger:[option intValue]]  forKey:@"opcion"];
    
    if([NSJSONSerialization isValidJSONObject:RequestDict])
    {
        // Convert the JSON object to NSData
        NSData * httpBodyData = [NSJSONSerialization dataWithJSONObject:RequestDict options:0 error:nil];
        // set the http body
        [request setHTTPBody:httpBodyData];
    }
    
    [WSCaller executeServiceWithRequest:request successBlock:onSuccess errorBlock:onError];
}

+ (void)checkTokenDateBASS:(ResponseBlock)onSuccess errorBlock:(ResponseBlock)onError {
    
    NSString *urlFirebase = [NSString stringWithFormat:@"%@%@", URL_MAIN, ENDPOINT_LOGIN_APPS];
    NSURL *url = [NSURL URLWithString:[NSString stringWithFormat:@"%@",urlFirebase]];
    
    
    NSMutableURLRequest *request = [NSMutableURLRequest requestWithURL:url];
    [request setHTTPMethod:@"POST"];
    NSString *accept = @"application/json";
    [request addValue:accept forHTTPHeaderField:@"Content-Type"];
   
}

+ (void)checkTokenDate:(ResponseBlock)onSuccess errorBlock:(ResponseBlock)onError {
    
    NSString *urlFirebase = [NSString stringWithFormat:@"%@%@", URL_MAIN, ENDPOINT_LOGIN_APPS];
    NSURL *url = [NSURL URLWithString:[NSString stringWithFormat:@"%@",urlFirebase]];
    
    
    NSMutableURLRequest *request = [NSMutableURLRequest requestWithURL:url];
    [request setHTTPMethod:@"POST"];
    NSString *accept = @"application/json";
    [request addValue:accept forHTTPHeaderField:@"Content-Type"];

}

#pragma mark - Cocrea
//CODIGO PARA LLAMAR AL SERVICIO DE Cocrea

+ (void)cocreaService:(ResponseBlock)onSuccess errorBlock:(ResponseBlock)onError {
    // Request build based on parameters data
    
    NSString *urlFirebase = [NSString stringWithFormat:@"%@%@", URL_MAIN, ENDPOINT_LOGIN_APPS];
    NSURL *url;
    if ([urlFirebase isEqualToString:@""] || [urlFirebase containsString:@"(null)"]) {
        NSError *const error = [NSError errorWithDomain:@"" code:1001 userInfo:@{
            NSLocalizedDescriptionKey : @"No se pudo obtener la configuración requerida"
        }];

        onError(error);
        return;
    } else {
        url = [NSURL URLWithString:[NSString stringWithFormat:@"%@",urlFirebase]];
    }
    
    NSMutableURLRequest *request = [NSMutableURLRequest requestWithURL:url];
    [request setHTTPMethod:@"POST"];
    NSString *accept = @"application/json";
    [request addValue:accept forHTTPHeaderField:@"Content-Type"];
 
    
}

//CODIGO PARA LLAMAR AL SERVICIO DE URL COCREA

+ (void)cocreaURLServices:(NSString *)employNumber option:(NSString *)option successBlock:(ResponseBlock)onSuccess errorBlock:(ResponseBlock)onError {
    
    NSString *urlFirebase = [NSString stringWithFormat:@"%@%@", URL_MAIN, ENDPOINT_COLLAGE];
    NSURL *url = [NSURL URLWithString:[NSString stringWithFormat:@"%@",urlFirebase]];
    
    
    NSMutableURLRequest *request = [NSMutableURLRequest requestWithURL:url];
    [request setHTTPMethod:@"POST"];
    NSString *accept = @"application/json";
    [request addValue:accept forHTTPHeaderField:@"Content-Type"];;
    
    NSMutableDictionary *RequestDict = [[NSMutableDictionary alloc] init];
    [RequestDict setObject:[NSNumber numberWithInteger:[employNumber intValue]]  forKey:@"num_empleado"];
    
    [RequestDict setObject:[NSNumber numberWithInteger:[option intValue]]  forKey:@"opcion"];
    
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
