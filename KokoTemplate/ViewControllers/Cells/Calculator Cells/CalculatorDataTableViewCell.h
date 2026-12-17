//
//  CalculatorDataTableViewCell.h
//  KokoTemplate
//
//  Created by Sergio on 16/02/23.
//  Copyright © 2023 Kokonut. All rights reserved.
//

#import <UIKit/UIKit.h>
#import "RCEasyTipView.h"

@protocol CalculatorDataTableViewCellDelegate <NSObject>
@optional
-(void)pressToolTip;
@end

@interface CalculatorDataTableViewCell : UITableViewCell <RCEasyTipViewDelegate> {
    UIViewController *vcStandBy;
}
@property (weak, nonatomic) IBOutlet UILabel *titleData;
@property (weak, nonatomic) IBOutlet UIButton *tooltipButton;
@property (weak, nonatomic) IBOutlet UIView *contentDataView;
-(void)mainVC:(UIViewController *)vc;

@property (weak, nonatomic) IBOutlet UILabel *capitalLabel;
@property (weak, nonatomic) IBOutlet UILabel *capitalAmmountLabel;
@property (weak, nonatomic) IBOutlet UILabel *interestLabel;
@property (weak, nonatomic) IBOutlet UILabel *interestAmmountLabel;
@property (nonatomic, assign) int option;
@property (nonatomic) BOOL showOn;
-(void)showConcepts:(int)value;
@property(nonatomic,weak)id <CalculatorDataTableViewCellDelegate>delegate;
@property (weak, nonatomic) IBOutlet NSLayoutConstraint *labelCenterConstraint;
@property (weak, nonatomic) IBOutlet NSLayoutConstraint *buttonCenterConstraint;

@end
