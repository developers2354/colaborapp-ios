//
//  BenefitsCategoryTableViewCell.h
//  KokoTemplate
//
//  Created by Sergio on 10/23/18.
//  Copyright © 2018 Kokonut. All rights reserved.
//

#import <UIKit/UIKit.h>

NS_ASSUME_NONNULL_BEGIN

@interface BenefitsCategoryTableViewCell : UITableViewCell

@property (weak, nonatomic) IBOutlet UIImageView *benefitsImage;
@property (weak, nonatomic) IBOutlet UILabel *benefitsCategoryLabel;
@property (weak, nonatomic) IBOutlet UILabel *benefitsCategorySubtitleLabel;
@property (weak, nonatomic) IBOutlet UIView *contentView;

@end

NS_ASSUME_NONNULL_END
