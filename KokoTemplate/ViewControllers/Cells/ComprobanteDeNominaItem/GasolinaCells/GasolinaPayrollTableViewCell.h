//
//  GasolinaPayrollTableViewCell.h
//  KokoTemplate
//
//  Created by Christian Fernandez on 14/08/18.
//  Copyright © 2018 Kokonut. All rights reserved.
//

#import <UIKit/UIKit.h>
#import "GasolinaValeItemViewController.h"
@class PayrollListDetailViewController;

@interface GasolinaPayrollTableViewCell : UITableViewCell

@property (weak, nonatomic) IBOutlet UILabel *lblTopAmmount;
@property (weak, nonatomic) IBOutlet UILabel *lblTopDate;

-(void) setParentView:(PayrollListDetailViewController *) parent andIndex:(NSIndexPath*) indexPath;
-(void) configureWithData:(UserPayrollsVO*) payrollData;
-(void) configureDetail:(NSMutableArray*) data;
-(long) getHeightForThisRow;
-(void) setParentView:(PayrollListDetailViewController *) parent;
-(NSMutableArray*)getTotalItemsArray:(NSMutableArray *) detailData;
@end
