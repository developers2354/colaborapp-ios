//
//  GasolinaValeItemViewController.h
//  KokoTemplate
//
//  Created by Christian Fernandez on 24/08/18.
//  Copyright © 2018 Kokonut. All rights reserved.
//

#import <UIKit/UIKit.h>

@interface GasolinaValeItemViewController : UIViewController

@property (weak, nonatomic) IBOutlet UILabel *topValeNumber;
@property (weak, nonatomic) IBOutlet UILabel *lblProviderTitle;
@property (weak, nonatomic) IBOutlet UILabel *lblProviderValue;
@property (weak, nonatomic) IBOutlet UILabel *lblFacturaTitle;
@property (weak, nonatomic) IBOutlet UILabel *lblFacturaValue;
@property (weak, nonatomic) IBOutlet UILabel *lblCityTitle;
@property (weak, nonatomic) IBOutlet UILabel *lblCityValue;
@property (weak, nonatomic) IBOutlet UILabel *lblDateTitle;
@property (weak, nonatomic) IBOutlet UILabel *lblDateValue;
@property (weak, nonatomic) IBOutlet UILabel *lblAmmountTitle;
@property (weak, nonatomic) IBOutlet UILabel *lblAmmountValue;
@property (weak, nonatomic) IBOutlet UILabel *lblFactorTitle;
@property (weak, nonatomic) IBOutlet UILabel *lblFactorValue;
@property (weak, nonatomic) IBOutlet UILabel *lblAditionalTitle;
@property (weak, nonatomic) IBOutlet UILabel *lblAditionalValue;
@property (weak, nonatomic) IBOutlet UIButton *sendButton;

-(void) configureWithDetail:(FechaGasolinaVO*) data;

@end
