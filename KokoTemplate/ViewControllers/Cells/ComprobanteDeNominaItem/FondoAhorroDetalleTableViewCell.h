//
//  FondoAhorroDetalleTableViewCell.h
//  KokoTemplate
//
//  Created by Christian Fernandez on 18/08/18.
//  Copyright © 2018 Kokonut. All rights reserved.
//

#import <UIKit/UIKit.h>
#import "FondoDeAhorroDetalleVO.h"
#import "FondoAhorroPayrollDetailViewController.h"


@interface FondoAhorroDetalleTableViewCell : UITableViewCell

@property (weak, nonatomic) IBOutlet UILabel *topTitle;
@property (weak, nonatomic) IBOutlet UILabel *topAmmount;
@property (weak, nonatomic) IBOutlet UIImageView *imgExpand;


-(void) configureTopData:(NSMutableArray*) data topValue:(NSArray*)top andSection:(int) section title:(NSString*) title;


@end
