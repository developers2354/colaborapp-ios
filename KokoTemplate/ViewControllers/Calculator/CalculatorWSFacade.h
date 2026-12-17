//
//  CalculatorWSFacade.h
//  KokoTemplate
//
//  Created by Sergio on 05/07/23.
//  Copyright © 2023 Kokonut. All rights reserved.
//

#import <Foundation/Foundation.h>

@interface CalculatorWSFacade : NSObject

+ (void)calculatorService:(NSString *)idUser option:(int)option successBlock:(ResponseBlock)onSuccess errorBlock:(ResponseBlock)onError;
+ (void)weeksCalculation:(long)nssValue seniority:(NSString*)date successBlock:(ResponseBlock)onSuccess errorBlock:(ResponseBlock)onError;
+ (void)stepService:(NSString *)idUser name:(NSString*)name step:(int)step successBlock:(ResponseBlock)onSuccess errorBlock:(ResponseBlock)onError;
+ (void)ratingCalculatorService:(NSString *)idUser like:(NSString*)like changes:(NSString*)changes rate:(int)rate successBlock:(ResponseBlock)onSuccess errorBlock:(ResponseBlock)onError;
+ (void)finalCalculationService:(NSString *)baseSalary birth:(NSString *)birth antiquity:(NSString *)antiquity savings:(NSString *)savings ordinary:(NSString *)ordinary voluntary:(NSString *)voluntary aer:(NSString *)aer aer60:(NSString *)aer60 months:(NSString *)months age:(int)age isDirector:(int)isDirector percentageSaving:(int)percentageSaving infonavitSaving:(NSString *)infonavitSaving monthSalary:(NSString *)monthSalary weeks:(NSString *)weeks aforeSaving:(NSString *)aforeSaving aforeVoluntary:(NSString *)aforeVoluntary successBlock:(ResponseBlock)onSuccess errorBlock:(ResponseBlock)onError;

@end
