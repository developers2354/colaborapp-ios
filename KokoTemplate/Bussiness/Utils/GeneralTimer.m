//
//  GeneralTimer.m
//  KokoTemplate
//
//  Created by Sergio on 1/21/19.
//  Copyright © 2019 Kokonut. All rights reserved.
//

#import "GeneralTimer.h"

dispatch_source_t CreateDispatchTimer(double interval, dispatch_queue_t queue, dispatch_block_t block)
{
    dispatch_source_t timer = dispatch_source_create(DISPATCH_SOURCE_TYPE_TIMER, 0, 0, queue);
    if (timer)
    {
        dispatch_source_set_timer(timer, dispatch_time(DISPATCH_TIME_NOW, interval * NSEC_PER_SEC), interval * NSEC_PER_SEC, (1ull * NSEC_PER_SEC) / 10);
        dispatch_source_set_event_handler(timer, block);
        dispatch_resume(timer);
    }
    return timer;
}

@implementation GeneralTimer

dispatch_source_t _timer;

-(void)startTimer {
    [[NSUserDefaults standardUserDefaults] setBool:YES forKey:@"close"];
    dispatch_queue_t queue = dispatch_get_global_queue(DISPATCH_QUEUE_PRIORITY_DEFAULT, 0);
    double secondsToFire = 1.000f;
    _timer = CreateDispatchTimer(secondsToFire, queue, ^{
        _seconds = secondsToFire + _seconds;
        [[NSUserDefaults standardUserDefaults] setInteger:_seconds forKey:@"time"];
        [[NSUserDefaults standardUserDefaults] synchronize];
    });
}

-(void)stopTimer {
    if (_timer) {
        dispatch_source_cancel(_timer);
        _timer = nil;
    }
    [[NSUserDefaults standardUserDefaults] removeObjectForKey:@"time"];
    [[NSUserDefaults standardUserDefaults] removeObjectForKey:@"seccion"];
    [[NSUserDefaults standardUserDefaults] removeObjectForKey:@"accessWorker"];
    [[NSUserDefaults standardUserDefaults] removeObjectForKey:@"close"];
    [[NSUserDefaults standardUserDefaults] synchronize];
}

//Metodo para enviar a servcio el tiempo en que estuvo el usuario
-(void)sendMetrics:(NSString*)system seconds:(NSString*)seconds access:(NSString*)access {
    [GeneralTimerWSFacade metricsService:system seconds:seconds accessKey:access successBlock:^(id data) {
        BaseWSResponseVO *responseData = [Parser tryParseData:[data objectForKey:@"meta"] toObjectOfClass:[BaseWSResponseVO class]];
        if([responseData.status isEqualToString:@"ERROR"]){
            // ERROR
            [self stopTimer];
        } else {
            [self stopTimer];
        }
    } errorBlock:^(id error) {
        //ERROR NO FUE POSIBLE CONECTAR CON EL SERVICIO
    }];
}

-(void)sendVisits:(NSString*)system access:(NSString*)access {
    [GeneralTimerWSFacade metricsService:system seconds:@"(null)" accessKey:access successBlock:^(id data) {
        BaseWSResponseVO *responseData = [Parser tryParseData:[data objectForKey:@"meta"] toObjectOfClass:[BaseWSResponseVO class]];
        if([responseData.status isEqualToString:@"ERROR"]){
            // ERROR
        } else {
        }
    } errorBlock:^(id error) {
        //ERROR NO FUE POSIBLE CONECTAR CON EL SERVICIO
    }];
}

@end
