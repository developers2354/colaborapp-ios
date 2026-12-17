//
//  GasNewCompleteTableViewCell.h
//  KokoTemplate
//
//  Created by Sergio on 10/8/18.
//  Copyright © 2018 Kokonut. All rights reserved.
//

#import <UIKit/UIKit.h>

NS_ASSUME_NONNULL_BEGIN

@interface GasNewCompleteTableViewCell : UITableViewCell

@property (weak, nonatomic) IBOutlet UIImageView *arrowImage;
@property (weak, nonatomic) IBOutlet UILabel *ticketNumberLabel;
@property (weak, nonatomic) IBOutlet UILabel *ticketDateNumberLabel;
@property (weak, nonatomic) IBOutlet UILabel *totalValueLabel;

@property (weak, nonatomic) IBOutlet UILabel *provedoorAmmountLabel;
@property (weak, nonatomic) IBOutlet UILabel *facturaAmmountLabel;
@property (weak, nonatomic) IBOutlet UILabel *ciudadNamLabel;
@property (weak, nonatomic) IBOutlet UILabel *dateLabel;
@property (weak, nonatomic) IBOutlet UILabel *importeAmmountLabel;
@property UITapGestureRecognizer *tapper;
@property (weak, nonatomic) IBOutlet UIView *headerUnitView;
@property (weak, nonatomic) IBOutlet UIView *gasDetailView;

@property (weak, nonatomic) IBOutlet NSLayoutConstraint *ticketLeftConstraint;
@property (weak, nonatomic) IBOutlet NSLayoutConstraint *arrowImageLeftConstraint;

@end

NS_ASSUME_NONNULL_END
