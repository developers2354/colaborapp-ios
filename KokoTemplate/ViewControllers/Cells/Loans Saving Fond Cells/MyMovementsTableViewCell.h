//
//  MyMovementsTableViewCell.h
//  KokoTemplate
//
//  Created by Sergio on 21/01/22.
//  Copyright © 2022 Kokonut. All rights reserved.
//

#import <UIKit/UIKit.h>

@interface MyMovementsTableViewCell : UITableViewCell

@property (weak, nonatomic) IBOutlet UILabel *amountMovementLabel;
@property (weak, nonatomic) IBOutlet UILabel *dateMovementLabel;
@property (weak, nonatomic) IBOutlet UITextView *decriptionTextView;

@end
