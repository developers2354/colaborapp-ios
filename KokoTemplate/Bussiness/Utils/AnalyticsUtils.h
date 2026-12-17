//
//  AnalyticsUtils.h
//  KokoTemplate
//
//  Created by Sergio on 1/22/19.
//  Copyright © 2019 Kokonut. All rights reserved.
//

#import <Foundation/Foundation.h>

NS_ASSUME_NONNULL_BEGIN

@interface AnalyticsUtils : NSObject

-(void)sendAnalytics:(NSString*)eventName name:(NSString*)clientName mail:(NSString*)mail number:(NSString*)number seccion:(NSString*)section time:(NSString*)time;

@end

NS_ASSUME_NONNULL_END
