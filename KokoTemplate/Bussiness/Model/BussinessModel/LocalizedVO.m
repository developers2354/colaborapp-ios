//
//  LocalizedVO.m
//  KokoTemplate
//
//  Created by Erick on 15/01/18.
//  Copyright © 2018 Kokonut. All rights reserved.
//

#import "LocalizedVO.h"

@implementation LocalizedVO

@synthesize language;
@synthesize version;
@synthesize arrayLanguage;

- (id)init {
    if (self = [super init]) {
        arrayLanguage = [[NSMutableArray alloc] init];
    }
    return self;
}

@end
