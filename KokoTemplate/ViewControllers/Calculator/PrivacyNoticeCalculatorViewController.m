//
//  PrivacyNoticeCalculatorViewController.m
//  KokoTemplate
//
//  Created by Sergio on 13/02/23.
//  Copyright © 2023 Kokonut. All rights reserved.
//

#import "PrivacyNoticeCalculatorViewController.h"

@interface PrivacyNoticeCalculatorViewController ()
@property (weak, nonatomic) IBOutlet UIButton *backButton;
@property (weak, nonatomic) IBOutlet UIScrollView *privacyCalculatorScroll;
@property (strong, nonatomic) IBOutlet UIView *privacyCalculatorView;
@property (weak, nonatomic) IBOutlet UIButton *privacyBackButton;
@property (weak, nonatomic) IBOutlet UIView *headerView;

@end

@implementation PrivacyNoticeCalculatorViewController

- (void)viewDidLoad {
    [super viewDidLoad];
    //Añade la vista del contectView al scroll
    [_privacyCalculatorScroll addSubview:_privacyCalculatorView];
    // Do any additional setup after loading the view from its nib.
}

-(void)viewDidLayoutSubviews {
    [super viewDidLayoutSubviews];
    int valueScroll = 0;
    if (IS_IPHONE_X) {
        valueScroll = 100;
    }
    [_privacyCalculatorView setFrame:CGRectMake(0, 0, self.view.frame.size.width, _privacyCalculatorView.frame.size.height + valueScroll + 20)];
    [_privacyCalculatorScroll setContentSize:CGSizeMake(self.view.frame.size.width, self.privacyCalculatorView.frame.size.height + valueScroll + 20)];
    
    //_headerView.layer.shadowColor = [UIColor colorWithRed:0.0f / 255.0f green:32.0f / 255.0f blue:56.0f / 255.0f alpha:0.60f].CGColor;
    _headerView.layer.shadowOffset = CGSizeMake(1, 2);
    _headerView.layer.shadowOpacity = 0.5;
    _headerView.layer.shadowRadius = 5;
    _privacyBackButton.layer.cornerRadius = 5;
}

#pragma mark IBActions

- (IBAction)backButtonAction:(id)sender {
    [self.navigationController popViewControllerAnimated:YES];
}

- (IBAction)backPrivacyViewAction:(id)sender {
    [self.navigationController popViewControllerAnimated:YES];
}


@end
