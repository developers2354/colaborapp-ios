//
//  DaysBonusCollectionViewCell.h
//  KokoTemplate
//
//  Created by Sergio on 07/01/21.
//  Copyright © 2021 Kokonut. All rights reserved.
//

#import <UIKit/UIKit.h>

NS_ASSUME_NONNULL_BEGIN

@interface DaysBonusCollectionViewCell : UICollectionViewCell
@property (weak, nonatomic) IBOutlet UILabel *dayLabel;
@property (weak, nonatomic) IBOutlet UILabel *dateSelectLabel;

@end

NS_ASSUME_NONNULL_END
