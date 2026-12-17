//
//  LogOutHelper.h
//  KokoTemplate
//
//  Created by Sergio on 10/3/18.
//  Copyright © 2018 Kokonut. All rights reserved.
//

#import <Foundation/Foundation.h>

NS_ASSUME_NONNULL_BEGIN

@interface LogOutHelper : NSObject

-(void)logOutNavigation:(UINavigationController*)navigation;
-(void)backNavigationForMenu:(UINavigationController*)navigation;

@end

NS_ASSUME_NONNULL_END
