//
//  VisionaryTableViewCell.h
//  KokoTemplate
//
//  Created by Sergio on 3/20/20.
//  Copyright © 2020 Kokonut. All rights reserved.
//

#import <UIKit/UIKit.h>

NS_ASSUME_NONNULL_BEGIN

@interface VisionaryTableViewCell : UITableViewCell
@property (weak, nonatomic) IBOutlet UIImageView *previewImage;
@property (weak, nonatomic) IBOutlet UILabel *titleImageLabel;
@property (weak, nonatomic) IBOutlet UILabel *dateLabel;
@property (weak, nonatomic) IBOutlet UILabel *viewsLabel;
@property (weak, nonatomic) IBOutlet UIView *viewContainerView;
@property (weak, nonatomic) IBOutlet UIImageView *notifyNewRed;
@property (weak, nonatomic) IBOutlet NSLayoutConstraint *notifyNewWidthtConstraint;
@property (weak, nonatomic) IBOutlet UIView *visitView;
@property (weak, nonatomic) IBOutlet UILabel *updateLabel;
@end

NS_ASSUME_NONNULL_END
