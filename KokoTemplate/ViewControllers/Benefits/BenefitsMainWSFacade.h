//
//  BenefitsMainWSFacade.h
//  KokoTemplate
//
//  Created by Sergio on 10/24/18.
//  Copyright © 2018 Kokonut. All rights reserved.
//

#import <Foundation/Foundation.h>

NS_ASSUME_NONNULL_BEGIN

@interface BenefitsMainWSFacade : NSObject

+ (void)beneficiosMain:(NSString *)requestNumber state:(NSString *)stateNumber city:(NSString *)cityNumber service:(NSString *)keyService company:(NSString *)companyID search:(NSString *)searchText latitud:(NSString *)latitud longitude:(NSString *)longitude successBlock:(ResponseBlock)onSuccess errorBlock:(ResponseBlock)onError;

@end

NS_ASSUME_NONNULL_END
