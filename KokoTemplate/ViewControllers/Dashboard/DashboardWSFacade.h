//
//  DashboardWSFacade.h
//  KokoTemplate
//
//  Created by Erick on 18/01/18.
//  Copyright © 2018 Kokonut. All rights reserved.
//

#import <Foundation/Foundation.h>

@interface DashboardWSFacade : NSObject
+ (void)visionariesRequestsByEmployee:(int)number option:(int)option successBlock:(ResponseBlock)onSuccess errorBlock:(ResponseBlock)onError;
+ (void)collageService:(NSString *)employNumber option:(NSString *)option successBlock:(ResponseBlock)onSuccess errorBlock:(ResponseBlock)onError;
+ (void)vacantsServices:(NSString *)employNumber option:(NSString *)option successBlock:(ResponseBlock)onSuccess errorBlock:(ResponseBlock)onError;
+ (void)checkTokenDate:(ResponseBlock)onSuccess errorBlock:(ResponseBlock)onError;
+ (void)checkTokenDateBASS:(ResponseBlock)onSuccess errorBlock:(ResponseBlock)onError;
+ (void)cocreaService:(ResponseBlock)onSuccess errorBlock:(ResponseBlock)onError;
+ (void)cocreaURLServices:(NSString *)employNumber option:(NSString *)option successBlock:(ResponseBlock)onSuccess errorBlock:(ResponseBlock)onError;
@end
