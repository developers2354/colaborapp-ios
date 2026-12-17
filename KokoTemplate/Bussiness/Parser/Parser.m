//
//  Parser.m
//  KokoTemplate
//
//  Created by Christian on 28/11/17.
//  Copyright © 2017 Kokonut. All rights reserved.
//

#import "Parser.h"

@implementation Parser

+(id) tryParseData:(id) data toObjectOfClass:(Class) className{
    id result = [self getNewGenericInstance:className];
    
    NSMutableArray *propertyNames = [result getPropertyNames];
    for(int i = 0; i < propertyNames.count; i++){
        id objectPropertie = [data objectForKey:[NSString stringWithFormat:@"%@", propertyNames[i]]];
        if(![objectPropertie isEqual:nil] && objectPropertie){
            if([objectPropertie isKindOfClass:[NSArray class]]){
                // Data Array
                
            } else if([objectPropertie isKindOfClass:[NSString class]]) {
                // String property
                [result setValue:[NSString stringWithFormat:@"%@", objectPropertie] forKey:[NSString stringWithFormat:@"%@", propertyNames[i]]];
            } else if([objectPropertie isKindOfClass:[NSNumber class]]){
                [result setValue:objectPropertie forKey:[NSString stringWithFormat:@"%@", propertyNames[i]]];
            }
        }
    }
    return result;
}

+(id) getNewGenericInstance:(Class) Name{
    return [[Name alloc] init];
}

@end
