//
//  GeneralTimer.h
//  KokoTemplate
//
//  Created by Sergio on 1/21/19.
//  Copyright © 2019 Kokonut. All rights reserved.
//

#import <Foundation/Foundation.h>

@interface GeneralTimer : NSObject

-(void)startTimer;
-(void)sendMetrics:(NSString*)system seconds:(NSString*)seconds access:(NSString*)access;
-(void)sendVisits:(NSString*)system access:(NSString*)access;
-(void)stopTimer;
@property (nonatomic) int seconds;

@end
