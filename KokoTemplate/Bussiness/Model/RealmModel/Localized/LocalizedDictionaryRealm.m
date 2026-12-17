//
//  LocalizedDictionary.m
//  KokoTemplate
//
//  Created by Christian on 05/01/18.
//  Copyright © 2018 Kokonut. All rights reserved.
//

#import "LocalizedDictionaryRealm.h"

@implementation LocalizedDictionaryRealm

@synthesize language;
@synthesize version;
@synthesize arrayLocalized;

+(NSString *)primaryKey{
    return @"language";
}

@end
