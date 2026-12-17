//
//  UIBaseButton.m
//  KokoTemplate
//
//  Created by Christian on 04/12/17.
//  Copyright © 2017 Kokonut. All rights reserved.
//

#import "UIBaseButton.h"

@implementation UIBaseButton{
    CAGradientLayer *backgroundLayer;
}

/*
// Only override drawRect: if you perform custom drawing.
// An empty implementation adversely affects performance during animation.
- (void)drawRect:(CGRect)rect {
    // Drawing code
}
*/

-(id)initWithCoder:(NSCoder *)coder
{
    // Call the parent implementation of initWithCoder
    self = [super initWithCoder:coder];
    
    // Custom drawing methods
    if (self)
    {
        
    }
    
    return self;
}

- (void)layoutSubviews
{
    backgroundLayer.frame = self.bounds;
    self.layer.cornerRadius = 5;
    backgroundLayer.cornerRadius = self.layer.cornerRadius;
    [super layoutSubviews];
}


#pragma mark - Buttons Styles
-(void)setBackgroundGradientColor:(UIColor *)firstColor and:(UIColor*) secondColor{
    backgroundLayer = [CAGradientLayer layer];
    
    backgroundLayer.colors = [NSArray arrayWithObjects:
                              (id)firstColor.CGColor,
                              (id)secondColor.CGColor,
                              nil];
    
    backgroundLayer.locations = [NSArray arrayWithObjects:
                                 [NSNumber numberWithFloat:0.0f],
                                 [NSNumber numberWithFloat:1.0f],
                                 nil];
    
    
    [self.layer addSublayer:backgroundLayer];
    
    [self setTitleColor:[UIColor whiteColor] forState:UIControlStateNormal];
    [self.titleLabel setFont:[Fonts mainTitleFont]];
}

-(void) setTextColor:(UIColor *) color{
    [self setTitleColor:color forState:UIControlStateNormal];
}

@end
