//
//  AdressContactTableViewCell.h
//  KokoTemplate
//
//  Created by Christian Fernandez on 27/12/17.
//  Copyright © 2017 Kokonut. All rights reserved.
//

#import <UIKit/UIKit.h>

@interface AdressContactTableViewCell : UITableViewCell

@property (weak, nonatomic) IBOutlet UIView *backgroundContactTitleCell;
@property (weak, nonatomic) IBOutlet UILabel *contactTitleLabel;
@property (weak, nonatomic) IBOutlet UILabel *contactDescriptionLabel;

@end
