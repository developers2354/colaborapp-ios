//
//  AlertMovementsViewController.m
//  KokoTemplate
//
//  Created by Sergio on 03/02/22.
//  Copyright © 2022 Kokonut. All rights reserved.
//

#import "AlertMovementsViewController.h"

@interface AlertMovementsViewController ()

@end

@implementation AlertMovementsViewController

- (void)viewDidLoad {
    [super viewDidLoad];
   // [_mainAlertView setBackgroundColor:[Colors coppelBlueAlertBackground]];
    [Styles setBorderForView:_mainAlertView];
    [Styles setBorderForView:_okButton];
}

#pragma mark - IBAction

- (IBAction)okAction:(id)sender {
    [self dismissViewControllerAnimated:YES completion:nil];
    if(_acceptButton != nil)
        _acceptButton();
}

-(void) setAcceptBlock:(Baseblock)block{
    _acceptButton = block;
}

-(void) restartView {
    [self.view setNeedsDisplay];
}

@end
