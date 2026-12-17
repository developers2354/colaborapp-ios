//
//  AlertMessageViewController.h
//  KokoTemplate
//
//  Created by Christian on 08/01/18.
//  Copyright © 2018 Kokonut. All rights reserved.
//

#import <UIKit/UIKit.h>

@interface AlertMessageViewController : UIViewController
@property (strong, nonatomic) Baseblock actionBlock;
@property (weak, nonatomic) IBOutlet UIButton *btnClose;
@property (weak, nonatomic) IBOutlet UIImageView *imgMain;
@property (weak, nonatomic) IBOutlet UILabel *lblDescription;
@property (strong, nonatomic) IBOutlet UIBaseButton *btnMainAction;
@property (weak, nonatomic) IBOutlet UILabel *lblTitle;
@property (strong, nonatomic) NSString *urlString;

-(void)hideActionButton:(BOOL)hide;
-(void)hideDescriptionLabel:(BOOL)hide;
-(void)setImageFullscreen:(BOOL)hide;
-(void)hideCloseButton:(NSString *) value;
-(void)setAlertAction:(NSString*)action;
-(void)setTitleText:(NSString*)title;
-(void)setCompletioningHandler:(Baseblock)completion;
-(void)showImage:(NSString*)image;
@end
