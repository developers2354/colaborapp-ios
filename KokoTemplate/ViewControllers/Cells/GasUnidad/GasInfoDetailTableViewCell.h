//
//  GasInfoDetailTableViewCell.h
//  KokoTemplate
//
//  Created by Sergio on 10/4/18.
//  Copyright © 2018 Kokonut. All rights reserved.
//

#import <UIKit/UIKit.h>

NS_ASSUME_NONNULL_BEGIN

@interface GasInfoDetailTableViewCell : UITableViewCell
@property (weak, nonatomic) IBOutlet UIImageView *unitDetailImage;
@property (weak, nonatomic) IBOutlet UILabel *ticketNumberLabel;
@property (weak, nonatomic) IBOutlet UILabel *ticketDateLabel;
@property (weak, nonatomic) IBOutlet UILabel *ticketAmmountLabel;

@end

NS_ASSUME_NONNULL_END
