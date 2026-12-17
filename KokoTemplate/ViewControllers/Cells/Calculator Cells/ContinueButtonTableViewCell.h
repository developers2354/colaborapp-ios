//
//  ContinueButtonTableViewCell.h
//  KokoTemplate
//
//  Created by Sergio on 16/03/23.
//  Copyright © 2023 Kokonut. All rights reserved.
//

#import <UIKit/UIKit.h>
@protocol ContinueButtonTableViewCellDelegate <NSObject>
@optional
-(void)goNavigation;
@end

@interface ContinueButtonTableViewCell : UITableViewCell
@property (weak, nonatomic) IBOutlet UIButton *continueButton;
@property(nonatomic,weak)id <ContinueButtonTableViewCellDelegate>delegate;

@end
