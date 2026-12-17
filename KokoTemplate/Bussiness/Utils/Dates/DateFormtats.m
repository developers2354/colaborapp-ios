//
//  DateFormtats.m
//  KokoTemplate
//
//  Created by Christian on 03/01/18.
//  Copyright © 2018 Kokonut. All rights reserved.
//

#import "DateFormtats.h"

@implementation DateFormtats

+(NSDate*) getDateFromString:(NSString*) dateString withFormat:(NSString*) requiredFormat{
    NSString *format = DEFAULT_DATE_FORMAT;
    if(![requiredFormat isEqualToString:@""]) format = requiredFormat;
    NSDateFormatter *formatter = [[NSDateFormatter alloc] init];
    [formatter setDateFormat:format];
    return [formatter dateFromString:dateString];
}

+(NSDate*) getToday{
    NSDateComponents *components = [[NSCalendar currentCalendar] components:NSCalendarUnitDay | NSCalendarUnitMonth | NSCalendarUnitYear | NSCalendarUnitMinute | NSCalendarUnitHour fromDate:[NSDate date]];
    NSInteger day = [components day];
    NSInteger month = [components month];
    NSInteger year = [components year];
    NSInteger hour = [components hour];
    NSInteger minutes = [components minute];
    NSString *dateString = [NSString stringWithFormat:@"%ld-%ld-%ld %ld:%ld", (long)day, (long)month, (long)year, (long)hour, (long)minutes];
    //NSString *dateString = @"2-4-2018 9:14:2";
    dateString = [DateFormtats getCorrectString:dateString];
    NSDateFormatter *formatter = [DateFormtats getStandardFormatter];
    NSDate *result = [formatter dateFromString:dateString];
    return result;
}

+(NSDateFormatter*) getStandardFormatter{
    NSDateFormatter *formatter = [[NSDateFormatter alloc] init];
    [formatter setTimeZone:[NSTimeZone timeZoneWithAbbreviation:@"UTC"]];
    [formatter setLocale:[[NSLocale alloc] initWithLocaleIdentifier:@"en_US_POSIX"]];
    [formatter setDateFormat:DEFAULT_DATE_FORMAT];
    return formatter;
}

+(NSString*) getStringFromDate:(NSDate*) date{
    
    NSDateFormatter *formatter = [DateFormtats getStandardFormatter];
    
    NSString *formattedDate = [formatter stringFromDate:date];
    
    return formattedDate;
}

+(NSString*) getStringFromDate:(NSDate*) date withFormat:( NSString* _Nullable )format{
    
    NSDateFormatter *formatter = [DateFormtats getStandardFormatter];
    if(format != nil)
       [formatter setDateFormat:format];
    NSString *formattedDate = [formatter stringFromDate:date];
    
    return formattedDate;
}

+(NSString*) getCorrectString:(NSString*) wrongFormedString{
    
    NSArray *components = [wrongFormedString componentsSeparatedByString:@" "];
    
    if(components.count < 1) return nil;
    
    NSString *dateString = components[0];
    NSString *hourString = components[1];
    // Month & Year
    NSMutableArray<NSString*> *dateComponents = [[dateString componentsSeparatedByString:@"-"] mutableCopy];
    if(dateComponents[0].length < 2 && [dateComponents[0] integerValue] < 10){
        dateComponents[0] = [DateFormtats addLeadingZeroTo:dateComponents[0]];
    }
    if(dateComponents[1].length < 2 && [dateComponents[1] integerValue] < 10){
        dateComponents[1] = [DateFormtats addLeadingZeroTo:dateComponents[1]];
    }
    NSMutableArray<NSString*> *hourComponents = [[hourString componentsSeparatedByString:@":"] mutableCopy];
    if(hourComponents[0].length < 2 && [hourComponents[0] integerValue] < 10){
        hourComponents[0] = [DateFormtats addLeadingZeroTo:hourComponents[0]];
    }
    if(hourComponents[1].length < 2 && [hourComponents[1] integerValue] < 10){
        hourComponents[1] = [DateFormtats addLeadingZeroTo:hourComponents[1]];
    }
    
    return [NSString stringWithFormat:@"%@-%@-%@ %@:%@", dateComponents[0], dateComponents[1], dateComponents[2], hourComponents[0], hourComponents[1]];
}

+(NSString *) addLeadingZeroTo:(NSString*) current{
    return [NSString stringWithFormat:@"%@%@", @"0",current];
}

@end
