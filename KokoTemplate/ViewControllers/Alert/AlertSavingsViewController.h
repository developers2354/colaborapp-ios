//
//  AlertSavingsViewController.h
//  KokoTemplate
//
//  Created by Sergio on 3/22/19.
//  Copyright © 2019 Kokonut. All rights reserved.
//

#import <UIKit/UIKit.h>

NS_ASSUME_NONNULL_BEGIN

@interface AlertSavingsViewController : UIViewController
@property Baseblock okButtonBase;
@property Baseblock cancelButtonBase;
@property (weak, nonatomic) IBOutlet UIView *contentView;
@property (weak, nonatomic) IBOutlet UIButton *cancelButton;
@property (weak, nonatomic) IBOutlet UIButton *okButton;
@property (weak, nonatomic) IBOutlet UILabel *mainTitleLabel;
@property (weak, nonatomic) IBOutlet UILabel *subTitleLabel;
@property (weak, nonatomic) IBOutlet UILabel *titleLabel;
@property (weak, nonatomic) IBOutlet UILabel *descriptionLabel;
@property (weak, nonatomic) IBOutlet UILabel *ammountabel;
@property (weak, nonatomic) IBOutlet UIButton *okAdditionalButton;
@property (weak, nonatomic) IBOutlet NSLayoutConstraint *descriptionHeight;
-(void) setAcceptBlock:(Baseblock)block;
-(void) setCancelBlock:(Baseblock)block;
-(void) restartView;
-(void) savingsView;

@end

NS_ASSUME_NONNULL_END
