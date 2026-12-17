//
//  TitleDateCalculatorTableViewCell.h
//  KokoTemplate
//
//  Created by Sergio on 16/03/23.
//  Copyright © 2023 Kokonut. All rights reserved.
//

#import <UIKit/UIKit.h>

@interface TitleDateCalculatorTableViewCell : UITableViewCell
@property (weak, nonatomic) IBOutlet UIImageView *stepImage;
@property (weak, nonatomic) IBOutlet UILabel *titleStepLabel;
@property (weak, nonatomic) IBOutlet UILabel *dateStepLabel;

@end
