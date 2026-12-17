//
//  DashboardCollectionViewCell.m
//  KokoTemplate
//
//  Created by Christian Fernandez on 27/06/18.
//  Copyright © 2018 Kokonut. All rights reserved.
//

#import "DashboardCollectionViewCell.h"

@implementation DashboardCollectionViewCell

@synthesize lblTitle;
@synthesize imgIcon;
// -- 07 NOV 2018 - JORGE LOPEZ
// -- INICIA
@synthesize img_globito;
@synthesize lbl_not;
// -- TERMINA

- (void)awakeFromNib {
    [super awakeFromNib];
    // Initialization code
}

- (void) Configure:(UserServiceVM *)userService{
    
    lblTitle.text = userService.title;
    [imgIcon setImage:[UIImage imageNamed:userService.image]];
    
}

@end
