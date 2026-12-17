//
//  PTUDetailTableViewCell.h
//  KokoTemplate
//
//  Created by Sergio on 10/5/18.
//  Copyright © 2018 Kokonut. All rights reserved.
//

#import <UIKit/UIKit.h>
#import "PTUDetailVO.h"
#import "PTUSecondBlockDetail.h"

NS_ASSUME_NONNULL_BEGIN

@interface PTUDetailTableViewCell : UITableViewCell
@property (weak, nonatomic) IBOutlet UILabel *lblTopAmmount;
@property (weak, nonatomic) IBOutlet UILabel *lblTopDate;
@property (weak, nonatomic) IBOutlet UILabel *repartoUtilidadesAmmountLabel;
@property (weak, nonatomic) IBOutlet UILabel *liqAmmountLabel;
@property (weak, nonatomic) IBOutlet UILabel *isrAmmountLabel;
@property (weak, nonatomic) IBOutlet UILabel *totalIngresoAmmountLabel;
@property (weak, nonatomic) IBOutlet UILabel *totalEgresoAmmountLabel;
@property (weak, nonatomic) IBOutlet UILabel *netoAmmountLabel;

@property (weak, nonatomic) IBOutlet UILabel *repartoUtilLabel;
@property (weak, nonatomic) IBOutlet UILabel *liqLabel;
@property (weak, nonatomic) IBOutlet UILabel *isrLabel;

@property (weak, nonatomic) IBOutlet UIView *headerView;

@property (weak, nonatomic) IBOutlet UILabel *netoLabel;
@property (weak, nonatomic) IBOutlet UIView *ingresoView;
@property (weak, nonatomic) IBOutlet UIView *egresoView;
@property (weak, nonatomic) IBOutlet NSLayoutConstraint *ingresoViewHeight;
@property (weak, nonatomic) IBOutlet NSLayoutConstraint *egresoViewHeight;
@property (weak, nonatomic) IBOutlet UIView *egresoCompleteView;
@property (weak, nonatomic) IBOutlet NSLayoutConstraint *egresoCompleteViewHeight;
@property (weak, nonatomic) IBOutlet UIView *ingresoCompleteView;
@property (weak, nonatomic) IBOutlet NSLayoutConstraint *ingresoCompleteViewHeight;
@property (weak, nonatomic) IBOutlet UIButton *ingresoButton;
@property (weak, nonatomic) IBOutlet NSLayoutConstraint *ingresoButtonHeight;
@property (weak, nonatomic) IBOutlet NSLayoutConstraint *egresoButtonHeight;
@property (weak, nonatomic) IBOutlet UIView *liqViewLine;

@property (weak, nonatomic) IBOutlet UIImageView *ingresoArrowImage;
@property (weak, nonatomic) IBOutlet UIImageView *egresoArrowImage;
@property (weak, nonatomic) IBOutlet UIImageView *cellArrowImage;

@property (weak, nonatomic) IBOutlet NSLayoutConstraint *liqHeightConstraint;
@property (weak, nonatomic) IBOutlet NSLayoutConstraint *liqAmmountHeightConstraint;

-(void) configureWithData:(UserPayrollsVO*) payrollData;
-(void) configurePTUTotal:(PTUDetailVO*) newData;
//-(void) configurePTUSecondBlock:(PTUSecondBlockDetail*) newData;
-(void) setParentView:(PayrollListDetailViewController *) parent;
-(void) configurePTUSecondBlock:(NSArray*) newData;

@end

NS_ASSUME_NONNULL_END
