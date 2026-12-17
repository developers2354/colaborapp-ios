//
//  GasolinaValeItemViewController.m
//  KokoTemplate
//
//  Created by Christian Fernandez on 24/08/18.
//  Copyright © 2018 Kokonut. All rights reserved.
//

#import "GasolinaValeItemViewController.h"

@interface GasolinaValeItemViewController ()

@end

@implementation GasolinaValeItemViewController

@synthesize topValeNumber;
@synthesize lblProviderTitle;
@synthesize lblProviderValue;
@synthesize lblFacturaTitle;
@synthesize lblFacturaValue;
@synthesize lblCityTitle;
@synthesize lblCityValue;
@synthesize lblDateTitle;
@synthesize lblDateValue;
@synthesize lblAmmountTitle;
@synthesize lblAmmountValue;
@synthesize lblFactorTitle;
@synthesize lblFactorValue;
@synthesize lblAditionalTitle;
@synthesize lblAditionalValue;

- (void)viewDidLoad {
    [super viewDidLoad];
    // Do any additional setup after loading the view from its nib.
}

- (void)didReceiveMemoryWarning {
    [super didReceiveMemoryWarning];
    // Dispose of any resources that can be recreated.
}

-(void) configureWithDetail:(FechaGasolinaVO*) data{
    topValeNumber.text = data.valen;
    lblProviderValue.text = data.nombreproveedor;
    lblFacturaValue.text = data.factura;
    lblCityValue.text = [NSString stringWithFormat:@"%@", data.numerociudad];
    lblDateValue.text = data.fecha_vale;
    lblFactorValue.text = [NSString stringWithFormat:@"%@", data.factor];
    lblAditionalValue.text = [NSString stringWithFormat:@"%@", data.adicional];
    
}

- (IBAction)sendAction:(id)sender {
    //NSLog(@"Entro enviar");
}


@end
