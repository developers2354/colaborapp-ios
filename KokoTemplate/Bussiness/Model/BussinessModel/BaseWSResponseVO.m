//
//  BaseWSResponseVO.m
//  KokoTemplate
//
//  Created by Christian on 27/11/17.
//  Copyright © 2017 Kokonut. All rights reserved.
//

#import "BaseWSResponseVO.h"
#import <objc/runtime.h>

@implementation BaseWSResponseVO

@synthesize errorDescription;
@synthesize success;
@synthesize code;
@synthesize message;
@synthesize data;

-(NSMutableArray*) getPropertyNames{
    uint count;
    objc_property_t* properties = class_copyPropertyList(self.class, &count);
    NSMutableArray* propertyArray = [NSMutableArray arrayWithCapacity:count];
    for (int i = 0; i < count ; i++)
    {
        const char* propertyName = property_getName(properties[i]);
        [propertyArray addObject:[NSString  stringWithCString:propertyName encoding:NSUTF8StringEncoding]];
    }
    free(properties);
    return propertyArray;
}


@end
