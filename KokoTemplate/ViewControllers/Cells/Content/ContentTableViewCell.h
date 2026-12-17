//
//  ContentTableViewCell.h
//  KokoTemplate
//
//  Created by Christian on 18/12/17.
//  Copyright © 2017 Kokonut. All rights reserved.
//

#import <UIKit/UIKit.h>

@interface ContentTableViewCell : UITableViewCell
@property (weak, nonatomic) IBOutlet UIImageView *imgContent;
@property (weak, nonatomic) IBOutlet UILabel *lblContentDescription;
@property (weak, nonatomic) IBOutlet UILabel *lblContentDate;

@end
