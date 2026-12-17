//
//  HolidayManagerOptionsCollectionViewCell.h
//  KokoTemplate
//
//  Created by Sergio on 19/01/22.
//  Copyright © 2022 Kokonut. All rights reserved.
//

#import <UIKit/UIKit.h>

NS_ASSUME_NONNULL_BEGIN

@interface HolidayManagerOptionsCollectionViewCell : UICollectionViewCell
@property (weak, nonatomic) IBOutlet UIView *optionHolidayView;
@property (weak, nonatomic) IBOutlet UIImageView *optionImage;
@property (weak, nonatomic) IBOutlet UILabel *optionTextLabel;

@end

NS_ASSUME_NONNULL_END
