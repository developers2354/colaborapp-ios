//
//  ComprobanteDeNominaItemCollectionViewCell.h
//  KokoTemplate
//
//  Created by Christian Fernandez on 06/07/18.
//  Copyright © 2018 Kokonut. All rights reserved.
//

#import <UIKit/UIKit.h>

@interface ComprobanteDeNominaItemCollectionViewCell : UICollectionViewCell

@property (weak, nonatomic) IBOutlet UIImageView *IconImage;
@property (weak, nonatomic) IBOutlet UILabel *lblTitle;

-(void)configureCell:(UserPayrollsVO*)data;

@end
