//
//  MyMovementsDetailViewController.m
//  KokoTemplate
//
//  Created by Sergio on 21/01/22.
//  Copyright © 2022 Kokonut. All rights reserved.
//

#import "MyMovementsDetailViewController.h"

@interface MyMovementsDetailViewController () <PushNavigationDelegate> {
    DeskChatViewController *action;
    AppDelegate *appDel;
}
@property (weak, nonatomic) IBOutlet UIView *headerView;
@property (weak, nonatomic) IBOutlet UILabel *amoountMovementTextLabel;
@property (weak, nonatomic) IBOutlet UILabel *descriptionMoveTextLabel;
@property (weak, nonatomic) IBOutlet UILabel *dateMovementLabel;
@property (weak, nonatomic) IBOutlet UILabel *ticketNumberLabel;
@property (weak, nonatomic) IBOutlet UIButton *chatButton;
@property (weak, nonatomic) IBOutlet UIImageView *notificationBadgeZendesk;
@property (weak, nonatomic) IBOutlet UIImageView *TiketImg;

@end

@implementation MyMovementsDetailViewController

- (void)viewDidLoad {
    [super viewDidLoad];
    appDel = (AppDelegate*) [UIApplication sharedApplication].delegate;
    appDel.delegateForNavigation = self;
    NSString *checkStatusChat = [NSString stringWithFormat:@"%@", [[NSUserDefaults standardUserDefaults] stringForKey:@"chatActive"]];
    if ([checkStatusChat isEqualToString:@"YES"]) {
        [_chatButton setImage:[UIImage imageNamed:@"iconChatActive"] forState:UIControlStateNormal];
    } else {
        [_chatButton setImage:[UIImage imageNamed:@"iconChat"] forState:UIControlStateNormal];
    }
    int chatOn = (int)[[NSUserDefaults standardUserDefaults] integerForKey:@"chatHome"];
    if (chatOn == 1) {
        [_chatButton setHidden:NO];
    } else {
        [_chatButton setHidden:YES];
    }
    [self setData];
}

-(void)viewDidLayoutSubviews {
    _TiketImg.layer.shadowColor = [UIColor blackColor].CGColor;
    _TiketImg.layer.shadowOffset = CGSizeMake(1, 2);
    _TiketImg.layer.shadowOpacity = 0.5;
    _TiketImg.layer.shadowRadius = 5;
    action = [[DeskChatViewController alloc]init];
    [super viewDidLayoutSubviews];
   // _headerView.layer.shadowColor = [UIColor colorWithRed:0.0f / 255.0f green:32.0f / 255.0f blue:56.0f / 255.0f alpha:0.60f].CGColor;
    _headerView.layer.shadowOffset = CGSizeMake(1, 2);
    _headerView.layer.shadowOpacity = 0.5;
    _headerView.layer.shadowRadius = 5;
}

#pragma mark - IBACtion

- (IBAction)backAction:(id)sender {
    [self.navigationController popViewControllerAnimated:YES];
}

- (IBAction)chatButtonAction:(id)sender {
    action.delegate = self;
    [action startZendeskChat:self department:@"Fondo de Ahorro mis movimientos detalle"];
}

-(void)dissmissModal {
    action.delegate = self;
    [action closeChatWithAnimation:self];
    [action checkChat];
}

- (void)onGoingChat:(BOOL)check {
    if (check == YES) {
        [_chatButton setImage:[UIImage imageNamed:@"iconChatActive"] forState:UIControlStateNormal];
    } else {
        [_chatButton setImage:[UIImage imageNamed:@"iconChat"] forState:UIControlStateNormal];
    }
}

- (void)checkPush {
    NSString *checkPush = [NSString stringWithFormat:@"%@", [[NSUserDefaults standardUserDefaults] stringForKey:@"PushActive"]];
    if ([checkPush isEqualToString:@"YES"]) {
        [_notificationBadgeZendesk setHidden:NO];
    } else {
        [_notificationBadgeZendesk setHidden:YES];
    }
}

-(void)updatePush {
    NSString *checkPush = [NSString stringWithFormat:@"%@", [[NSUserDefaults standardUserDefaults] stringForKey:@"PushActive"]];
    if ([checkPush isEqualToString:@"YES"]) {
        [_notificationBadgeZendesk setHidden:NO];
    } else {
        [_notificationBadgeZendesk setHidden:YES];
    }
}

- (void)openNavigation:(AlertMessageVO *)alert {
    
}

-(void)setData {
    double value = (double)_movementsVO.importe / 100;
    _amoountMovementTextLabel.text = [NSString stringWithFormat:@"$%@", [self formatValue:value]];
    _descriptionMoveTextLabel.text = _movementsVO.concepto;
    _dateMovementLabel.text = _movementsVO.fecha;
    _ticketNumberLabel.text = [NSString stringWithFormat:@"%.0f", _movementsVO.folio];
}

- (NSString*)formatValue:(double)intValue {
    NSNumberFormatter *formatter = [[NSNumberFormatter alloc] init];
    [formatter setNumberStyle:NSNumberFormatterDecimalStyle];
    [formatter setMaximumFractionDigits:12];
    [formatter setMinimumFractionDigits:2];
    NSString *totalValue = [NSString stringWithFormat:@"%.02f", intValue];
    NSNumber *number = [formatter numberFromString:totalValue];
    return [formatter stringFromNumber:number];
    return [formatter stringFromNumber:number];
}

@end
