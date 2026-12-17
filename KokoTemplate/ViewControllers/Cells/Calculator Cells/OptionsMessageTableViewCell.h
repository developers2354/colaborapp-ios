//
//  OptionsMessageTableViewCell.h
//  KokoTemplate
//
//  Created by Sergio on 08/03/23.
//  Copyright © 2023 Kokonut. All rights reserved.
//

#import <UIKit/UIKit.h>

@protocol OptionsMessageCellDelegate <NSObject>
@optional
-(void)goNavigation:(int)value;
@end

@interface OptionsMessageTableViewCell : UITableViewCell

@property (weak, nonatomic) IBOutlet UIView *mainContentView;
@property (weak, nonatomic) IBOutlet UILabel *titleLabel;
@property (weak, nonatomic) IBOutlet UIImageView *imageContent;
@property (weak, nonatomic) IBOutlet UILabel *messageContent;
@property (weak, nonatomic) IBOutlet UIButton *sendButton;
@property(nonatomic,weak)id <OptionsMessageCellDelegate>delegate;
@property (weak, nonatomic) IBOutlet UIView *backView;

@end
