//
//  MessagePercentageTableViewCell.h
//  KokoTemplate
//
//  Created by Sergio on 08/03/23.
//  Copyright © 2023 Kokonut. All rights reserved.
//

#import <UIKit/UIKit.h>

@interface MessagePercentageTableViewCell : UITableViewCell

@property (weak, nonatomic) IBOutlet UIView *firstContentView;
@property (weak, nonatomic) IBOutlet UIView *secondContentView;
@property (weak, nonatomic) IBOutlet UILabel *firstPercentageLabel;
@property (weak, nonatomic) IBOutlet UILabel *secondPercentajeLabel;
@property (weak, nonatomic) IBOutlet UIView *mainContentView;
@property (weak, nonatomic) IBOutlet NSLayoutConstraint *heightFirstViewConstraint;
@property (weak, nonatomic) IBOutlet NSLayoutConstraint *heightSecondViewConstraint;

@end
