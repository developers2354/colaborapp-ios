//
//  BeneficiaryRowTableViewCell.h
//  KokoTemplate
//
//  Created by Christian Fernandez on 17/08/18.
//  Copyright © 2018 Kokonut. All rights reserved.
//

#import <UIKit/UIKit.h>

@interface BeneficiaryRowTableViewCell : UITableViewCell
@property (weak, nonatomic) IBOutlet UILabel *lblBeneficiaryName;
@property (weak, nonatomic) IBOutlet UIButton *btnSelect;

-(void) deSelectRow;
-(void) selectRow;
@end
