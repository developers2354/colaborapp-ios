//
//  NominaDetailHeaderViewController.m
//  KokoTemplate
//
//  Created by Christian Fernandez on 26/08/18.
//  Copyright © 2018 Kokonut. All rights reserved.
//

#import "NominaDetailHeaderViewController.h"

@interface NominaDetailHeaderViewController ()

@end

@implementation NominaDetailHeaderViewController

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

-(void) configureDetail:(DatosPensionIngresosEgresosVO*)data{
    lblDescription.text = data.cdescripcionmovimiento;
    lblAmmount.text = data.mimporte;
}

@end
