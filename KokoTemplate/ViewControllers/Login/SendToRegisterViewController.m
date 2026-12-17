//
//  SendToRegisterViewController.m
//  KokoTemplate
//
//  Created by Sergio on 9/12/18.
//  Copyright © 2018 Kokonut. All rights reserved.
//

#import "SendToRegisterViewController.h"

@interface SendToRegisterViewController ()

@property (weak, nonatomic) IBOutlet UIButton *goToButton;
@property (weak, nonatomic) IBOutlet UIImageView *stepsImage;

@end

@implementation SendToRegisterViewController

- (void)viewDidLoad {
    [super viewDidLoad];
    _goToButton.layer.cornerRadius = 5;
    if (IS_IPHONE_X || IS_IPHONE_XR) {
        _stepsImage.image = [UIImage imageNamed:@"instrucciones"];
    }
    // Do any additional setup after loading the view from its nib.
}

- (void)didReceiveMemoryWarning {
    [super didReceiveMemoryWarning];
    // Dispose of any resources that can be recreated.
}

- (IBAction)openURLAction:(id)sender {
    [[UIApplication sharedApplication] openURL:[NSURL URLWithString: @"https://www.coppel.com/"] options:@{} completionHandler:^(BOOL success) {}];
}

- (IBAction)backToLoginAction:(id)sender {
    [self.navigationController popViewControllerAnimated:YES];
}



@end
