//
//  HolidayOptionsCollectionViewCell.h
//  KokoTemplate
//
//  Created by Sergio on 19/01/22.
//  Copyright © 2022 Kokonut. All rights reserved.
//

#import <UIKit/UIKit.h>

NS_ASSUME_NONNULL_BEGIN

@interface HolidayOptionsCollectionViewCell : UICollectionViewCell
@property (weak, nonatomic) IBOutlet UIImageView *iconOptionImage;
@property (weak, nonatomic) IBOutlet UIView *contentOptionView;
@property (weak, nonatomic) IBOutlet UILabel *accessTextLabel;

@end

NS_ASSUME_NONNULL_END
