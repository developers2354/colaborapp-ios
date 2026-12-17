//
//  MessageCenterViewController.m
//  KokoTemplate
//
//  Created by Sergio on 7/13/18.
//  Copyright © 2018 Kokonut. All rights reserved.
//

#import "MessageCenterViewController.h"

@interface MessageCenterViewController ()

@end

@implementation MessageCenterViewController

- (void)viewDidLoad {
    [super viewDidLoad];
    // Do any additional setup after loading the view from its nib.
}

- (void)didReceiveMemoryWarning {
    [super didReceiveMemoryWarning];
    // Dispose of any resources that can be recreated.
}

- (IBAction)backToHomeAction:(id)sender {
     [self.navigationController popViewControllerAnimated:YES];
}

@end
