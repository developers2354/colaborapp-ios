//
//  BenefitsCodeWSFacade.h
//  KokoTemplate
//
//  Created by Sergio on 29/06/21.
//  Copyright © 2021 Kokonut. All rights reserved.
//

#import <Foundation/Foundation.h>


@interface BenefitsCodeWSFacade : NSObject

+ (void)beneficiosCode:(NSString *)optionNumber company:(NSString *)companyID idUser:(NSString *)idUser successBlock:(ResponseBlock)onSuccess errorBlock:(ResponseBlock)onError;

@end
