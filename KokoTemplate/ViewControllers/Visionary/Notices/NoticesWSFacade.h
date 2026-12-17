//
//  NoticesWSFacade.h
//  KokoTemplate
//
//  Created by Sergio on 3/17/20.
//  Copyright © 2020 Kokonut. All rights reserved.
//

#import <Foundation/Foundation.h>

@interface NoticesWSFacade : NSObject
+ (void)noticesRequestsByEmployee:(int)number option:(int)option detail_id:(NSString*_Nullable)detail_id access:(NSString *)access successBlock:(ResponseBlock _Nonnull   )onSuccess errorBlock:(ResponseBlock _Nonnull )onError;
@end

