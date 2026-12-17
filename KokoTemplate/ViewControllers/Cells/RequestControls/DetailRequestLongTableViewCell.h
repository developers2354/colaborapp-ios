//
//  DetailRequestLongTableViewCell.h
//  KokoTemplate
//
//  Created by Sergio on 4/4/19.
//  Copyright © 2019 Kokonut. All rights reserved.
//

#import <UIKit/UIKit.h>

NS_ASSUME_NONNULL_BEGIN

@interface DetailRequestLongTableViewCell : UITableViewCell
@property (weak, nonatomic) IBOutlet UILabel *concepLabel;
@property (weak, nonatomic) IBOutlet UILabel *autorizedAmmountLabel;
@property (weak, nonatomic) IBOutlet UILabel *checkedAmmountLabel;
@property (weak, nonatomic) IBOutlet UILabel *missingAmmountLabel;
@property (weak, nonatomic) IBOutlet UILabel *titleLabel;
@property (weak, nonatomic) IBOutlet UIView *lineView;

@end

NS_ASSUME_NONNULL_END
