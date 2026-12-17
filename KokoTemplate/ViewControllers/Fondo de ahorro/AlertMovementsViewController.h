//
//  AlertMovementsViewController.h
//  KokoTemplate
//
//  Created by Sergio on 03/02/22.
//  Copyright © 2022 Kokonut. All rights reserved.
//

#import <UIKit/UIKit.h>

@interface AlertMovementsViewController : UIViewController
@property (weak, nonatomic) IBOutlet UIView *mainAlertView;
@property (weak, nonatomic) IBOutlet UILabel *titleLabel;
@property (weak, nonatomic) IBOutlet UILabel *contentLabel;
@property (weak, nonatomic) IBOutlet UIButton *okButton;
@property Baseblock acceptButton;
-(void) setAcceptBlock:(Baseblock)block;
-(void) restartView;


@end
