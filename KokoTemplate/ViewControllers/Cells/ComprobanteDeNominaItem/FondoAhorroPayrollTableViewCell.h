//
//  FondoAhorroPayrollTableViewCell.h
//  KokoTemplate
//
//  Created by Christian Fernandez on 14/08/18.
//  Copyright © 2018 Kokonut. All rights reserved.
//

#import <UIKit/UIKit.h>

@interface FondoAhorroPayrollTableViewCell : UITableViewCell

@property(nonatomic, strong) UserPayrollsVO *data;
@property (nonatomic, strong) IBOutlet UILabel *lblAmmount;
@property (nonatomic, strong) IBOutlet UILabel *lblTopDate;

-(void) configureCellWithData:(UserPayrollsVO *)payrollData;
-(void) setParentView:(PayrollListDetailViewController *) parent;

@end
