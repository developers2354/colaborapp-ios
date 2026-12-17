//
//  QRWSFacade.m
//  KokoTemplate
//
//  Created by Desarrollo on 10/08/20.
//  Copyright © 2020 Kokonut. All rights reserved.
//

#import "QRWSFacade.h"
#import "ConfiguracionEndPointsStatic.h"
@implementation QRWSFacade

+ (void)qrReadingByEmployee:(int)number andParams:(NSDictionary *)params successBlock:(ResponseBlock _Nonnull   )onSuccess errorBlock:(ResponseBlock _Nonnull )onError{

    NSString *urlFirebase = [NSString stringWithFormat:@"%@%@", URL_MAIN, ENDPOINT_QR];
    NSURL *url = [NSURL URLWithString:[NSString stringWithFormat:@"%@",urlFirebase]];
    
            
    NSMutableURLRequest *request = [NSMutableURLRequest requestWithURL:url];
    [request setHTTPMethod:@"POST"];
    NSString *accept = @"application/json";
    [request addValue:accept forHTTPHeaderField:@"Content-Type"];
    
    NSData * httpBodyData = [NSJSONSerialization dataWithJSONObject:params options:0 error:nil];
    [request setHTTPBody:httpBodyData];
    [WSCaller executeServiceWithRequest:request successBlock:onSuccess errorBlock:onError];
    
}

@end
