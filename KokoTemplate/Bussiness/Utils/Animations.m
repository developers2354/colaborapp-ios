//
//  Animations.m
//  KokoTemplate
//
//  Created by Erick on 27/03/18.
//  Copyright © 2018 Kokonut. All rights reserved.
//

#import "Animations.h"

@implementation Animations


+(void)viewVibrateAnimationForItem:(UIView*)view {
    CABasicAnimation *animation = [CABasicAnimation animationWithKeyPath:@"position.x"];
    
    animation.duration = 0.1;
    animation.byValue = @(8);
    animation.autoreverses = YES;
    animation.repeatCount = 4;
    
    // Suscribir la vista a una notificación (ejemplo)
    [[NSNotificationCenter defaultCenter] addObserver:view
                                selector:@selector(didEnterBackground:)
                        name:UIApplicationDidEnterBackgroundNotification
                        object:view];

    [[NSNotificationCenter defaultCenter] addObserver:view
                        selector:@selector(didBecomeActive:)
                        name:UIApplicationDidBecomeActiveNotification
                                               object:view ];
    
    [view.layer addAnimation:animation forKey:@"Shake"];
    
}
-(void)didEnterBackground:(NSNotification *)notification
{
    UIView* view = notification.object;
    view.hidden = YES;
}

-(void)didBecomeActive:(NSNotification *)notification
{
    UIView* view = notification.object;
    view.hidden = NO;
}

+(void)viewPulsationsAnimationForItem:(UIView*)view {
    CABasicAnimation *theAnimation;
    
    theAnimation=[CABasicAnimation animationWithKeyPath:@"opacity"];
    theAnimation.duration=1.0;
    theAnimation.repeatCount=HUGE_VALF;
    theAnimation.autoreverses=YES;
    theAnimation.fromValue=[NSNumber numberWithFloat:1.0];
    theAnimation.toValue=[NSNumber numberWithFloat:0.0];
    [view.layer addAnimation:theAnimation forKey:@"animateOpacity"];
}

+(void)viewPulsationsLayerAnimation:(UIView*)view andColor:(UIColor*)color {
    CALayer *externalBorder = [CALayer layer];
    
    externalBorder.frame = view.frame;
    externalBorder.cornerRadius = view.frame.size.height / 2;
    externalBorder.backgroundColor = color.CGColor;
    externalBorder.opacity = 0.7f;
    externalBorder.name = @"YGLayerName";
    view.layer.masksToBounds = NO;
    [view.layer.superlayer insertSublayer:externalBorder below:view.layer];
    
    CABasicAnimation *scaleAnimation = [CABasicAnimation animationWithKeyPath:@"transform.scale"];
    scaleAnimation.fromValue = @(1.0);//@(1.0);
    scaleAnimation.toValue = @(1.5);
    scaleAnimation.duration = 2.5;//1.5;
    scaleAnimation.autoreverses = NO;
    scaleAnimation.repeatCount = 2147483647;
    [externalBorder addAnimation:scaleAnimation forKey:@"YGPulseKey"];

    CABasicAnimation *opacityAnimation = [CABasicAnimation animationWithKeyPath:@"opacity"];
    opacityAnimation.fromValue = @(0.7f);
    opacityAnimation.toValue = @(0.0);
    opacityAnimation.duration = 2.5;//1.5;
    opacityAnimation.autoreverses = NO;
    opacityAnimation.repeatCount = 2147483647;
    [externalBorder addAnimation:opacityAnimation forKey:@"YGRadarKey"];
}

+(CATransition*)CATransitionFade {
    CATransition* transition = [CATransition animation];
    transition.duration = 0.3;
    transition.type = kCATransitionFade;
    transition.subtype = kCATransitionFromTop;
    
    return transition;
}

+(CATransition*)CATransitionMoveIn {
    CATransition* transition = [CATransition animation];
    transition.duration = 0.5;
    transition.timingFunction = [CAMediaTimingFunction functionWithName:kCAMediaTimingFunctionEaseInEaseOut];
    transition.type = kCATransitionMoveIn;
    
    return transition;
}

@end
