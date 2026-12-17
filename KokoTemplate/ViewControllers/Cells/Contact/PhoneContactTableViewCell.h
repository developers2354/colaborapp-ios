//
//  PhoneContactTableViewCell.h
//  KokoTemplate
//
//  Created by Christian Fernandez on 27/12/17.
//  Copyright © 2017 Kokonut. All rights reserved.
//

#import <UIKit/UIKit.h>

@interface PhoneContactTableViewCell : UITableViewCell

@property (weak, nonatomic) IBOutlet UILabel *phoneTitleLabel;
@property (weak, nonatomic) IBOutlet UILabel *phoneNumberLabel;

@end
