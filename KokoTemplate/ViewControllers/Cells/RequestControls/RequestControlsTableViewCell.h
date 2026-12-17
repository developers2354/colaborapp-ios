//
//  RequestControlsTableViewCell.h
//  KokoTemplate
//
//  Created by Sergio on 4/1/19.
//  Copyright © 2019 Kokonut. All rights reserved.
//

#import <UIKit/UIKit.h>

NS_ASSUME_NONNULL_BEGIN

@interface RequestControlsTableViewCell : UITableViewCell
@property (weak, nonatomic) IBOutlet UILabel *requestNumberLabel;
@property (weak, nonatomic) IBOutlet UILabel *complementLabel;
@property (weak, nonatomic) IBOutlet UILabel *travelDestinyLabel;
@property (weak, nonatomic) IBOutlet UILabel *startDateLabel;
@property (weak, nonatomic) IBOutlet UILabel *endDateLabel;
@property (weak, nonatomic) IBOutlet UILabel *statusLabel;
-(void)statusView:(int)colorNumber text:(NSString*)message;
@property (weak, nonatomic) IBOutlet NSLayoutConstraint *travelDestinyTopConstraint;
@property (weak, nonatomic) IBOutlet NSLayoutConstraint *requestNumberTopConstraint;
@property (weak, nonatomic) IBOutlet NSLayoutConstraint *startDateTopConstraint;
@property (weak, nonatomic) IBOutlet NSLayoutConstraint *travelDestinyWidth;
@property (weak, nonatomic) IBOutlet NSLayoutConstraint *travelLeftConstraint;
@property (weak, nonatomic) IBOutlet NSLayoutConstraint *endDateRightConstraint;
@property (weak, nonatomic) IBOutlet NSLayoutConstraint *startDateRightConstraint;
@property (weak, nonatomic) IBOutlet NSLayoutConstraint *statusLabelTopConstraint;


@property (weak, nonatomic) IBOutlet UILabel *workerNameLabel;
-(void)nameView;

@end

NS_ASSUME_NONNULL_END
