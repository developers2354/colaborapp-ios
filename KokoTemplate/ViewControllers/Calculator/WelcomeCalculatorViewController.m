//
//  WelcomeCalculatorViewController.m
//  KokoTemplate
//
//  Created by Sergio on 13/02/23.
//  Copyright © 2023 Kokonut. All rights reserved.
//

#import "WelcomeCalculatorViewController.h"
#import "PrivacyNoticeCalculatorViewController.h"
#import "InformationModalCalculatorViewController.h"
#import "Step1CalculatorViewController.h"

@interface WelcomeCalculatorViewController () {
    SWRevealViewController *revealController;
}


@property (weak, nonatomic) IBOutlet UIButton *checkButtonPrivacy;
@property (weak, nonatomic) IBOutlet UIButton *privacyNoticeButton;
@property (weak, nonatomic) IBOutlet UIButton *startCalculatorButton;
@property (weak, nonatomic) IBOutlet UIButton *backButton;
@property (weak, nonatomic) IBOutlet UIView *headerView;
@property (nonatomic) BOOL checkOn;

@end

@implementation WelcomeCalculatorViewController

- (void)viewDidLoad {
    [super viewDidLoad];
    //Menu
    [_startCalculatorButton setExclusiveTouch:YES];
    [_privacyNoticeButton setExclusiveTouch:YES];
    [_backButton setExclusiveTouch:YES];
    [_checkButtonPrivacy setExclusiveTouch:YES];
    [self privacyButtonUISetup];
    revealController = [self revealViewController];
    if (revealController) {
        revealController.delegate = self;
        [revealController panGestureRecognizer];
        [revealController tapGestureRecognizer];
        //Add an image to your project & set that image here.
        
        [revealController.panGestureRecognizer setEnabled:YES];
        [revealController.tapGestureRecognizer setEnabled:YES];
        
        // Origin Validation
        UserVO *user = [SimplePersistance GetUserInfo];
        if(user.beneficiosDesdeMenu){
            [_backButton addTarget:revealController action:@selector(revealToggle:) forControlEvents:UIControlEventTouchUpInside];
        }
    }
}

-(void)viewDidLayoutSubviews {
    [super viewDidLayoutSubviews];
    _headerView.layer.shadowColor = [UIColor colorWithRed:0.0f / 255.0f green:32.0f / 255.0f blue:56.0f / 255.0f alpha:0.60f].CGColor;
    _headerView.layer.shadowOffset = CGSizeMake(1, 2);
    _headerView.layer.shadowOpacity = 0.5;
    _headerView.layer.shadowRadius = 5;
    _startCalculatorButton.layer.cornerRadius = 5;
}

#pragma mark UI

-(void)privacyButtonUISetup {
    NSString *title = @"Aviso de privacidad.";
    NSDictionary *attrs = @{
        NSForegroundColorAttributeName: [UIColor colorNamed:@"Hyperlinks_Calculadora"],
        NSUnderlineStyleAttributeName: @(NSUnderlineStyleSingle)
    };

    NSAttributedString *attributedTitle =
        [[NSAttributedString alloc] initWithString:title attributes:attrs];

    [_privacyNoticeButton setAttributedTitle:attributedTitle forState:UIControlStateNormal];
}

#pragma mark IBAction

- (IBAction)checkButtonPrivacyAction:(id)sender {
    if (_checkOn != YES) {
        _checkOn = YES;
        [_checkButtonPrivacy setImage:[UIImage imageNamed:@"checkBoxOn"] forState: UIControlStateNormal];
        [_startCalculatorButton setAlpha:1.0];
        [_startCalculatorButton setUserInteractionEnabled:YES];
    } else {
        _checkOn = NO;
        [_checkButtonPrivacy setImage:[UIImage imageNamed:@"checkBox"] forState: UIControlStateNormal];
        [_startCalculatorButton setAlpha:0.16];
        [_startCalculatorButton setUserInteractionEnabled:NO];
    }
}

- (IBAction)privacyNoticeAction:(id)sender {
    PrivacyNoticeCalculatorViewController *contentView = [[PrivacyNoticeCalculatorViewController alloc]initWithNibName:@"PrivacyNoticeCalculatorViewController" bundle:[NSBundle mainBundle]];
    [self.navigationController pushViewController:contentView animated:YES];
}

- (IBAction)startCalculatorAction:(id)sender {
    if (_checkOn == YES) {
        InformationModalCalculatorViewController *navigation = [[InformationModalCalculatorViewController alloc]initWithNibName:@"InformationModalCalculatorViewController" bundle:[NSBundle mainBundle]];
        navigation.modalPresentationStyle = UIModalPresentationFullScreen;
        navigation.modalPresentationStyle = UIModalPresentationCustom;
        navigation.delegate = self;
        [self presentViewController:navigation animated:YES completion:nil];
    }
}

- (IBAction)backButtonAction:(id)sender {
    [self.navigationController popViewControllerAnimated:YES];
}


#pragma mark DelegateAction

- (void)closeModal {
    [self dismissViewControllerAnimated:YES completion:nil];
    Step1CalculatorViewController *contentView = [[Step1CalculatorViewController alloc]initWithNibName:@"Step1CalculatorViewController" bundle:[NSBundle mainBundle]];
    [self.navigationController pushViewController:contentView animated:YES];
}

@end
