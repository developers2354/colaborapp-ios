//
//  DetailRequestShortTableViewCell.h
//  KokoTemplate
//
//  Created by Sergio on 4/4/19.
//  Copyright © 2019 Kokonut. All rights reserved.
//

#import <UIKit/UIKit.h>

NS_ASSUME_NONNULL_BEGIN

@interface DetailRequestShortTableViewCell : UITableViewCell

@property (weak, nonatomic) IBOutlet UILabel *conceptLabel;
@property (weak, nonatomic) IBOutlet UILabel *ammountLabel;
@property (weak, nonatomic) IBOutlet UITextField *ammountTextField;
@property (weak, nonatomic) IBOutlet NSLayoutConstraint *ammountTextFieldWidth;
@property (weak, nonatomic) IBOutlet UILabel *titleLabel;
@property (weak, nonatomic) IBOutlet UIView *lineView;

-(void)editModeOn:(BOOL)On;

@end

NS_ASSUME_NONNULL_END
