//
//  NominaHeaderTableViewCell.h
//  KokoTemplate
//
//  Created by Sergio on 9/19/18.
//  Copyright © 2018 Kokonut. All rights reserved.
//

#import <UIKit/UIKit.h>

NS_ASSUME_NONNULL_BEGIN

@interface NominaHeaderTableViewCell : UITableViewCell

@property (weak, nonatomic) IBOutlet UILabel *lblDescription;
@property (weak, nonatomic) IBOutlet UILabel *lblAmount;

-(void) configureDetail:(DatosPensionIngresosEgresosVO*)data;

@end

NS_ASSUME_NONNULL_END
