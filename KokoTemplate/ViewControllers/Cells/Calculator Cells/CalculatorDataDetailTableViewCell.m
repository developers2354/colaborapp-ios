//
//  CalculatorDataDetailTableViewCell.m
//  KokoTemplate
//
//  Created by Sergio on 16/02/23.
//  Copyright © 2023 Kokonut. All rights reserved.
//

#import "CalculatorDataDetailTableViewCell.h"

@implementation CalculatorDataDetailTableViewCell

- (void)awakeFromNib {
    [super awakeFromNib];
    [_toolTipButton setExclusiveTouch:YES];
    // Initialization code
}

- (void)setSelected:(BOOL)selected animated:(BOOL)animated {
    [super setSelected:selected animated:animated];

    // Configure the view for the selected state
}
- (IBAction)toolTipAction:(id)sender {
    [_toolTipButton setUserInteractionEnabled:NO];
    RCEasyTipPreferences *preferences = [[RCEasyTipPreferences alloc] initWithDefaultPreferences];
    preferences.drawing.backgroundColor = [Colors coppelBlueWashed];
    preferences.drawing.arrowPostion = Top;
    preferences.drawing.textAlignment= NSTextAlignmentLeft;
    preferences.shouldDismissOnTouchOutside = YES;
    preferences.drawing.font = [UIFont fontWithName:@"Circular-Book" size:16.0];
//        preferences.drawing.arrowHeight = _startCalculatorButton.frame.size.height * -32;
    preferences.animating.showDuration = 1.5;
    preferences.animating.dismissDuration = 1.5;
    preferences.animating.dismissTransform = CGAffineTransformMakeTranslation(0, -15);
    preferences.animating.showInitialTransform = CGAffineTransformMakeTranslation(0, -15);
    preferences.positioning.maxWidth = 270;
    
    RCEasyTipView *tipView = [[RCEasyTipView alloc] initWithPreferences:preferences];
    tipView.text = [self configMessage:_option];
    tipView.delegate = self;
    [tipView showAnimated:YES forView:_toolTipButton withinSuperView:vcStandBy.view];
}

- (void)didDismissTip:(RCEasyTipView *)tipView {
    [_toolTipButton setUserInteractionEnabled:YES];
}

- (void)mainVC:(UIViewController *)vc {
    vcStandBy = vc;
}

- (NSString*)configMessage:(int)option {
    if (_option == 2) {
        return @"Aportaciones Especiales para el Retiro (AER 10 o AER 25, el que te corresponda).\nIMPORTANTE: En caso de que no tengas activo este ahorro, ten en cuenta que el monto proyectado no podrá alcanzarse si no reactivas esta aportación.";
    } else {
        return @"Aportaciones Especiales para el Retiro 60 (a partir de los 60 años de edad).";
    }
}

@end
