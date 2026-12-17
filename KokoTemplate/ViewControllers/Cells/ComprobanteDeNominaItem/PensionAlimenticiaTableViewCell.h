//
//  PensionAlimenticiaTableViewCell.h
//  KokoTemplate
//
//  Created by Christian Fernandez on 14/08/18.
//  Copyright © 2018 Kokonut. All rights reserved.
//

#import <UIKit/UIKit.h>

@interface PensionAlimenticiaTableViewCell : UITableViewCell

@property (weak, nonatomic) IBOutlet UILabel *lblTopAmmount;
@property (weak, nonatomic) IBOutlet UILabel *lblTopDate;

@property (weak, nonatomic) IBOutlet UILabel *lblBaseRetentionTitle;
@property (weak, nonatomic) IBOutlet UILabel *lblBaseRetentionAmmount;

@property (weak, nonatomic) IBOutlet UILabel *lblPercentageTitle;
@property (weak, nonatomic) IBOutlet UILabel *lblPercentageAmmount;

@property (weak, nonatomic) IBOutlet UILabel *lblTotalAmmount;


-(void) configureWithData:(UserPayrollsVO*) payrollData;
-(void) configureDetail:(FechasPensionesVO *) data;
-(void) setParentView:(PayrollListDetailViewController *) parent;
@end
