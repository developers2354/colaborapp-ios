//
//  BeneficioListViewController.h
//  KokoTemplate
//
//  Created by Sergio on 10/24/18.
//  Copyright © 2018 Kokonut. All rights reserved.
//

#import <UIKit/UIKit.h>
#import "BenefitsCategoryListVO.h"
#import "BeneficiosCuponModalViewController.h"
#import <SDWebImage/UIImageView+WebCache.h>

NS_ASSUME_NONNULL_BEGIN

@interface BeneficioListViewController : UIViewController <BenefitsCupponDelegate, UICollectionViewDelegate, UICollectionViewDataSource, DeskChatViewControllerDelegate>
@property (nonatomic, weak) NSString *categoryTitle;
@property (nonatomic, weak) NSString *categoryDescription;
@property (nonatomic, weak) NSString *keyService;
@property (nonatomic, weak) NSString *cityString;
@property (nonatomic, weak) NSString *stateString;
@property (nonatomic) NSMutableArray *searchData;



@end

NS_ASSUME_NONNULL_END
