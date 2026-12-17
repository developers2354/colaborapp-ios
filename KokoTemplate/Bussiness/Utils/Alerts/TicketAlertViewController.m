//
//  TicketAlertViewController.m
//  KokoTemplate
//
//  Created by Sergio on 20/09/21.
//  Copyright © 2021 Kokonut. All rights reserved.
//

#import "TicketAlertViewController.h"

@interface TicketAlertViewController ()

@end

@implementation TicketAlertViewController
@synthesize okButton;
@synthesize actionButton;

- (void)viewDidLoad {
    [super viewDidLoad];
    // Do any additional setup after loading the view from its nib.
}

-(void)viewDidLayoutSubviews {
    [super viewDidLayoutSubviews];
    okButton.layer.cornerRadius = 5;
    _mainContentView.layer.cornerRadius = 5;
}


- (IBAction)okAction:(id)sender {
    [self dismissViewControllerAnimated:YES completion:nil];
    if(actionButton != nil)
        actionButton();
}

-(void) restartView {
    [self.view setNeedsDisplay];
}

-(void) setAcceptBlock:(Baseblock)block {
    actionButton = block;
}

@end
