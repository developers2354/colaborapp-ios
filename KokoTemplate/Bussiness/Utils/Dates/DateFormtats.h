//
//  DateFormtats.h
//  KokoTemplate
//
//  Created by Christian on 03/01/18.
//  Copyright © 2018 Kokonut. All rights reserved.
//

#import <Foundation/Foundation.h>

@interface DateFormtats : NSObject
NS_ASSUME_NONNULL_BEGIN
+(NSDate*) getDateFromString:(NSString*)dateString withFormat:(NSString*) requiredFormat;
+(NSDate*) getToday;
+(NSString*) getStringFromDate:(NSDate*) date;
+(NSString*) getStringFromDate:(NSDate*) date withFormat:( NSString* _Nullable )format;
NS_ASSUME_NONNULL_END
@end
