//
//  NominaDetailHeaderViewController.h
//  KokoTemplate
//
//  Created by Christian Fernandez on 26/08/18.
//  Copyright © 2018 Kokonut. All rights reserved.
//

#import <UIKit/UIKit.h>

@interface NominaDetailHeaderViewController : UIViewController

@property(nonatomic, strong) IBOutlet UILabel *lblDescription;
@property(nonatomic, strong) IBOutlet UILabel *lblAmmount;

-(void) configureDetail:(DatosPensionIngresosEgresosVO*)data;

@end
