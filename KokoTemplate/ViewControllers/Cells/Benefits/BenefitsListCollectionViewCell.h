//
//  BenefitsListCollectionViewCell.h
//  KokoTemplate
//
//  Created by Sergio on 25/03/21.
//  Copyright © 2021 Kokonut. All rights reserved.
//

#import <UIKit/UIKit.h>

@interface BenefitsListCollectionViewCell : UICollectionViewCell
@property (weak, nonatomic) IBOutlet UIView *completeView;
@property (weak, nonatomic) IBOutlet UIImageView *benefitCuponLogoImage;
@property (weak, nonatomic) IBOutlet UILabel *discountLabel;


@end
