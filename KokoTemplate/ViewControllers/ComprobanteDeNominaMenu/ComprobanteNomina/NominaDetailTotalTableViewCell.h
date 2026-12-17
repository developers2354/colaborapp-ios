//
//  NominaDetailTotalTableViewCell.h
//  KokoTemplate
//
//  Created by Sergio on 9/24/18.
//  Copyright © 2018 Kokonut. All rights reserved.
//

#import <UIKit/UIKit.h>

NS_ASSUME_NONNULL_BEGIN

@interface NominaDetailTotalTableViewCell : UITableViewCell
@property (weak, nonatomic) IBOutlet UILabel *totalLabel;
-(void) configureDetail:(NSString*)data;
@end

NS_ASSUME_NONNULL_END
