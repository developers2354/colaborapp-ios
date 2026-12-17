//
//  AnalyticsUtils.m
//  KokoTemplate
//
//  Created by Sergio on 1/22/19.
//  Copyright © 2019 Kokonut. All rights reserved.
//

#import "AnalyticsUtils.h"
#import <FirebaseAnalytics/FIRAnalytics.h>
@implementation AnalyticsUtils

-(void)sendAnalytics:(NSString*)eventName name:(NSString*)clientName mail:(NSString*)mail number:(NSString*)number seccion:(NSString*)section time:(NSString*)time {
    [FIRAnalytics logEventWithName:eventName
                        parameters:@{
                                     @"Nombre": clientName,
                                     @"Correo": mail,
                                     @"NoEmpleado": number,
                                     @"Seccion": section,
                                     @"Tiempo": time
                                     }];
}

@end
