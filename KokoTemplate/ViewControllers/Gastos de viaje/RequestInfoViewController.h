//
//  RequestInfoViewController.h
//  KokoTemplate
//
//  Created by Sergio on 4/1/19.
//  Copyright © 2019 Kokonut. All rights reserved.
//

#import <UIKit/UIKit.h>

NS_ASSUME_NONNULL_BEGIN

@interface RequestInfoViewController : UIViewController

@property (weak, nonatomic) IBOutlet UIView *profileView;
@property (weak, nonatomic) IBOutlet NSLayoutConstraint *profileViewHeight;
@property (weak, nonatomic) IBOutlet UIImageView *profileImage;
@property (weak, nonatomic) IBOutlet UILabel *workerNameLabel;
@property (weak, nonatomic) IBOutlet UILabel *employeNumberLabel;
@property (weak, nonatomic) IBOutlet UILabel *employLabel;
@property (weak, nonatomic) IBOutlet NSLayoutConstraint *profileLeadingConstraint;

@property (weak, nonatomic) IBOutlet NSLayoutConstraint *profileImageWidth;
@property (weak, nonatomic) IBOutlet NSLayoutConstraint *profileImageHeight;

@property (weak, nonatomic) IBOutlet UILabel *controlTitleLabel;
@property (weak, nonatomic) IBOutlet UILabel *complementTitleLabel;

@property (weak, nonatomic) IBOutlet UILabel *controlLabel;
@property (weak, nonatomic) IBOutlet NSLayoutConstraint *controlLabelWidth;

@property (weak, nonatomic) IBOutlet UILabel *travelDestinyLabel;
@property (weak, nonatomic) IBOutlet UILabel *startDateLabel;
@property (weak, nonatomic) IBOutlet UILabel *endDateLabel;
@property (weak, nonatomic) IBOutlet UILabel *statusLabel;
@property (strong, nonatomic) IBOutlet UIView *requestMainView;
@property (weak, nonatomic) IBOutlet NSLayoutConstraint *itineraryToDestinyOpConstraint;
@property (weak, nonatomic) IBOutlet NSLayoutConstraint *dateEndToStatusLeadingConstraint;

@property (weak, nonatomic) IBOutlet NSLayoutConstraint *startDateToDateTopConstraint;
@property (weak, nonatomic) IBOutlet NSLayoutConstraint *destinyLabelWidthConstraint;
@property (weak, nonatomic) IBOutlet NSLayoutConstraint *travelToDateLeadingCOnstraint;


-(void)statusView:(int)colorNumber text:(NSString*)message;
-(void)viewWithoutImage;

@end

NS_ASSUME_NONNULL_END
