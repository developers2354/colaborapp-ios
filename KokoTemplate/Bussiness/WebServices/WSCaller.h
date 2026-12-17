//
//  WSCaller.h
//  KokoTemplate
//
//  Created by Christian on 27/11/17.
//  Copyright © 2017 Kokonut. All rights reserved.
//

#import <Foundation/Foundation.h>
#import "AFNetworking.h"

@interface WSCaller : NSObject
NS_ASSUME_NONNULL_BEGIN
+(void)executeServiceWithRequest:(nonnull NSURLRequest*)request successBlock:(ResponseBlock)onSuccess errorBlock:(ResponseBlock)onError;
NS_ASSUME_NONNULL_END
@end
