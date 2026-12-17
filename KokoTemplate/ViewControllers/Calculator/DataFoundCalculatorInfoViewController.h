//
//  DataFoundCalculatorInfoViewController.h
//  KokoTemplate
//
//  Created by Sergio on 13/02/23.
//  Copyright © 2023 Kokonut. All rights reserved.
//

#import <UIKit/UIKit.h>

@protocol DataFoundDelegate <NSObject>
@optional
-(void)closeModal;
@end

@interface DataFoundCalculatorInfoViewController : UIViewController
@property (weak, nonatomic) IBOutlet UILabel *infoLabel;
@property (weak, nonatomic) IBOutlet UILabel *titleInfoLabel;
@property (weak, nonatomic) IBOutlet UIImageView *leftImageArrow;
@property (weak, nonatomic) IBOutlet UIImageView *rightImageArrow;
@property (weak, nonatomic) IBOutlet UIImageView *mainInfoImage;
@property(nonatomic,weak)id <DataFoundDelegate>delegate;
@property (nonatomic, assign) int option;

@end
