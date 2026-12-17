//
//  DashboardCollectionViewCell.h
//  KokoTemplate
//
//  Created by Christian Fernandez on 27/06/18.
//  Copyright © 2018 Kokonut. All rights reserved.
//

#import <UIKit/UIKit.h>

@interface DashboardCollectionViewCell : UICollectionViewCell

@property (nonatomic, strong) IBOutlet UILabel *lblTitle;
@property (nonatomic, strong) IBOutlet UIImageView *imgIcon;
// -- 07 NOV 2018 - JORGE LOPEZ
// -- INICIA
@property (strong, nonatomic) IBOutlet UIImageView *img_globito;
@property (strong, nonatomic) IBOutlet UILabel *lbl_not;
// -- TERMINA

- (void) Configure:(UserServiceVM *)userService;

@end
