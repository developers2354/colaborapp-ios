//
//  AlertWithdrawSavingsViewController.h
//  KokoTemplate
//
//  Created by SNAKE on 3/16/19.
//  Copyright © 2019 Kokonut. All rights reserved.
//

#import <UIKit/UIKit.h>

NS_ASSUME_NONNULL_BEGIN

@interface AlertWithdrawSavingsViewController : UIViewController
@property Baseblock okButtonAction;
@property (weak, nonatomic) IBOutlet UIImageView *alertImage;
@property (weak, nonatomic) IBOutlet UILabel *messageLabel;
@property (weak, nonatomic) IBOutlet UILabel *folioLabel;
@property (weak, nonatomic) IBOutlet UILabel *dateLabel;
@property (weak, nonatomic) IBOutlet UILabel *timeLabel;
@property (weak, nonatomic) IBOutlet UIButton *okButton;
@property (weak, nonatomic) IBOutlet UIView *contentView;
@property (weak, nonatomic) IBOutlet NSLayoutConstraint *dateLabelHeight;
@property (weak, nonatomic) IBOutlet NSLayoutConstraint *timeLabelHeight;
@property (weak, nonatomic) IBOutlet NSLayoutConstraint *folioLabelHeight;
@property (weak, nonatomic) IBOutlet NSLayoutConstraint *messageLabelConstraint;

-(void) restartView;
-(void) hideTexts;
-(void) setAcceptBlock:(Baseblock)block;

@end

NS_ASSUME_NONNULL_END
