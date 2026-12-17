//
//  URLValidator.m
//  KokoTemplate
//
//  Created by Christian on 09/01/18.
//  Copyright © 2018 Kokonut. All rights reserved.
//
//  Todos los enlaces se deben de someter a una comprobacion para determinar si su estatus es internal o external
//  En caso de que

#import "URLValidator.h"

@implementation URLValidator

+(void) openUrl:(AlertMessageVO *)message fromViewController:(UIViewController*)controller{
    NSString *urlString = message.btnAction;
    if([urlString isEqualToString:@""]) return;
    if ([urlString rangeOfString:DEFAULT_URL_DOMAIN].location != NSNotFound) {
        // Open Specific section of the app
        if ([urlString rangeOfString:@"Legals" options:NSCaseInsensitiveSearch].location != NSNotFound)
        {

        }
        if ([urlString rangeOfString:@"Content" options:NSCaseInsensitiveSearch].location != NSNotFound)
        {
            
        }
    } else {
        // Open URL on local browser
    }
}

@end
