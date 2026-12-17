//
//  BenefitsMainWSFacade.m
//  KokoTemplate
//
//  Created by Sergio on 10/24/18.
//  Copyright © 2018 Kokonut. All rights reserved.
//

#import "BenefitsMainWSFacade.h"
#import "ConfiguracionEndPointsStatic.h"
#import "FirebaseRC.h"

@implementation BenefitsMainWSFacade

+ (void)beneficiosMain:(NSString *)requestNumber state:(NSString *)stateNumber city:(NSString *)cityNumber service:(NSString *)keyService company:(NSString *)companyID search:(NSString *)searchText latitud:(NSString *)latitud longitude:(NSString *)longitude successBlock:(ResponseBlock)onSuccess errorBlock:(ResponseBlock)onError {
    
    NSString *endpoint = @"";
    NSMutableArray *queryItems = [NSMutableArray array];
    
    int requestType = [requestNumber intValue];
    switch (requestType) {
        case 1:
            endpoint = @"/benefits/api/business/states";
            break;
        case 2:
            endpoint = [NSString stringWithFormat:@"/benefits/api/business/cities/%@", stateNumber];
            break;
        case 3:
            endpoint = [NSString stringWithFormat:@"/benefits/api/business/categories/%@", cityNumber];
            break;
        case 4:
            endpoint = [NSString stringWithFormat:@"/benefits/api/business/mini/%@/%@", cityNumber, keyService];
            break;
        case 5:
            endpoint = [NSString stringWithFormat:@"/benefits/api/business/detail/%@/%@", cityNumber, companyID];
            break;
        case 6:
            endpoint = @"/benefits/api/business/search";
            if (cityNumber != nil) [queryItems addObject:[NSURLQueryItem queryItemWithName:@"cityId" value:cityNumber]];
            if (searchText != nil) [queryItems addObject:[NSURLQueryItem queryItemWithName:@"q" value:searchText]];
            break;
        case 7:
            endpoint = [NSString stringWithFormat:@"/benefits/api/business/advertising/%@", companyID];
            break;
        case 8:
            endpoint = @"/benefits/api/business/location";
            if (latitud != nil) [queryItems addObject:[NSURLQueryItem queryItemWithName:@"city" value:latitud]];
            if (longitude != nil) [queryItems addObject:[NSURLQueryItem queryItemWithName:@"state" value:longitude]];
            break;
        default:
            endpoint = @"/benefits/api/business/states";
            break;
    }
    
    NSString *urlFirebase = [NSString stringWithFormat:@"%@%@", URL_MAINV2, endpoint];
    NSURLComponents *components = [NSURLComponents componentsWithString:urlFirebase];
    
    if (queryItems.count > 0) {
        components.queryItems = queryItems;
    }
    
    NSURL *url = components.URL;
    
    NSMutableURLRequest *request = [NSMutableURLRequest requestWithURL:url];
    [request setHTTPMethod:@"GET"];
    NSString *accept = @"application/json";
    [request addValue:accept forHTTPHeaderField:@"Content-Type"];
    
    NSString *apiVersion = [FirebaseRC apiVersionForModule:@"clb-benefits"];
    if (apiVersion && apiVersion.length > 0) {
        [request addValue:apiVersion forHTTPHeaderField:@"X-Coppel-Version"];
    }
    
    [WSCaller executeServiceWithRequest:request successBlock:onSuccess errorBlock:onError];
}

@end
