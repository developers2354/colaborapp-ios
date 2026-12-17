//
//  FondoAhorroPayrollDetailViewController.m
//  KokoTemplate
//
//  Created by Christian Fernandez on 18/08/18.
//  Copyright © 2018 Kokonut. All rights reserved.

#import "FondoAhorroPayrollDetailViewController.h"

@interface FondoAhorroPayrollDetailViewController ()

@end

@implementation FondoAhorroPayrollDetailViewController

@synthesize lblTitle;
@synthesize lblAmmount;

- (void)viewDidLoad {
    [super viewDidLoad];
    // Do any additional setup after loading the view from its nib.
    lblTitle.text = @"HOLA";
    lblAmmount.text = @"MUNDO";
}

- (void)didReceiveMemoryWarning {
    [super didReceiveMemoryWarning];
    // Dispose of any resources that can be recreated.
}

/*
#pragma mark - Navigation

// In a storyboard-based application, you will often want to do a little preparation before navigation
- (void)prepareForSegue:(UIStoryboardSegue *)segue sender:(id)sender {
    // Get the new view controller using [segue destinationViewController].
    // Pass the selected object to the new view controller.
}
*/

-(void) configureTitle:(NSString*)title andAmmount:(NSString*)ammount{
    self.lblTitle.text = title;
    self.lblAmmount.text = ammount;
    [self viewWillLayoutSubviews];
}

-(void) viewWillLayoutSubviews{
    [super viewWillLayoutSubviews];
}

@end
