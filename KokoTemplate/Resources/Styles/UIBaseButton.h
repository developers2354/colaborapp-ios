//
//  UIBaseButton.h
//  KokoTemplate
//
//  Created by Christian on 04/12/17.
//  Copyright © 2017 Kokonut. All rights reserved.
//

#import <UIKit/UIKit.h>

@interface UIBaseButton : UIButton

#pragma mark - Buttons Styles
-(void)setBackgroundGradientColor:(UIColor *)firstColor and:(UIColor*) secondColor;
-(void) setTextColor:(UIColor *) color;

@end
