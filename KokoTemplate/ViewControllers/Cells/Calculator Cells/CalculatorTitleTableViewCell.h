//
//  CalculatorTitleTableViewCell.h
//  KokoTemplate
//
//  Created by Sergio on 16/02/23.
//  Copyright © 2023 Kokonut. All rights reserved.
//

#import <UIKit/UIKit.h>

@interface CalculatorTitleTableViewCell : UITableViewCell
@property (weak, nonatomic) IBOutlet UIImageView *arrowImage;
@property (weak, nonatomic) IBOutlet UILabel *calculatorTitleLabel;
@property (weak, nonatomic) IBOutlet UIView *backView;

@end
