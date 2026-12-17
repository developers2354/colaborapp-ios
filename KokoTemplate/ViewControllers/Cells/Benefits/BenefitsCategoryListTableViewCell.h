//
//  BenefitsCategoryListTableViewCell.h
//  KokoTemplate
//
//  Created by Sergio on 10/25/18.
//  Copyright © 2018 Kokonut. All rights reserved.
//

#import <UIKit/UIKit.h>

NS_ASSUME_NONNULL_BEGIN

@interface BenefitsCategoryListTableViewCell : UITableViewCell
@property (weak, nonatomic) IBOutlet UIImageView *benefitCuponLogoImage;
@property (weak, nonatomic) IBOutlet UILabel *percentageLabel;

@end

NS_ASSUME_NONNULL_END
