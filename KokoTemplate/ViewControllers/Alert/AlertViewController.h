//
//  AlertViewController.h
//  KokoTemplate
//
//  Created by Christian on 29/11/17.
//  Copyright © 2017 Kokonut. All rights reserved.
//

#import "ViewController.h"
#import "UIBaseButton.h"

@interface AlertViewController : UIViewController
@property Baseblock okButton;
@property Baseblock cancelButton;
@property (weak, nonatomic) IBOutlet UILabel *lblTitle;
@property (weak, nonatomic) IBOutlet UILabel *lblMessage;
@property (weak, nonatomic) IBOutlet UIBaseButton *btnAccept;
@property (weak, nonatomic) IBOutlet UIBaseButton *btnCancel;
@property (weak, nonatomic) IBOutlet UIView *alertView;
@property (weak, nonatomic) IBOutlet UIBaseButton *secondBtnAccept;
@property (weak, nonatomic) IBOutlet UIImageView *alertImage;
@property (weak, nonatomic) IBOutlet NSLayoutConstraint *lblMessageHeightCheck;
@property (assign, nonatomic) BOOL askPermissions;
@property (assign, nonatomic) BOOL newStyle;
@property (weak, nonatomic) IBOutlet NSLayoutConstraint *lblMessageTobtnOk;    //16
@property (weak, nonatomic) IBOutlet NSLayoutConstraint *lblTitleHeight;       //21
@property (weak, nonatomic) IBOutlet NSLayoutConstraint *lblTitleTolblMessage; //8
@property (weak, nonatomic) IBOutlet NSLayoutConstraint *alertViewHeight;      //333
-(void) setAcceptBlock:(Baseblock)block;
-(void) setCancelBlock:(Baseblock)block;
-(void) imageHidden;
-(void) titleHidden;
-(void) messageHidden;
-(void) buttonCancelHidden;
-(void) restartView;
-(void) sendDownloadImage;
-(void) letterSendDownloadImage;
-(void) correctSizeFromTwoButton;
-(void) messageFull;
@end
