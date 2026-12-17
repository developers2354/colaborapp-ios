//
//  CalculatorDataShowTableViewCell.h
//  KokoTemplate
//
//  Created by Sergio on 16/02/23.
//  Copyright © 2023 Kokonut. All rights reserved.
//

#import <UIKit/UIKit.h>

@interface CalculatorDataShowTableViewCell : UITableViewCell
@property (weak, nonatomic) IBOutlet UIView *backView;
@property (weak, nonatomic) IBOutlet UILabel *ageLabel;
@property (weak, nonatomic) IBOutlet UILabel *antiquityLabel;
@property (weak, nonatomic) IBOutlet UILabel *baseSalariLabel;
@property (weak, nonatomic) IBOutlet UILabel *baseSalaryTitle;

@end
