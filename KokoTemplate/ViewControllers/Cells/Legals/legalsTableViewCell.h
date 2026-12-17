//
//  legalsTableViewCell.h
//  KokoTemplate
//
//  Created by Sergio on 1/3/18.
//  Copyright © 2018 Kokonut. All rights reserved.
//

#import <UIKit/UIKit.h>
#import <WebKit/WebKit.h>

@interface legalsTableViewCell : UITableViewCell

@property (weak, nonatomic) IBOutlet UILabel *titleCellLegalLabel;
@property (weak, nonatomic) IBOutlet UILabel *updateCellLegalLabel;
@property (weak, nonatomic) IBOutlet UIView *titleAndImageViewBackground;
@property (weak, nonatomic) IBOutlet UIImageView *imageCellLegal;
@property (weak, nonatomic) IBOutlet WKWebView *webViewCellLegal;

@end
