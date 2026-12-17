//
//  FondoAhorroPayrollDetailViewController.h
//  KokoTemplate
//
//  Created by Christian Fernandez on 18/08/18.
//  Copyright © 2018 Kokonut. All rights reserved.
//

#import <UIKit/UIKit.h>
#import "FondoDeAhorroDetalleVO.h"

@interface FondoAhorroPayrollDetailViewController : UIViewController

@property (strong, nonatomic) IBOutlet UILabel *lblTitle;
@property (strong, nonatomic) IBOutlet UILabel *lblAmmount;

-(void) configureTitle:(NSString*)title andAmmount:(NSString*)ammount;


@end
