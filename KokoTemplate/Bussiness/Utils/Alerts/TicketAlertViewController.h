//
//  TicketAlertViewController.h
//  KokoTemplate
//
//  Created by Sergio on 20/09/21.
//  Copyright © 2021 Kokonut. All rights reserved.
//

#import <UIKit/UIKit.h>

@interface TicketAlertViewController : UIViewController

@property (weak, nonatomic) IBOutlet UILabel *mainTitleLabel;
@property (weak, nonatomic) IBOutlet UILabel *cFLabel;
@property (weak, nonatomic) IBOutlet UILabel *cfvlbl;
@property (weak, nonatomic) IBOutlet UILabel *savingsFolioLabel;
@property (weak, nonatomic) IBOutlet UILabel *savingsFolioValueLabel;
@property (weak, nonatomic) IBOutlet UIButton *okButton;
@property (weak, nonatomic) IBOutlet UIView *mainContentView;
@property Baseblock actionButton;
-(void) setAcceptBlock:(Baseblock)block;

-(void) restartView;

@end
