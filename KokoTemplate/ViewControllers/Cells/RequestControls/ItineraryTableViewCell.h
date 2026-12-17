//
//  ItineraryTableViewCell.h
//  KokoTemplate
//
//  Created by Sergio on 4/30/19.
//  Copyright © 2019 Kokonut. All rights reserved.
//

#import <UIKit/UIKit.h>

NS_ASSUME_NONNULL_BEGIN

@interface ItineraryTableViewCell : UITableViewCell

@property (weak, nonatomic) IBOutlet UILabel *exitLabel;
@property (weak, nonatomic) IBOutlet UILabel *exitDateLabel;

@property (weak, nonatomic) IBOutlet UILabel *arriveLabel;
@property (weak, nonatomic) IBOutlet UILabel *arriveDateLabel;

@property (weak, nonatomic) IBOutlet UIImageView *travelIconImage;
@property (weak, nonatomic) IBOutlet UILabel *daysLabel;

@end

NS_ASSUME_NONNULL_END
