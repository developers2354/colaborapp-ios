//
//  BenefitsCodeWSFacade.m
//  KokoTemplate
//
//  Created by Sergio on 29/06/21.
//  Copyright © 2021 Kokonut. All rights reserved.
//

#import "BenefitsCodeWSFacade.h"
#import "ConfiguracionEndPointsStatic.h"
#import "FirebaseRC.h"

@implementation BenefitsCodeWSFacade

+ (void)beneficiosCode:(NSString *)optionNumber company:(NSString *)companyID idUser:(NSString *)idUser successBlock:(ResponseBlock)onSuccess errorBlock:(ResponseBlock)onError {
    
    NSString *endpoint = @"";
    NSMutableArray *queryItems = [NSMutableArray array];
    
    int optionType = [optionNumber intValue];
    switch (optionType) {
        case 1:
            endpoint = @"/benefits/api/business/discount-code";
            if (idUser != nil) [queryItems addObject:[NSURLQueryItem queryItemWithName:@"employeeId" value:idUser]];
            if (companyID != nil) [queryItems addObject:[NSURLQueryItem queryItemWithName:@"companyId" value:companyID]];
            break;
        case 2:
            endpoint = [NSString stringWithFormat:@"/benefits/api/business/company-detail/%@", companyID];
            break;
        default:
            endpoint = @"/benefits/api/business/discount-code";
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
