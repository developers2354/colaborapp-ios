//
//  Alerts.h
//  KokoTemplate
//
//  Created by Uriel on 27/02/20.
//  Copyright © 2020 Kokonut. All rights reserved.
//

#import <Foundation/Foundation.h>
#import "AlertViewController.h"


@interface Alerts : NSObject
+(AlertViewController*)alertForInactiveModule:(int)module;
+(AlertViewController*) showNewAlertWithTitle:(NSString *)title andMessage:(NSString*)message titleButton:(NSString*)titleBtn setAcceptBlock:(void(^)(void))accept btnCancel:(BOOL)btnCancel andSetCancel:(void(^)(void))cancel errorCode:(NSString*)errorCode whitFontSize:(int)fontSize;

+(AlertViewController*) alertToCloseSessionOrCancelHolidays:(NSString *)title andMessage:(NSString*)message setAcceptBlock:(void(^)(void))accept andSetCancel:(void(^)(void))cancel itsCancelAction:(BOOL)cancelAction ;
@end
