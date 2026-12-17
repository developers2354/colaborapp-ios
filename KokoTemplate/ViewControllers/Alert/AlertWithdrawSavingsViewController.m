//
//  AlertWithdrawSavingsViewController.m
//  KokoTemplate
//
//  Created by SNAKE on 3/16/19.
//  Copyright © 2019 Kokonut. All rights reserved.
//

#import "AlertWithdrawSavingsViewController.h"

@interface AlertWithdrawSavingsViewController ()

@end

@implementation AlertWithdrawSavingsViewController
@synthesize okButtonAction;

- (void)viewDidLoad {
    [super viewDidLoad];
    _okButton.layer.cornerRadius = 5;
    _contentView.layer.cornerRadius = 5;
    // Do any additional setup after loading the view from its nib.
}

- (IBAction)okAction:(id)sender {
    [self dismissViewControllerAnimated:YES completion:nil];
    if(okButtonAction != nil)
        okButtonAction();
}

-(void) restartView {
    [self.view setNeedsDisplay];
}

-(void) hideTexts {
    [_folioLabel setHidden:YES];
    [_dateLabel setHidden:YES];
    [_timeLabel setHidden:YES];
    _timeLabelHeight.constant = 0;
    _dateLabelHeight.constant = 0;
    _folioLabelHeight.constant = 0;
    _messageLabelConstraint.constant = 100;
}

-(void) setAcceptBlock:(Baseblock)block{
    okButtonAction = block;
}

@end
