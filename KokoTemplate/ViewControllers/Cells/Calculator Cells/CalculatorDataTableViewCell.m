//
//  CalculatorDataTableViewCell.m
//  KokoTemplate
//
//  Created by Sergio on 16/02/23.
//  Copyright © 2023 Kokonut. All rights reserved.
//

#import "CalculatorDataTableViewCell.h"
#import "RCEasyTipView.h"

@implementation CalculatorDataTableViewCell
@synthesize delegate;
- (void)awakeFromNib {
    [super awakeFromNib];
    vcStandBy = [[UIViewController alloc]init];
    [_tooltipButton setExclusiveTouch:YES];
    // Initialization code
}

- (void)setSelected:(BOOL)selected animated:(BOOL)animated {
    [super setSelected:selected animated:animated];

    // Configure the view for the selected state
}

-(void) layoutSubviews{
    [super layoutSubviews];
    self.contentView.clipsToBounds = YES;
}

- (IBAction)tooltipButtonAction:(id)sender {
    [delegate pressToolTip];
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
    if (IS_IPHONE_X) {
        preferences.positioning.maxWidth = 320;
    } else {
        preferences.positioning.maxWidth = 300;
    }
    
    RCEasyTipView *tipView = [[RCEasyTipView alloc] initWithPreferences:preferences];
    tipView.text = [self configMessage:_option];
    tipView.delegate = self;
    [tipView showAnimated:YES forView:_tooltipButton withinSuperView:vcStandBy.view];
}

- (void)didDismissTip:(RCEasyTipView *)tipView {
    [_tooltipButton setUserInteractionEnabled:YES];
}

- (void)mainVC:(UIViewController *)vc {
    vcStandBy = vc;
}

- (NSString*)configMessage:(int)option {
    //PASO 1, option 1, 2.
    //PASO 4, option 3,4,5.
    if (_option == 0) {
        return @"Prestación que otorgan las empresas que integran Grupo Coppel y empresas filiales a los colaboradores. Consiste en aportaciones del Colaborador y de la Empresa en partes iguales.";
    } else if (_option == 1) {
        return @"Mecanismo voluntario de ahorro y préstamo establecido por colaboradores de empresas que integran Grupo Coppel y empresas filiales.";
    } else if (_option == 2) {
        return @"Prestación que otorgan las empresas que integran Grupo Coppel y empresas filiales a los colaboradores. Consiste en aportaciones del Colaborador y de la Empresa en partes iguales.\n\nCapital: Monto que Coppel y tu aportaron.\n\nIntereses: Ganancias sobre el capital aportado.\n\nEsta ganancia se da gracias a las inversiones realizadas sobre tu aportación y crece conforme más tiempo las tengas invertidas.";
    } else {
        return @"Beneficio al retiro que consta de un número de meses de sueldo acumulables por año trabajado. (Antigüedad debe ser mayor a 5 años ininterrumpidos y sueldo igual o mayor a 40 UMAs)";
    }
}

-(void)showConcepts:(int)value {
    _labelCenterConstraint.constant = -22;
    _buttonCenterConstraint.constant = -22;
    if (_showOn == YES) {
        if (value == 0) {
            [_interestLabel setHidden:NO];
            [_interestAmmountLabel setHidden:NO];
        } else {
            [_interestLabel setHidden:YES];
            [_interestAmmountLabel setHidden:YES];
        }
        [_capitalLabel setHidden:NO];
        [_capitalAmmountLabel setHidden:NO];
        
    } else {
        [_capitalLabel setHidden:YES];
        [_interestLabel setHidden:YES];
        [_capitalAmmountLabel setHidden:YES];
        [_interestAmmountLabel setHidden:YES];
    }
}

@end
