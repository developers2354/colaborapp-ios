//
//  AlertWithTextFieldViewControllerViewController.h
//  KokoTemplate
//
//  Created by Sergio on 8/23/18.
//  Copyright © 2018 Kokonut. All rights reserved.
//

#import <UIKit/UIKit.h>
#import "UITextFormWhiteLine.h"

@protocol AlertWithTextFieldDelegate <NSObject>
@optional
-(void)getMail:(NSString*)mail;
@end

@interface AlertWithTextFieldViewControllerViewController : UIViewController
@property(nonatomic,weak)id <AlertWithTextFieldDelegate>delegate;
@property Baseblock okButton;
@property (weak, nonatomic) IBOutlet UIView *alertView;
@property (weak, nonatomic) IBOutlet UILabel *alertTitleLabel;
@property (weak, nonatomic) IBOutlet UILabel *alertMessageLabel;
@property (weak, nonatomic) IBOutlet UITextFormWhiteLine *alertMailTextField;
@property (weak, nonatomic) IBOutlet UIButton *alertAceptButton;
@property (weak, nonatomic) IBOutlet NSLayoutConstraint *titleTopConstraint;
@property (weak, nonatomic) IBOutlet NSLayoutConstraint *buttonBottomConstraint;
@property (weak, nonatomic) IBOutlet NSLayoutConstraint *messageLabelHeightConstraint;
@property (weak, nonatomic) IBOutlet NSLayoutConstraint *messageToTextFieldConstraint;
@property (weak, nonatomic) IBOutlet NSLayoutConstraint *iconToLabelConstraint;
@property (weak, nonatomic) IBOutlet NSLayoutConstraint *buttonHeightConstraint;
@property (weak, nonatomic) IBOutlet NSLayoutConstraint *viewTopConstraint;
@property (weak, nonatomic) IBOutlet NSLayoutConstraint *viewBottomCronstraint;
@property (weak, nonatomic) IBOutlet UILabel *errorLabel;

-(void) setAcceptBlock:(Baseblock)block;

@end
