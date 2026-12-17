//
//  NoticeTableViewCell.h
//  KokoTemplate
//
//  Created by Sergio on 6/29/18.
//  Copyright © 2018 Kokonut. All rights reserved.
//

#import <UIKit/UIKit.h>

@interface NoticeTableViewCell : UITableViewCell

@property (weak, nonatomic) IBOutlet UIImageView *noticeImage;
@property (weak, nonatomic) IBOutlet UILabel *noticeTitleLabel;
@property (weak, nonatomic) IBOutlet UILabel *noticeDescriptionLabel;
@property (weak, nonatomic) IBOutlet UILabel *noticeDateLabel;

@end
