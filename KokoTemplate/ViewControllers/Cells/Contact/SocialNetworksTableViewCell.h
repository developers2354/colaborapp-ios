//
//  SocialNetworksTableViewCell.h
//  KokoTemplate
//
//  Created by Christian Fernandez on 27/12/17.
//  Copyright © 2017 Kokonut. All rights reserved.
//

#import <UIKit/UIKit.h>

@interface SocialNetworksTableViewCell : UITableViewCell<UICollectionViewDelegate, UICollectionViewDataSource>
@property (weak, nonatomic) IBOutlet UILabel *lblDescription;
@property (weak, nonatomic) IBOutlet UICollectionView *socialCollectionView;


-(void) setDataWithArray:(NSMutableArray*) data;
@end
