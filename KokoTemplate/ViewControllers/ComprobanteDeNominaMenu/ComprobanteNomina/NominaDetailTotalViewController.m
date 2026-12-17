//
//  NominaDetailTotalViewController.m
//  KokoTemplate
//
//  Created by Christian Fernandez on 26/08/18.
//  Copyright © 2018 Kokonut. All rights reserved.
//

#import "NominaDetailTotalViewController.h"

@interface NominaDetailTotalViewController ()

@end

@implementation NominaDetailTotalViewController

@synthesize lblAmmount;
@synthesize lblDescription;

- (void)viewDidLoad {
    [super viewDidLoad];
    // Do any additional setup after loading the view from its nib.
}

- (void)didReceiveMemoryWarning {
    [super didReceiveMemoryWarning];
    // Dispose of any resources that can be recreated.
}

-(void) configureDetail:(NSString*)data{
    lblAmmount.text = data;
}

@end
