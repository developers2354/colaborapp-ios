//
//  AlertSavingsViewController.m
//  KokoTemplate
//
//  Created by Sergio on 3/22/19.
//  Copyright © 2019 Kokonut. All rights reserved.
//

#import "AlertSavingsViewController.h"

@interface AlertSavingsViewController ()
@property (weak, nonatomic) IBOutlet NSLayoutConstraint *subTitleHeight;
@property (weak, nonatomic) IBOutlet NSLayoutConstraint *titleLabelHeight;

@end

@implementation AlertSavingsViewController
@synthesize okButtonBase;
@synthesize cancelButtonBase;

- (void)viewDidLoad {
    [super viewDidLoad];
    _cancelButton.layer.cornerRadius = 5;
    _okButton.layer.cornerRadius = 5;
    _contentView.layer.cornerRadius = 5;
    _okAdditionalButton.layer.cornerRadius = 5;
    // Do any additional setup after loading the view from its nib.
}

-(void)restartView {
    [self.view setNeedsDisplay];
}

-(void)savingsView {
    _subTitleHeight.constant = 0;
    _titleLabelHeight.constant = 0;
}

-(void) setAcceptBlock:(Baseblock)block{
    okButtonBase = block;
}

-(void) setCancelBlock:(Baseblock)block {
    cancelButtonBase = block;
}

- (IBAction)cancelAction:(id)sender {
    [self dismissViewControllerAnimated:YES completion:nil];
    if(cancelButtonBase != nil)
        cancelButtonBase();
}

- (IBAction)okAction:(id)sender {
    [self dismissViewControllerAnimated:YES completion:nil];
    if(okButtonBase != nil)
        okButtonBase();
}

- (IBAction)okAdditionalAction:(id)sender {
    [self dismissViewControllerAnimated:YES completion:nil];
}

@end
