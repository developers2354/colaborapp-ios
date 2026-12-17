//
//  ControlDetailLongViewController.m
//  KokoTemplate
//
//  Created by Sergio on 4/4/19.
//  Copyright © 2019 Kokonut. All rights reserved.
//

#import "ControlDetailLongViewController.h"
#import "DetailRequestLongTableViewCell.h"
#import "DetailRequestTitlesTableViewCell.h"
#import "RequestDetailVO.h"
//DetailRequestTitleCell

@interface ControlDetailLongViewController () <PushNavigationDelegate> {
    NSMutableArray *detailItems;
    DeskChatViewController *action;
    AppDelegate *appDel;
}

@property (weak, nonatomic) IBOutlet UILabel *headerTitleLabel;
@property (weak, nonatomic) IBOutlet UIButton *backButton;
@property (weak, nonatomic) IBOutlet UITableView *detailLongTableView;
@property (weak, nonatomic) IBOutlet UIView *headerView;
@property (weak, nonatomic) IBOutlet UILabel *formatLabel;
@property (nonatomic) BOOL devolucionesON;
@property (weak, nonatomic) IBOutlet UIButton *chatButton;
@property (weak, nonatomic) IBOutlet UIImageView *notificationBadgeZendesk;

@end

@implementation ControlDetailLongViewController

//DETALLE DE SOLITUD PARA GERENTE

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
    _detailLongTableView.delegate = self;
    _detailLongTableView.dataSource = self;
    _detailLongTableView.tableFooterView = [[UIView alloc] init];
    detailItems = [[NSMutableArray alloc] init];
    NSString *title = @"Gastos por comprobar";
    [detailItems addObject:title];
    title = @"Conceptos";
    [detailItems addObject:title];
    NSMutableArray *arrayAutorizado = [_data objectForKey:@"GastoAutorizado"];
    NSMutableArray *arrayComprobado = [_data objectForKey:@"GastoComprobado"];
    NSMutableArray *arrayFaltante = [_data objectForKey:@"Faltante"];
    NSMutableArray *arrayDevoluciones = [_data objectForKey:@"Devoluciones"];
    for(int i=0;i<arrayAutorizado.count;i++) {
        RequestDetailVO *detailsVO = [[RequestDetailVO alloc] init];
        detailsVO = [Parser tryParseData:arrayAutorizado[i] toObjectOfClass:[RequestDetailVO class]];
        NSString *aurotizado = [arrayAutorizado[i] objectForKey:@"imp_total"];
        detailsVO.totalAutorizado = aurotizado;
        NSString *comprobado;
        if (arrayComprobado.count == 0) {
            comprobado = @"-";
        } else {
            comprobado = [arrayComprobado[i] objectForKey:@"imp_total"];
        }
        detailsVO.totalComprobado = comprobado;
        NSString *faltante;
        if (arrayFaltante.count == 0) {
            faltante = @"-";
        } else {
            faltante = [arrayFaltante[i] objectForKey:@"imp_total"];
        }
        detailsVO.totalFaltante = faltante;
        [detailItems addObject:detailsVO];
    }
    
    
    if (arrayDevoluciones.count > 0) {
        _devolucionesON = YES;
        title = @"Devoluciones";
        [detailItems addObject:title];
        title = @"Fecha";
        [detailItems addObject:title];
        for(int i=0;i<arrayDevoluciones.count;i++) {
            RequestDetailVO *returnsVO = [[RequestDetailVO alloc] init];
            returnsVO = [Parser tryParseData:arrayDevoluciones[i] toObjectOfClass:[RequestDetailVO class]];
            returnsVO.importe = [arrayDevoluciones[i] valueForKey:@"importe"];
            if (returnsVO.importe == nil) {
                if ([returnsVO.desc_movimiento isEqualToString:@"TOTAL DEVOLUCIONES"]) {
                    returnsVO.fec_deposito = [NSString stringWithFormat:@"%@", returnsVO.desc_movimiento];
                }
                returnsVO.importe = [arrayDevoluciones[i] valueForKey:@"imp_total"];
            }
            if ([returnsVO.desc_movimiento isEqualToString:@"TOTAL DEVOLUCIONES"]) {
            } else {
              [detailItems addObject:returnsVO];
            }
        }
        
        NSString *totalFaltante = [arrayDevoluciones[arrayDevoluciones.count -1] valueForKey:@"imp_total"];
        title = totalFaltante;
        [detailItems addObject:title];
        
    }
    
    NSString *total = [NSString stringWithFormat:@"%@", [[_data objectForKey:@"SaldoTotal"][0] objectForKey:@"saldo_total"]];
    if ([total containsString:@"null"]) {
        total = @"-";
    }
    title = total;
    [detailItems addObject:title];
    
    // Do any additional setup after loading the view from its nib.
}

//ACCIONES DE BOTONES

- (IBAction)backAction:(id)sender {
    [self.navigationController popViewControllerAnimated:YES];
}

- (IBAction)chatButtonAction:(id)sender {
    action.delegate = self;
    [action startZendeskChat:self department:@"Gastos de viaje gerente control"];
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

-(void)viewDidLayoutSubviews {
    [super viewDidLayoutSubviews];
    //_headerView.layer.shadowColor = [UIColor colorWithRed:0.0f / 255.0f green:32.0f / 255.0f blue:56.0f / 255.0f alpha:0.60f].CGColor;
    _headerView.layer.shadowOffset = CGSizeMake(1, 2);
    _headerView.layer.shadowOpacity = 0.5;
    _headerView.layer.shadowRadius = 5;
}

#pragma mark - Table View Delegate
//DELEGADOS DE TABLEVIEW

- (NSInteger)tableView:(nonnull UITableView *)tableView numberOfRowsInSection:(NSInteger)section {
    return 1;
}

-(NSInteger)numberOfSectionsInTableView:(UITableView *)tableView {
    return detailItems.count;
}

-(CGFloat)tableView:(UITableView *)tableView heightForRowAtIndexPath:(NSIndexPath *)indexPath {
    return 44;
}

-(UIView*)tableView:(UITableView *)tableView viewForHeaderInSection:(NSInteger)section
{
    UIView *viewHeader;
    viewHeader = [[UIView alloc]initWithFrame:CGRectMake(0, 0, _detailLongTableView.frame.size.width, 1.0)];
    
    viewHeader.backgroundColor = [UIColor clearColor];
    
    return viewHeader;
}

-(CGFloat)tableView:(UITableView *)tableView heightForHeaderInSection:(NSInteger)section
{
    return 10.0;
}

-(UITableViewCell *)tableView:(UITableView *)tableView cellForRowAtIndexPath:(NSIndexPath *)indexPath {
    return [self getCellForTableView:indexPath.section withTableView:tableView];
}

-(void)tableView:(UITableView *)tableView didSelectRowAtIndexPath:(NSIndexPath *)indexPath {
    
    
}

//Configuracion de la celda
-(UITableViewCell *)getCellForTableView:(NSInteger)position withTableView:(UITableView *)tableView {
    [tableView registerNib:[UINib nibWithNibName:@"DetailRequestLongTableViewCell" bundle:[NSBundle mainBundle]] forCellReuseIdentifier:@"DetailRequestLong"];
    DetailRequestLongTableViewCell *listCell = [tableView dequeueReusableCellWithIdentifier:@"DetailRequestLong"];
    
    if(!listCell)
    {
        listCell = [[DetailRequestLongTableViewCell alloc]initWithStyle:UITableViewCellStyleDefault reuseIdentifier:@"DetailRequestLong"];
        
    }
    
    if (position == 0) {
        [listCell.concepLabel setHidden:YES];
        [listCell.checkedAmmountLabel setHidden:YES];
        [listCell.autorizedAmmountLabel setHidden:YES];
        [listCell.missingAmmountLabel setHidden:YES];
        [listCell.titleLabel setHidden:NO];
        listCell.titleLabel.text = detailItems[position];
        [listCell.lineView setHidden:YES];
    } else if (position == 1) {
        listCell.concepLabel.text = detailItems[position];
        listCell.autorizedAmmountLabel.text = @"Autorizado";
        listCell.checkedAmmountLabel.text = @"Comprobado";
        listCell.missingAmmountLabel.text = @"Faltante";
        UIFont *titleFont = listCell.autorizedAmmountLabel.font;
        if (IS_IPHONE_5) {
            listCell.concepLabel.font = [titleFont fontWithSize:9];
            listCell.missingAmmountLabel.font = [titleFont fontWithSize:9];
        } else {
            listCell.concepLabel.font = [titleFont fontWithSize:13];
            listCell.missingAmmountLabel.font = [titleFont fontWithSize:13];
        }
        
        [listCell.titleLabel setHidden:YES];
        [listCell.checkedAmmountLabel setHidden:NO];
        [listCell.autorizedAmmountLabel setHidden:NO];
        [listCell.missingAmmountLabel setHidden:NO];
        [listCell.lineView setHidden:YES];
        [listCell.concepLabel setTextColor:[UIColor colorNamed:@"Labels"]];
        [listCell.autorizedAmmountLabel setTextColor:[UIColor colorNamed:@"Labels"]];
        [listCell.checkedAmmountLabel setTextColor:[UIColor colorNamed:@"Labels"]];
        [listCell.missingAmmountLabel setTextColor:[UIColor colorNamed:@"Labels"]];
        [listCell.concepLabel setHidden:NO];
    } else if (position == detailItems.count -1) {
        NSString *total = detailItems[position];
        listCell.titleLabel.text = @"Saldo total";
        listCell.concepLabel.text = @"";
        listCell.autorizedAmmountLabel.text = @"";
        listCell.checkedAmmountLabel.text = @"";
        listCell.missingAmmountLabel.text = [NSString stringWithFormat:@"$%@", total];
        if ([listCell.missingAmmountLabel.text containsString:@"-"] && ![listCell.missingAmmountLabel.text containsString:@"."]) {
            listCell.missingAmmountLabel.text = [listCell.missingAmmountLabel.text stringByReplacingOccurrencesOfString:@"$" withString:@""];
        }
        [listCell.checkedAmmountLabel setHidden:NO];
        [listCell.autorizedAmmountLabel setHidden:NO];
        [listCell.missingAmmountLabel setHidden:NO];
        [listCell.titleLabel setHidden:NO];
        [listCell.lineView setHidden:YES];
        UIFont *font = _formatLabel.font;
        listCell.titleLabel.font = [font fontWithSize:15];
        [listCell.concepLabel setHidden:NO];
        [listCell.titleLabel setTextColor:[UIColor colorNamed:@"Labels"]];
        if (IS_IPHONE_5) {
            listCell.missingAmmountLabel.font = [font fontWithSize:10];
        } else {
            listCell.missingAmmountLabel.font = [font fontWithSize:13];
        }
        
        [listCell.missingAmmountLabel setTextColor:[UIColor colorNamed:@"Labels"]];
    } else if (position == detailItems.count -2 && _devolucionesON == YES) {
        NSString *total = [NSString stringWithFormat:@"$%@", detailItems[position]];
        listCell.titleLabel.text = @"Total devoluciones";
        listCell.concepLabel.text = @"";
        listCell.autorizedAmmountLabel.text = @"";
        listCell.checkedAmmountLabel.text = @"";
        listCell.missingAmmountLabel.text = total;
        [listCell.checkedAmmountLabel setHidden:NO];
        [listCell.autorizedAmmountLabel setHidden:NO];
        [listCell.missingAmmountLabel setHidden:NO];
        [listCell.lineView setHidden:YES];
        [listCell.titleLabel setHidden:NO];
        UIFont *font = _formatLabel.font;
        listCell.titleLabel.font = [font fontWithSize:15];
        [listCell.concepLabel setHidden:NO];
        [listCell.titleLabel setTextColor:[UIColor colorNamed:@"Labels"]];
        NSUInteger len = listCell.missingAmmountLabel.text.length;
        if (len >= 12) {
            if (IS_IPHONE_5) {
                listCell.missingAmmountLabel.font = [font fontWithSize:9];
            } else {
                listCell.missingAmmountLabel.font = [font fontWithSize:12.5];
            }
        } else {
            listCell.missingAmmountLabel.font = [font fontWithSize:13];
        }
        
        [listCell.missingAmmountLabel setTextColor:[UIColor colorNamed:@"Labels"]];
    } else {
        RequestDetailVO *detailsVO = detailItems[position];
        NSString *name = [NSString stringWithFormat:@"%@", detailItems[position]];
        if ([name containsString:@"Devoluciones"]) {
            listCell.titleLabel.text = @"Devoluciones";
            listCell.concepLabel.text = @"";
            listCell.autorizedAmmountLabel.text = @"";
            listCell.checkedAmmountLabel.text = @"";
            listCell.missingAmmountLabel.text = @"";
            [listCell.checkedAmmountLabel setHidden:NO];
            [listCell.autorizedAmmountLabel setHidden:NO];
            [listCell.missingAmmountLabel setHidden:NO];
            [listCell.titleLabel setHidden:NO];
            [listCell.lineView setHidden:YES];
            UIFont *font = _formatLabel.font;
            listCell.titleLabel.font = [font fontWithSize:15];
            [listCell.concepLabel setHidden:NO];
            [listCell.titleLabel setTextColor:[UIColor colorNamed:@"Labels"]];
            listCell.missingAmmountLabel.font = [font fontWithSize:15];
            [listCell.missingAmmountLabel setTextColor:[UIColor colorNamed:@"Labels"]];
            [listCell setUserInteractionEnabled:NO];
            listCell.selectionStyle = UITableViewCellSelectionStyleNone;
            return listCell;
        } else if ([name containsString:@"Fecha"]) {
            listCell.concepLabel.text = @"Fecha";
            listCell.autorizedAmmountLabel.text = @"";
            listCell.checkedAmmountLabel.text = @"";
            listCell.missingAmmountLabel.text = @"Importe";
            [listCell.titleLabel setHidden:YES];
            [listCell.concepLabel setHidden:NO];
            [listCell.checkedAmmountLabel setHidden:NO];
            [listCell.autorizedAmmountLabel setHidden:NO];
            [listCell.missingAmmountLabel setHidden:NO];
            UIFont *font = _formatLabel.font;
            if (IS_IPHONE_5) {
                listCell.concepLabel.font = [font fontWithSize:13];
                listCell.missingAmmountLabel.font = [font fontWithSize:13];
            }
            [listCell.concepLabel setTextColor:[UIColor colorNamed:@"Labels"]];
            [listCell.autorizedAmmountLabel setTextColor:[UIColor colorNamed:@"Labels"]];
            [listCell.checkedAmmountLabel setTextColor:[UIColor colorNamed:@"Labels"]];
            [listCell.missingAmmountLabel setTextColor:[UIColor colorNamed:@"Labels"]];
            return listCell;
        } else {
            if ([detailsVO.des_tipoGasto containsString:@"TOTAL"]) {
                UIFont *font = _formatLabel.font;
                listCell.concepLabel.font = [font fontWithSize:14];
                [listCell.concepLabel setTextColor:[UIColor blackColor]];
                [listCell.autorizedAmmountLabel setTextColor:[UIColor colorNamed:@"Labels"]];
                [listCell.checkedAmmountLabel setTextColor:[UIColor colorNamed:@"Labels"]];
                [listCell.missingAmmountLabel setTextColor:[UIColor colorNamed:@"Labels"]];
                if (IS_IPHONE_5) {
                    listCell.missingAmmountLabel.font = [font fontWithSize:9];
                } else {
                    listCell.missingAmmountLabel.font = [font fontWithSize:13];
                }
                [listCell.lineView setHidden:YES];
            } else if (detailsVO.des_tipoGasto == nil){
                if ([detailsVO.des_tipoGasto containsString:@"OTROS"]) {
                    [listCell.lineView setHidden:NO];
                }
                listCell.concepLabel.text = detailsVO.fec_deposito;
                listCell.autorizedAmmountLabel.text = @"";
                listCell.checkedAmmountLabel.text = @"";
                UIFont *titleFont = listCell.autorizedAmmountLabel.font;
                NSUInteger len = listCell.missingAmmountLabel.text.length;
                if (len >= 12) {
                    if (IS_IPHONE_5) {
                        listCell.missingAmmountLabel.font = [titleFont fontWithSize:10];
                    } else {
                         listCell.missingAmmountLabel.font = [titleFont fontWithSize:13];
                    }
                }
                listCell.missingAmmountLabel.text = [NSString stringWithFormat:@"$%@", detailsVO.importe];
                [listCell.titleLabel setHidden:YES];
                [listCell.concepLabel setHidden:NO];
                [listCell.checkedAmmountLabel setHidden:NO];
                [listCell.autorizedAmmountLabel setHidden:NO];
                [listCell.missingAmmountLabel setHidden:NO];
                
                listCell.concepLabel.font = [titleFont fontWithSize:13];
                
                [listCell.concepLabel setTextColor:[UIColor colorNamed:@"Labels"]];
                [listCell.autorizedAmmountLabel setTextColor:[UIColor colorNamed:@"Labels"]];
                [listCell.checkedAmmountLabel setTextColor:[UIColor colorNamed:@"Labels"]];
                [listCell.missingAmmountLabel setTextColor:[UIColor colorNamed:@"Labels"]];
                
                return listCell;
            } else {
                if ([detailsVO.des_tipoGasto containsString:@"OTROS"]) {
                    [listCell.lineView setBackgroundColor:[UIColor colorNamed:@"Labels"]];
                } else {
                    [listCell.lineView setBackgroundColor:[UIColor colorNamed:@"Labels"]];
                }
                UIFont *normalFont = listCell.autorizedAmmountLabel.font;
                listCell.concepLabel.font = [normalFont fontWithSize:13];
                [listCell.lineView setHidden:NO];
                if (IS_IPHONE_5) {
                    listCell.missingAmmountLabel.font = [normalFont fontWithSize:10];
                } else {
                    listCell.missingAmmountLabel.font = [normalFont fontWithSize:13];
                }
                listCell.missingAmmountLabel.font = [normalFont fontWithSize:13];
                [listCell.concepLabel setTextColor:[UIColor colorNamed:@"Labels"]];
                [listCell.autorizedAmmountLabel setTextColor:[UIColor colorNamed:@"Labels"]];
                [listCell.checkedAmmountLabel setTextColor:[UIColor colorNamed:@"Labels"]];
                [listCell.missingAmmountLabel setTextColor:[UIColor colorNamed:@"Labels"]];
            }
            NSString *concept = detailsVO.des_tipoGasto;
            concept = [concept capitalizedString];
            listCell.concepLabel.text = concept;
            listCell.autorizedAmmountLabel.text = [NSString stringWithFormat:@"$%@", detailsVO.totalAutorizado];
            listCell.checkedAmmountLabel.text = [NSString stringWithFormat:@"$%@", detailsVO.totalComprobado];
            if ([listCell.checkedAmmountLabel.text containsString:@"-"] && ![listCell.checkedAmmountLabel.text containsString:@"."]) {
                listCell.checkedAmmountLabel.text = [listCell.checkedAmmountLabel.text stringByReplacingOccurrencesOfString:@"$" withString:@""];
            }
            listCell.missingAmmountLabel.text = [NSString stringWithFormat:@"$%@", detailsVO.totalFaltante];
            if ([listCell.missingAmmountLabel.text containsString:@"-"] && ![listCell.missingAmmountLabel.text containsString:@"."]) {
                listCell.missingAmmountLabel.text = [listCell.missingAmmountLabel.text stringByReplacingOccurrencesOfString:@"$" withString:@""];
            }
            UIFont *titleFont = listCell.autorizedAmmountLabel.font;
            if (IS_IPHONE_5) {
                listCell.missingAmmountLabel.font = [titleFont fontWithSize:9];
            } else {
                 listCell.missingAmmountLabel.font = [titleFont fontWithSize:13];
            }
            
            NSUInteger len = listCell.missingAmmountLabel.text.length;
            if (len >= 12) {
                if (IS_IPHONE_5) {
                    listCell.missingAmmountLabel.font = [titleFont fontWithSize:9];
                    listCell.checkedAmmountLabel.font = [titleFont fontWithSize:9];
                    listCell.autorizedAmmountLabel.font = [titleFont fontWithSize:9];
                } else {
                    listCell.missingAmmountLabel.font = [titleFont fontWithSize:12];
                    listCell.checkedAmmountLabel.font = [titleFont fontWithSize:12];
                    listCell.autorizedAmmountLabel.font = [titleFont fontWithSize:12];
                }
            }
            
            [listCell.checkedAmmountLabel setHidden:NO];
            [listCell.autorizedAmmountLabel setHidden:NO];
            [listCell.missingAmmountLabel setHidden:NO];
            [listCell.concepLabel setHidden:NO];
            [listCell.titleLabel setHidden:YES];
        }
        }
    [listCell setUserInteractionEnabled:NO];
    listCell.selectionStyle = UITableViewCellSelectionStyleNone;
    return listCell;
    
}

- (NSString*)formatValue:(float)intValue {
    NSNumberFormatter * formatter = [[NSNumberFormatter alloc] init];
    formatter.numberStyle = NSNumberFormatterCurrencyStyle;
    [formatter setLocale:[NSLocale currentLocale]];
    //NSLog(@"%@", formatter.locale.localeIdentifier);
    //NSLog(@"%@", formatter.locale.currencyCode);
    if ([formatter.locale.localeIdentifier isEqualToString:@"en_MX"]) {
        formatter.currencyCode = @"USD";
    } else {
        formatter.currencyCode = formatter.locale.currencyCode;
    }
    return [NSString stringWithFormat:@"%@",[formatter stringFromNumber: [NSNumber numberWithFloat:intValue]]];
}


@end
