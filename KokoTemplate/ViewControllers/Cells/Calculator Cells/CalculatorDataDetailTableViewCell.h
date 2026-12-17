//
//  CalculatorDataDetailTableViewCell.h
//  KokoTemplate
//
//  Created by Sergio on 16/02/23.
//  Copyright © 2023 Kokonut. All rights reserved.
//

#import <UIKit/UIKit.h>
#import "RCEasyTipView.h"

@interface CalculatorDataDetailTableViewCell : UITableViewCell <RCEasyTipViewDelegate> {
    UIViewController *vcStandBy;
}

@property (weak, nonatomic) IBOutlet UILabel *titleLabel;
@property (weak, nonatomic) IBOutlet UILabel *ammountLabel;
@property (weak, nonatomic) IBOutlet UIButton *toolTipButton;
@property (nonatomic, assign) int option;
-(void)mainVC:(UIViewController *)vc;
@property (weak, nonatomic) IBOutlet UILabel *lineBackGroundView;

@end

