//
//  LoginWSFacade.m
//  KokoTemplate
//
//  Created by Christian on 27/11/17.
//  Copyright © 2017 Kokonut. All rights reserved.
//

#import "LoginWSFacade.h"
#import "ConfiguracionEndPointsStatic.h"
@implementation LoginWSFacade

const NSErrorDomain SampleGraphErrorDomain = (NSErrorDomain)(@"SampleGraphErrorDomain");

#pragma mark - Login
//CODIGO PARA LLAMAR AL SERVICIO DE LOGIN

+(void) loginUserWithData:(UserVO*) data successBlock:(ResponseBlock)onSuccess errorBlock:(ResponseBlock)onError{
    // Request build based on parameters data
    NSString *version = [[[NSBundle mainBundle] infoDictionary] objectForKey:@"CFBundleShortVersionString"];
    NSString *urlFirebase = [NSString stringWithFormat:@"%@%@", URL_MAIN, ENDPOINT_LOGIN];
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
    
    NSMutableDictionary *RequestDict = [[NSMutableDictionary alloc] init];
  
}
//CODIGO PARA OBTENER LA INFORMACION DE MICROSOFT GRAPH
#pragma mark - graph.microsoft.com
+(void)getData:(NSString *)token completionHandler:(void (^)(NSData *, NSError *))completionBlock
{
    NSMutableURLRequest *urlRequest = [NSMutableURLRequest new];
    NSString *urlString =  @"https://graph.microsoft.com/v1.0/me?$select=employeeId,mail,displayName";
    urlRequest.URL = [NSURL URLWithString:urlString];
    urlRequest.HTTPMethod = @"GET";
    urlRequest.allHTTPHeaderFields = @{ @"Authorization" : [NSString stringWithFormat:@"Bearer %@", token] };
    
    NSURLSession *session = [NSURLSession sharedSession];
    
    NSURLSessionDataTask *task =
    [session dataTaskWithRequest:urlRequest
               completionHandler:^(NSData * _Nullable data, NSURLResponse * _Nullable response, NSError * _Nullable error)
     {
         if (error)
         {
             completionBlock(nil, error);
             return;
         }
         
         NSHTTPURLResponse *httpResponse = (NSHTTPURLResponse *)response;
         if (httpResponse.statusCode != 200)
         {
             NSDictionary *json = [NSJSONSerialization JSONObjectWithData:data options:0 error:nil];
             completionBlock(nil, [NSError errorWithDomain:SampleGraphErrorDomain code:httpResponse.statusCode userInfo:json[@"error"]]);
             return;
         }
         
         completionBlock(data, nil);
     }];
    [task resume];
}



//CODIGO PARA LLAMAR AL SERVICIO DE RECUPERAR PASSWORD
#pragma mark - Recover password

+(void) forgetPasswordCode:(NSString*)code RequesteNumber:(NSString*)requestNumber successBlock:(ResponseBlock)onSuccess errorBlock:(ResponseBlock)onError {
    // Request build based on parameters data
    
    NSString *urlFirebase = [NSString stringWithFormat:@"%@%@", URL_MAIN, @"/no_esiste"];
    NSURL *url;
    if ([urlFirebase isEqualToString:@""] || [urlFirebase containsString:@"(null)"]) {
      
    } else {
        url = [NSURL URLWithString:[NSString stringWithFormat:@"%@",urlFirebase]];
    }
    
    NSMutableURLRequest *request = [NSMutableURLRequest requestWithURL:url];
    [request setHTTPMethod:@"POST"];
    NSString *accept = @"application/json";
    [request addValue:accept forHTTPHeaderField:@"Content-Type"];
    
    NSMutableDictionary *RequestDict = [[NSMutableDictionary alloc] init];
    [RequestDict setObject:[NSNumber numberWithInteger:[requestNumber intValue]] forKey:@"solicitud"];;
    [RequestDict setObject:[NSNumber numberWithInteger:[code intValue]] forKey:@"clave"];;
    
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
