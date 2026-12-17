//
//  PensionBeneficiarioListViewController.m
//  KokoTemplate
//
//  Created by Christian Fernandez on 16/08/18.
//  Copyright © 2018 Kokonut. All rights reserved.
//

#import "PensionBeneficiarioListViewController.h"

@interface PensionBeneficiarioListViewController() <PushNavigationDelegate> {
    AppDelegate *appDel;
}
@property (weak, nonatomic) IBOutlet UILabel *alertLabel;
@property (weak, nonatomic) IBOutlet UIButton *chatButton;
@property (weak, nonatomic) IBOutlet UIImageView *notificationBadgeZendesk;

@end

@implementation PensionBeneficiarioListViewController{
    BOOL nextReady;
    NSIndexPath *currentIndex;
    DeskChatViewController *action;
}

@synthesize topTitle;
@synthesize beneficiaryNameInstructions;
@synthesize dataAdvisory;
@synthesize mainTable;
@synthesize receiptData;
@synthesize btnNext;
@synthesize beneficiaryData;
@synthesize dataArray;

//VISTA DE COMPROBANTES DE PENSIÓN

- (void)viewDidLoad {
    [super viewDidLoad];
    appDel = (AppDelegate*) [UIApplication sharedApplication].delegate;
    appDel.delegateForNavigation = self;
    action = [[DeskChatViewController alloc]init];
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
    NSString *checkPush = [NSString stringWithFormat:@"%@", [[NSUserDefaults standardUserDefaults] stringForKey:@"PushActive"]];
    if ([checkPush isEqualToString:@"YES"]) {
        [_notificationBadgeZendesk setHidden:NO];
    } else {
        [_notificationBadgeZendesk setHidden:YES];
    }
    // Do any additional setup after loading the view from its nib.
    nextReady = NO;
    
//    [btnNext setEnabled:NO];
    mainTable.delegate = self;
    mainTable.dataSource = self;
    [mainTable registerNib:[UINib nibWithNibName:@"BeneficiaryRowTableViewCell" bundle:[NSBundle mainBundle]] forCellReuseIdentifier:@"beneficiaryRow"];
}

- (void)didReceiveMemoryWarning {
    [super didReceiveMemoryWarning];
    // Dispose of any resources that can be recreated.
}

- (void)viewWillAppear:(BOOL)animated {
    [super viewWillAppear:animated];
    if(beneficiaryData.count > 0){
        [mainTable reloadData];
    }
}

-(void) configureTableWithReceiptData:(UserPayrollsVO*) userData {
    receiptData = userData;
}

#pragma mark - TableviewDelegates

- (NSInteger) tableView:(UITableView *)tableView numberOfRowsInSection:(NSInteger)section {
    return beneficiaryData.count;
}

- (NSInteger)numberOfSectionsInTableView:(UITableView *)tableView {
    // Return the number of sections.
    return 1;
}

-(CGFloat)tableView:(UITableView *)tableView heightForRowAtIndexPath:(NSIndexPath *)indexPath {
    return 50;
}

- (UITableViewCell *)tableView:(UITableView *)tableView cellForRowAtIndexPath:(NSIndexPath *)indexPath {
    static NSString *cellIDentifier = @"beneficiaryRow";
    BeneficiaryRowTableViewCell *cell = [mainTable dequeueReusableCellWithIdentifier:cellIDentifier];
    NSDictionary *beneficiary = [beneficiaryData objectAtIndex:indexPath.row];
    NSString *name = [NSString stringWithFormat:@"%@", [beneficiary objectForKey:@"nom_beneficiario"]];
    name = [name capitalizedString];
    cell.lblBeneficiaryName.text = name;
    return cell;
}

-(void)tableView:(UITableView *)tableView didSelectRowAtIndexPath:(NSIndexPath *)indexPath {
    
    if(currentIndex != indexPath){
        currentIndex = indexPath;
        for(int i = 0;i<beneficiaryData.count;i++){
            NSIndexPath *actualIndexPath = [NSIndexPath indexPathForRow:i inSection:0];
            BeneficiaryRowTableViewCell *cell = [mainTable cellForRowAtIndexPath:actualIndexPath];
            [cell deSelectRow];
        }
        BeneficiaryRowTableViewCell *cell = [mainTable cellForRowAtIndexPath:indexPath];
        [cell selectRow];
    }
     nextReady = YES;
}

#pragma ButtonEvents

- (IBAction)OnNext:(id)sender {
    if (nextReady == YES) {
        [_alertLabel setHidden:YES];
        PayrollListDetailViewController* nominaDetail = [[PayrollListDetailViewController alloc] initWithNibName:@"PayrollListDetailViewController" bundle:[NSBundle mainBundle]];
        NSMutableDictionary *dicBen = [[beneficiaryData objectAtIndex:currentIndex.row] mutableCopy] ;
        [dicBen setObject:[NSNumber numberWithInteger:[[dicBen objectForKey:@"num_beneficiario"] intValue]] forKey:@"num_beneficiario"];
        nominaDetail.beneficiarioData = dicBen;
//        NSMutableArray *newArray = [[NSMutableArray alloc] init];
//        //NSLog(@"%lu", (unsigned long)dataArray.count);
//        [newArray addObject:[self.dataArray objectAtIndex:currentIndex.row]];
        nominaDetail.dataArray = dataArray;
        [nominaDetail configureTableWithReceiptData:receiptData];
        
        //    nominaDetail.dataArray = userPayrolls.fechaAguinaldo;
        //    [nominaDetail configureTableWithReceiptData:data];
        [self.navigationController pushViewController:nominaDetail animated:YES];
    } else {
        [_alertLabel setHidden:NO];
    }
    
}

- (IBAction)OnBack:(id)sender {
    [self.navigationController popViewControllerAnimated:YES];
}

- (IBAction)chatButtonAction:(id)sender {
    action.delegate = self;
    [action startZendeskChat:self department:@"Comprobante de pago pensión"];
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

@end
