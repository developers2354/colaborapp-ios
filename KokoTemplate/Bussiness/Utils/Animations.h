//
//  Animations.h
//  KokoTemplate
//
//  Created by Erick on 27/03/18.
//  Copyright © 2018 Kokonut. All rights reserved.
//

#import <Foundation/Foundation.h>
#import <UIKit/UIKit.h>

@interface Animations : NSObject

+(void)viewVibrateAnimationForItem:(UIView*)view;
+(void)viewPulsationsAnimationForItem:(UIView*)view;
+(void)viewPulsationsLayerAnimation:(UIView*)view andColor:(UIColor*)color;
+(CATransition*)CATransitionFade;
+(CATransition*)CATransitionMoveIn;

@end
