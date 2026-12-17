//
//  WSCaller.m
//  KokoTemplate
//
//  Created by Christian on 27/11/17.
//  Copyright © 2017 Kokonut. All rights reserved.
//

#import "WSCaller.h"
#import <UIKit/UIKit.h>

@implementation WSCaller

+(void)executeServiceWithRequest:(nonnull NSMutableURLRequest*)request successBlock:(ResponseBlock)onSuccess errorBlock:(ResponseBlock)onError{
    
    NSURLSessionConfiguration *configuration = [NSURLSessionConfiguration defaultSessionConfiguration];
    
#ifdef DEBUG
    NSLog(@"WSCaller request URL: %@ | Method: %@", request.URL.absoluteString, request.HTTPMethod);
#endif

    NSString *token = [SimplePersistance getTokenUser];
    
    if (token.length > 0) {
        [request setValue:[NSString stringWithFormat:@"Bearer %@", token]
       forHTTPHeaderField:@"Authorization"];
    }

    [request addValue:[NSString stringWithFormat:@"2024-03-25T17:38:35.244Z" ]  forHTTPHeaderField:@"X-Coppel-Date-Request"];
    [request addValue:[NSString stringWithFormat:@"-99.985171" ]  forHTTPHeaderField:@"X-Coppel-Latitude"];
    [request addValue:[NSString stringWithFormat:@"20.270460" ]  forHTTPHeaderField:@"X-Coppel-Longitude"];
    [request addValue:[NSString stringWithFormat:@"Colaborapp-IOs" ]  forHTTPHeaderField:@"X-Coppel-TransactionId"];
    
    configuration.timeoutIntervalForRequest = TIME_OUT_REQUEST;
    configuration.timeoutIntervalForResource = TIME_OUT_RESOURCE;
    
    AFURLSessionManager *manager = [[AFURLSessionManager alloc] initWithSessionConfiguration:configuration];
    NSURLSessionDataTask *dataTask = [manager dataTaskWithRequest:request uploadProgress:nil downloadProgress:nil completionHandler:^(NSURLResponse *response, id responseObject, NSError *error) {
        
        if (error) {
            if ([Utils validarUsuario]){
                NSString *ruta = [NSString stringWithFormat:@"WSCaller URL: %@", request.URL];
                NSString *errormsj = [NSString stringWithFormat:@"Error: %@, content %@", error.localizedDescription, responseObject];
                [self showAlert:ruta body:errormsj];
            }
#ifdef DEBUG
            NSLog(@"WSCaller URL: %@, Error: %@, content %@", request.URL.absoluteString, error.localizedDescription, responseObject);
#endif
            // El cuerpo del error (envelope del xapi) viaja en userInfo[@"ResponseBody"] para mostrar el mensaje real.
            NSError *reported = error;
            if ([responseObject isKindOfClass:[NSDictionary class]]) {
                NSMutableDictionary *info = [error.userInfo mutableCopy] ?: [NSMutableDictionary dictionary];
                info[@"ResponseBody"] = responseObject;
                reported = [NSError errorWithDomain:error.domain code:error.code userInfo:info];
            }
            onError(reported);
        } else {
            if ([Utils validarUsuario]){
                BaseWSResponseVO *responseData = [Parser tryParseData:[responseObject objectForKey:@"meta"] toObjectOfClass:[BaseWSResponseVO class]];
                if([responseData.status isEqualToString:@"ERROR"]){
                    NSString *errormsj = [NSString stringWithFormat:@"Error: %@", responseObject];
                    [self showAlert:@"ERROR" body:errormsj];
                }
            }
#ifdef DEBUG
            NSLog(@"WSCaller URL: %@, onSuccess: %@", request.URL.absoluteString, responseObject);
#endif
            onSuccess(responseObject);
        }
    }];
    [dataTask resume];
}
+(void)showAlert:(NSString*)title body:(NSString*)body {
       /*
    UIAlertController *alertController = [UIAlertController alertControllerWithTitle:title message:body preferredStyle:UIAlertControllerStyleAlert];
    UIAlertAction* defaultAction = [UIAlertAction actionWithTitle:@"OK" style:UIAlertActionStyleDefault
       handler:^(UIAlertAction * action) {}];
    [alertController addAction:defaultAction];
    [alertController ]*/
    
    UIAlertView *alert = [[UIAlertView alloc]
       initWithTitle:title
       message:body
       delegate:self
       cancelButtonTitle:@"Cancel"
       otherButtonTitles:@"OK", nil];
    [alert show];
}
@end
