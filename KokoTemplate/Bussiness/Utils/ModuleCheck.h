//
//  ModuleCheck.h
//  KokoTemplate
//
//  Created by Sergio on 14/09/21.
//  Copyright © 2021 Kokonut. All rights reserved.
//

#import <Foundation/Foundation.h>

@interface ModuleCheck : NSObject
+(BOOL)checkModuleActive:(int)module;
+(NSString*)getMessageBlock:(int)module;

@end
