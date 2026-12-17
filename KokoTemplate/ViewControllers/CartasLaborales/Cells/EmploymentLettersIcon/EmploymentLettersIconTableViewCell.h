//
//  EmploymentLettersIconTableViewCell.h
//  KokoTemplate
//
//  Created by Sergio on 7/3/18.
//  Copyright © 2018 Kokonut. All rights reserved.
//

#import <UIKit/UIKit.h>

@protocol EmploymentLettersIconTableViewCellDelegate <NSObject>
@optional
-(void)selectImage:(int)indexSelect;
@end

@interface EmploymentLettersIconTableViewCell : UITableViewCell

@property (weak, nonatomic) IBOutlet UIView *tapView;
@property (weak, nonatomic) IBOutlet UIImageView *selectCellImage;
@property (weak, nonatomic) IBOutlet UILabel *selectCellLabel;
@property (weak, nonatomic) IBOutlet UIView *lineView;
@property(nonatomic,weak)id <EmploymentLettersIconTableViewCellDelegate>delegate;

@end
