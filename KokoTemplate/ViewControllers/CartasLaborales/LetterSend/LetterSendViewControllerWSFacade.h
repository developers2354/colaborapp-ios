//
//  LetterSendViewControllerWSFacade.h
//  KokoTemplate
//
//  Created by Sergio on 8/2/18.
//  Copyright © 2018 Kokonut. All rights reserved.
//

#import <Foundation/Foundation.h>

@interface LetterSendViewControllerWSFacade : NSObject

+(void)letterPreview:(NSString *)number letterType:(NSString *)type options:(NSMutableDictionary*)options  optionsSon:(NSMutableArray*)sonName optionsEat:(NSMutableDictionary*)eatTime optionsWorkTime:(NSMutableDictionary*)workTime optionsSection:(NSMutableDictionary*)section optionsHolidays:(NSMutableDictionary*)holidays successBlock:(ResponseBlock)onSuccess errorBlock:(ResponseBlock)onError;

+ (void)letterSend:(NSString *)number letterType:(NSString *)type optionType:(NSString *)send mail:(NSString *)mail options:(NSMutableDictionary*)options  optionsSon:(NSMutableArray*)sonName optionsEat:(NSMutableDictionary*)eatTime optionsWorkTime:(NSMutableDictionary*)workTime optionsSection:(NSMutableDictionary*)section optionsHolidays:(NSMutableDictionary*)holidays successBlock:(ResponseBlock)onSuccess errorBlock:(ResponseBlock)onError;

@end
