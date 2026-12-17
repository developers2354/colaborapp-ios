//
//  QRWSFacade.h
//  KokoTemplate
//
//  Created by Desarrollo on 10/08/20.
//  Copyright © 2020 Kokonut. All rights reserved.
//

#import <Foundation/Foundation.h>

@interface QRWSFacade : NSObject
+ (void)qrReadingByEmployee:(int)number andParams:(NSDictionary *_Nonnull)params successBlock:(ResponseBlock _Nonnull   )onSuccess errorBlock:(ResponseBlock _Nonnull )onError;
@end
