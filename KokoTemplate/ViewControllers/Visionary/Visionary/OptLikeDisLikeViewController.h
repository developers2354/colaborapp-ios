//
//  OptLikeDisLikeViewController.h
//  KokoTemplate
//
//  Created by Sergio on 24/11/20.
//  Copyright © 2020 Kokonut. All rights reserved.
//

#import <UIKit/UIKit.h>
#import "LikeDesLikeVO.h"

@protocol OptLikeDisLikeViewControllerDelegate <NSObject>
@optional
-(void)sendLike:(NSString*)value;
@end

@interface OptLikeDisLikeViewController : UIViewController <UICollectionViewDelegate, UICollectionViewDataSource>
@property(nonatomic,weak)id <OptLikeDisLikeViewControllerDelegate>delegate;
@property (strong, nonatomic) NSMutableArray<LikeDesLikeVO*>*likeDisLikeVO;
@property (nonatomic, weak) NSString *moduleName;
@property (nonatomic, weak) NSString *titleName;
@property (nonatomic, weak) NSString *imageName;

@end
