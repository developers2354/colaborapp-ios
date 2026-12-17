//
//  ExtraPassangersTableViewCell.h
//  KokoTemplate
//
//  Created by Sergio on 4/30/19.
//  Copyright © 2019 Kokonut. All rights reserved.
//

#import <UIKit/UIKit.h>

NS_ASSUME_NONNULL_BEGIN

@interface ExtraPassangersTableViewCell : UITableViewCell

@property (weak, nonatomic) IBOutlet UILabel *extraPassengerTitleLabel;
@property (weak, nonatomic) IBOutlet UILabel *extraPassengersResultLabel;
@property (weak, nonatomic) IBOutlet UILabel *extraPassengersSpliceLabel;

@end

NS_ASSUME_NONNULL_END
