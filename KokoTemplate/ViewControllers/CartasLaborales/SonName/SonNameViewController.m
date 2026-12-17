//
//  SonNameViewController.m
//  KokoTemplate
//
//  Created by Sergio on 7/5/18.
//  Copyright © 2018 Kokonut. All rights reserved.
//

#import "SonNameViewController.h"
#import "EmploymentLettersIconTableViewCell.h"
#import "WorkTimeViewController.h"
#define CELL_LIST_ID @"IconCell"

@interface SonNameViewController () <PushNavigationDelegate> {
    NSMutableArray<NSString*> *menuItems;
    NSMutableArray *sonsArray;
    
    NSMutableArray *sonsNames;
    
    NSMutableDictionary *sonsData;
    DeskChatViewController *action;
    AppDelegate *appDel;
}

@property (weak, nonatomic) IBOutlet UILabel *headerTitleLabel;
@property (weak, nonatomic) IBOutlet UITableView *sonsNameTableView;
@property (weak, nonatomic) IBOutlet UIButton *nextButton;
@property (weak, nonatomic) IBOutlet UILabel *subtitleLabel;
@property (weak, nonatomic) IBOutlet UILabel *infoLabel;
@property (weak, nonatomic) IBOutlet UIView *infoLabelView;
@property (weak, nonatomic) IBOutlet NSLayoutConstraint *subTttleTrailingConstrain;
@property (weak, nonatomic) IBOutlet UIView *headerView;
@property (nonatomic, assign) NSInteger selectCell;
@property (nonatomic, assign) BOOL selectOn;
@property (nonatomic, assign) BOOL check;
@property (weak, nonatomic) IBOutlet NSLayoutConstraint *tableViewHeight;
@property (weak, nonatomic) IBOutlet UIButton *chatButton;
@property (weak, nonatomic) IBOutlet UIImageView *notificationBadgeZendesk;

@end

@implementation SonNameViewController
@synthesize delegate;
//VISTA Y CODIGO PARA NOMBRES DE HIJOS EN CARTAS LABORALES GUARDERIA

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
    menuItems = [[NSMutableArray alloc]init];
    sonsArray = [[ NSMutableArray alloc] init];
    sonsData = [[NSMutableDictionary alloc] init];
    sonsNames = [[NSMutableArray alloc] init];
    _sonsNameTableView.delegate = self;
    _sonsNameTableView.dataSource = self;
    _sonsNameTableView.tableFooterView = [[UIView alloc] init];
    _infoLabelView.layer.cornerRadius = 5;
    _nextButton.layer.cornerRadius = 20;
    if (IS_IPHONE_5) {
        _subTttleTrailingConstrain.constant = 77;
    }
    [self setData];
    _tableViewHeight.constant = (80 * menuItems.count);
    // Do any additional setup after loading the view from its nib.
}

-(void)viewDidLayoutSubviews {
    [super viewDidLayoutSubviews];
   // _headerView.layer.shadowColor = [UIColor colorWithRed:0.0f / 255.0f green:32.0f / 255.0f blue:56.0f / 255.0f alpha:0.60f].CGColor;
    _headerView.layer.shadowOffset = CGSizeMake(1, 2);
    _headerView.layer.shadowOpacity = 0.5;
    _headerView.layer.shadowRadius = 5;
}

- (void)didReceiveMemoryWarning {
    [super didReceiveMemoryWarning];
    // Dispose of any resources that can be recreated.
}

#pragma mark - Table View Delegate
//DELAGDOS DE TABLEVIEW

- (NSInteger)tableView:(nonnull UITableView *)tableView numberOfRowsInSection:(NSInteger)section {
    return 1;
}

-(NSInteger)numberOfSectionsInTableView:(UITableView *)tableView {
    return menuItems.count;
}

-(CGFloat)tableView:(UITableView *)tableView heightForRowAtIndexPath:(NSIndexPath *)indexPath {
    return 47;
}

-(UIView*)tableView:(UITableView *)tableView viewForHeaderInSection:(NSInteger)section {
    UIView *viewHeader = [[UIView alloc]initWithFrame:CGRectMake(0, 0, _sonsNameTableView.frame.size.width, 1.0)];
    
    viewHeader.backgroundColor = [UIColor clearColor];
    
    return viewHeader;
}

-(CGFloat)tableView:(UITableView *)tableView heightForHeaderInSection:(NSInteger)section {
    return 3.0;
}

-(UITableViewCell *)tableView:(UITableView *)tableView cellForRowAtIndexPath:(NSIndexPath *)indexPath {
    return [self getCellForTableView:indexPath.section withTableView:tableView];
}

-(void)tableView:(UITableView *)tableView didSelectRowAtIndexPath:(NSIndexPath *)indexPath {
    EmploymentLettersIconTableViewCell *cell = (EmploymentLettersIconTableViewCell *)[_sonsNameTableView cellForRowAtIndexPath: indexPath];
    BOOL isTheObjectThere = [sonsNames containsObject:cell.selectCellLabel.text];
    if (isTheObjectThere != YES) {
        [sonsNames addObject:cell.selectCellLabel.text];
        [_nextButton setHidden:NO];
        [_nextButton setUserInteractionEnabled:YES];
        cell.selectCellImage.image = [UIImage imageNamed:@"icnSeleccionado"];
    } else {
        [sonsNames removeObject:cell.selectCellLabel.text];
        if (sonsNames.count == 0) {
            [_nextButton setHidden:YES];
            [_nextButton setUserInteractionEnabled:NO];
        }
        cell.selectCellImage.image = [UIImage imageNamed:@"icnNoSeleccionado"];
    }
}

-(UITableViewCell *)getCellForTableView:(NSInteger)position withTableView:(UITableView *)tableView {
    [tableView registerNib:[UINib nibWithNibName:@"EmploymentLettersIconTableViewCell" bundle:[NSBundle mainBundle]] forCellReuseIdentifier:CELL_LIST_ID];
    EmploymentLettersIconTableViewCell *listCell = [tableView dequeueReusableCellWithIdentifier:CELL_LIST_ID];
    if(!listCell) {
        listCell = [[EmploymentLettersIconTableViewCell alloc]initWithStyle:UITableViewCellStyleDefault reuseIdentifier:CELL_LIST_ID];
        
    }
    listCell.selectionStyle = UITableViewCellSelectionStyleNone;
    NSString *name = [menuItems[position] valueForKey:@"nombre_completo"];
    name = [name capitalizedString];
    listCell.selectCellLabel.text = name;
    BOOL isTheObjectThere = [sonsNames containsObject:listCell.selectCellLabel.text];
    if (isTheObjectThere != YES) {
        listCell.selectCellImage.image = [UIImage imageNamed:@"icnNoSeleccionado"];
    } else {
        if (sonsNames.count > 0) {
            listCell.selectCellImage.image = [UIImage imageNamed:@"icnSeleccionado"];
        } else {
            listCell.selectCellImage.image = [UIImage imageNamed:@"icnNoSeleccionado"];
        }
        
    }
    return listCell;
    
}

//ACCIONES DE BOTONES

- (IBAction)backAction:(id)sender {
    [self.navigationController popViewControllerAnimated:YES];
}

- (IBAction)nextAction:(id)sender {
//    WorkTimeViewController *workNavigation = [[WorkTimeViewController alloc]initWithNibName:@"WorkTimeViewController" bundle:[NSBundle mainBundle]];
    for(int i=0;i<sonsNames.count;i++) {
        NSMutableDictionary *sons = [[NSMutableDictionary alloc] init];
        [sons setObject:sonsNames[i] forKey:@"nombre_completo"];
        [sonsArray addObject:sons];
    }
//    workNavigation.options = _options;
//    workNavigation.workOptions = _workOptions;
//    workNavigation.kinderOptions = sonsArray;
//    workNavigation.letterType = _letterType;
//    workNavigation.letterName = _letterName;
//    [self.navigationController pushViewController:workNavigation animated:YES];
    [delegate sonsArray:sonsArray];
    [self.navigationController popViewControllerAnimated:YES];
}

- (IBAction)chatButtonAction:(id)sender {
    action.delegate = self;
    [action startZendeskChat:self department:@"Cartas laborales detalle hijos"];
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
    menuItems = [_kinderOptions valueForKey:@"Nombre_hijos"];
}

@end
