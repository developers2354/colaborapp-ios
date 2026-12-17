//
//  PerfileTableViewCell.h
//  KokoTemplate
//
//  Created by Erick on 14/12/17.
//  Copyright © 2017 Kokonut. All rights reserved.
//

#import <UIKit/UIKit.h>

@interface PerfileTableViewCell : UITableViewCell

@property (weak, nonatomic) IBOutlet UILabel *lblOption; 
@property (weak, nonatomic) IBOutlet UITextForm *txtLanguage;
@property (weak, nonatomic) IBOutlet NSLayoutConstraint *lblOptionWidth;

@end
