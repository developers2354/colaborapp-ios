//
//  URLValidator.h
//  KokoTemplate
//
//  Created by Christian on 09/01/18.
//  Copyright © 2018 Kokonut. All rights reserved.
//

#import <Foundation/Foundation.h>

@interface URLValidator : NSObject
+(void) openUrl:(AlertMessageVO *)message fromViewController:(UIViewController*)controller;
@end
