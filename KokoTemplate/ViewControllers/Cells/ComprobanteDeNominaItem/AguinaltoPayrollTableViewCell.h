//
//  AguinaltoPayrollTableViewCell.h
//  KokoTemplate
//
//  Created by Christian Fernandez on 14/08/18.
//  Copyright © 2018 Kokonut. All rights reserved.
//

#import <UIKit/UIKit.h>

@interface AguinaltoPayrollTableViewCell : UITableViewCell

@property (weak, nonatomic) IBOutlet UILabel *lblTopAmmount;
@property (weak, nonatomic) IBOutlet UILabel *lblTopDate;

@property (weak, nonatomic) IBOutlet UILabel *lblAguinaldoTitle;
@property (weak, nonatomic) IBOutlet UILabel *lblAguinaldoAmmount;

@property (weak, nonatomic) IBOutlet UILabel *lblIsrTitle;
@property (weak, nonatomic) IBOutlet UILabel *lblIsrAmmount;

@property (weak, nonatomic) IBOutlet UILabel *lblTotalAmmount;

-(void) configureWithData:(UserPayrollsVO*) payrollData;
-(void) configureAguinaldoDetail:(FechasAguinaldoVO*) data;
-(void) configureISRDetail:(FechasAguinaldoVO*) data;
-(void) setParentView:(PayrollListDetailViewController *) parent;
@end
