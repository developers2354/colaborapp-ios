//
//  OptionCollectionViewCell.h
//  KokoTemplate
//
//  Created by Sergio on 01/12/20.
//  Copyright © 2020 Kokonut. All rights reserved.
//

#import <UIKit/UIKit.h>

NS_ASSUME_NONNULL_BEGIN

@interface OptionCollectionViewCell : UICollectionViewCell

@property (weak, nonatomic) IBOutlet UILabel *optionLabel;
@property (weak, nonatomic) IBOutlet UIImageView *selectedImage;

@end

NS_ASSUME_NONNULL_END
