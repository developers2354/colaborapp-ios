//
//  GasUnidadDetailTableViewCell.h
//  KokoTemplate
//
//  Created by Sergio on 10/4/18.
//  Copyright © 2018 Kokonut. All rights reserved.
//

#import <UIKit/UIKit.h>

NS_ASSUME_NONNULL_BEGIN

@interface GasUnidadDetailTableViewCell : UITableViewCell
@property (weak, nonatomic) IBOutlet UILabel *proveedorAmmountLabel;
@property (weak, nonatomic) IBOutlet UILabel *facturaAmmountLabel;
@property (weak, nonatomic) IBOutlet UILabel *ciudadAmmountLabel;
@property (weak, nonatomic) IBOutlet UILabel *fechaAmmountLabel;
@property (weak, nonatomic) IBOutlet UILabel *importeAmmountLabel;

@end

NS_ASSUME_NONNULL_END
