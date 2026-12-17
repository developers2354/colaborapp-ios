//
//  ControlDetailShortViewController.m
//  KokoTemplate
//
//  Created by Sergio on 4/4/19.
//  Copyright © 2019 Kokonut. All rights reserved.
//

#import "ControlDetailShortViewController.h"
#import "RequestDetailVO.h"
#import "DetailRequestShortTableViewCell.h"

@interface ControlDetailShortViewController () <PushNavigationDelegate> {
    NSMutableArray *detailItems;
    NSMutableArray *originalItems;
    NSMutableArray *newValuesForDetail;
    NSMutableArray *sendArrayValues;
    NSMutableDictionary *editData;
    NSMutableDictionary *sendData;
    NSArray *originalDataArray;
    DeskChatViewController *action;
    AppDelegate *appDel;
}

@property (weak, nonatomic) IBOutlet UILabel *headerTitleLbael;
@property (weak, nonatomic) IBOutlet UIButton *backButton;
@property (weak, nonatomic) IBOutlet UIView *headerView;
@property (weak, nonatomic) IBOutlet UIButton *editButton;
@property (weak, nonatomic) IBOutlet UITableView *detailAmmountsTableView;
@property (weak, nonatomic) IBOutlet UILabel *totalAmmountLabel;
@property (weak, nonatomic) IBOutlet UIButton *cancelButton;
@property (weak, nonatomic) IBOutlet UIButton *okButton;
@property (weak, nonatomic) IBOutlet UILabel *beforeTotalLabel;
@property (weak, nonatomic) IBOutlet UILabel *workerLabel;
@property (weak, nonatomic) IBOutlet UILabel *managerLabel;
@property (weak, nonatomic) IBOutlet UILabel *totalLabel;

@property (weak, nonatomic) IBOutlet NSLayoutConstraint *detailAmmountHeight;

@property (weak, nonatomic) IBOutlet UIButton *chatButton;
@property (weak, nonatomic) IBOutlet UIImageView *notificationBadgeZendesk;

@property (nonatomic) BOOL editCheck;
@property (nonatomic) BOOL startEdit;
@property (nonatomic) BOOL editEnd;
@property (nonatomic) BOOL editFinish;
@property (nonatomic) BOOL sendValues;

@property (nonatomic, assign) float totalValue;
@property (strong, nonatomic) NSNumber *cellValue;
@property (strong, nonatomic) NSString *totalMainValue; 

@end

@implementation ControlDetailShortViewController
@synthesize delegate;

//DETALLE DE SOLICITUD DE GASTOS CORTO, MODIFICABLE PARA GERENTE.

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
    _totalValue = 0;
    _detailAmmountsTableView.delegate = self;
    _detailAmmountsTableView.dataSource = self;
    _detailAmmountsTableView.tableFooterView = [[UIView alloc] init];
    detailItems = [[NSMutableArray alloc] init];
    sendArrayValues = [[NSMutableArray alloc] init];
    newValuesForDetail = [[NSMutableArray alloc] init];
    originalItems = [[NSMutableArray alloc] init];
    originalDataArray = [[NSMutableArray alloc] init];
    editData = [[NSMutableDictionary alloc] init];
    sendData = [[NSMutableDictionary alloc] init];
    _totalMainValue = [[NSString alloc] init];
    if (_typeRequest != 1) {
        if ([_option isEqualToString:@"4"]) {
            _headerTitleLbael.text = @"Detalles de solicitud";
        } else {
            _headerTitleLbael.text = @"Detalles de control";
        }
    } else {
        _headerTitleLbael.text = @"Detalles de complemento";
    }
    
    NSMutableArray *arrayAutorizado;
    NSMutableArray *oldOriginalArray ;
    if (_typeRequest != 1) {
        arrayAutorizado = [_data objectForKey:@"GastoAutorizado"];
        oldOriginalArray = [_originalData objectForKey:@"GastoAutorizado"];
    } else {
        if ([_requestString containsString:@"complemento"]) {
            arrayAutorizado = [_data objectForKey:@"VerDetallesComplemento"];
            oldOriginalArray = [_originalData objectForKey:@"VerDetallesComplemento"];
        } else {
            _headerTitleLbael.text = @"Detalles de solicitud";
            arrayAutorizado = [_data objectForKey:@"VerDetallesSolicitud"];
            oldOriginalArray = [_originalData objectForKey:@"VerDetallesSolicitud"];
        }
        
    }
    
    [_detailAmmountsTableView setScrollEnabled:NO];
    
    for(int i=0;i<arrayAutorizado.count;i++) {
        RequestDetailVO *detailsVO = [[RequestDetailVO alloc] init];
        detailsVO = [Parser tryParseData:arrayAutorizado[i] toObjectOfClass:[RequestDetailVO class]];
        if ([detailsVO.des_tipoGasto containsString:@"TOTAL"]) {
            _totalAmmountLabel.text = [NSString stringWithFormat:@"$%@", detailsVO.imp_total];
            _beforeTotalLabel.text = [NSString stringWithFormat:@"$%@", detailsVO.imp_total];
        } else {
            [detailItems addObject:detailsVO];
        }
    }
    
    for(int i=0;i<oldOriginalArray.count;i++) {
        RequestDetailVO *detailsVO = [[RequestDetailVO alloc] init];
        detailsVO = [Parser tryParseData:oldOriginalArray[i] toObjectOfClass:[RequestDetailVO class]];
        if ([detailsVO.des_tipoGasto containsString:@"TOTAL"]) {
             _beforeTotalLabel.text = [NSString stringWithFormat:@"$%@", detailsVO.imp_total];
        } else {
            [originalItems addObject:detailsVO];
        }
    }
    
    originalDataArray = [[NSArray alloc] initWithArray:originalItems];
    newValuesForDetail = arrayAutorizado;
    int manager = [SimplePersistance GetUserInfo].EsGte;
    int substitute = [SimplePersistance GetUserInfo].EsSuplente;
    if ((manager != 1 && manager !=0) || (substitute != 1 && substitute !=0)) {
    } else {
        if (_workerFlow != YES) {
            if (_complementOn == YES && [_requestString isEqualToString:@"complemento"]) {
                [_editButton setHidden:NO];
                [_editButton setUserInteractionEnabled:YES];
                _editButton.layer.cornerRadius = 5;
            } else {
                if (_complementOn != YES && [_requestString isEqualToString:@"monto"]) {
                    [_editButton setHidden:NO];
                    [_editButton setUserInteractionEnabled:YES];
                    _editButton.layer.cornerRadius = 5;
                }
            }
//            [_editButton setHidden:NO];
//            [_editButton setUserInteractionEnabled:YES];
//            _editButton.layer.cornerRadius = 5;
        }
    }
    int newSize = 0;
    if (IS_IPHONE_5) {
        newSize = (int)detailItems.count * 44;
        [_detailAmmountsTableView setScrollEnabled:YES];
    } else {
        newSize = (int)detailItems.count * 54;
    }
    _detailAmmountHeight.constant = newSize;
    UIGestureRecognizer *tapper;
    tapper = [[UITapGestureRecognizer alloc]
              initWithTarget:self action:@selector(handleSingleTap:)];
    tapper.cancelsTouchesInView = NO;
    [self.view addGestureRecognizer:tapper];
}

-(void)viewDidLayoutSubviews {
    [super viewDidLayoutSubviews];
    //_headerView.layer.shadowColor = [UIColor colorWithRed:0.0f / 255.0f green:32.0f / 255.0f blue:56.0f / 255.0f alpha:0.60f].CGColor;
    _headerView.layer.shadowOffset = CGSizeMake(1, 2);
    _headerView.layer.shadowOpacity = 0.5;
    _headerView.layer.shadowRadius = 5;
    _okButton.layer.cornerRadius = 5;
    _cancelButton.layer.cornerRadius = 5;
}

#pragma mark - IBActions
//ACCIONES DE BOTONES.

- (IBAction)backAction:(id)sender {
    if (_sendValues == YES) {
        [delegate editValues:sendArrayValues newTotal:_totalAmmountLabel.text];
    }
    [self.navigationController popViewControllerAnimated:YES];
}

- (IBAction)editAction:(id)sender {
    if (_editCheck == YES) {
        _editCheck = NO;
        [_cancelButton setHidden:YES];
        [_cancelButton setUserInteractionEnabled:NO];
        [_okButton setHidden:YES];
        [_okButton setUserInteractionEnabled:NO];
        _startEdit = NO;
        [_beforeTotalLabel setHidden:YES];
        _status = 0;
    } else {
        _editCheck = YES;
        [_cancelButton setHidden:NO];
        [_cancelButton setUserInteractionEnabled:YES];
        [_okButton setHidden:NO];
        [_okButton setUserInteractionEnabled:YES];
        [_beforeTotalLabel setHidden:NO];
        [_editButton setHidden:YES];
        [_editButton setUserInteractionEnabled:NO];
        [_workerLabel setHidden:NO];
        [_managerLabel setHidden:NO];
        _totalLabel.text = @"Totales";
//        _beforeTotalLabel.text = _totalAmmountLabel.text;
        _status = 1;
    }
    [_detailAmmountsTableView reloadData];
}

- (IBAction)okAction:(id)sender {
    _editEnd = YES;
    _startEdit = NO;
    _editCheck = NO;
    _totalValue = 0;
    _editFinish = YES;
    [_detailAmmountsTableView reloadData];
    [_cancelButton setHidden:YES];
    [_cancelButton setUserInteractionEnabled:NO];
    [_okButton setHidden:YES];
    [_okButton setUserInteractionEnabled:NO];
    [_beforeTotalLabel setHidden:YES];
    [_editButton setHidden:NO];
    [_editButton setUserInteractionEnabled:YES];
    [_workerLabel setHidden:YES];
    [_managerLabel setHidden:YES];
    _totalLabel.text = @"Total";
    [self getValuesToSend];
//    [delegate editValues:newValuesForDetail];
}

- (IBAction)cancelAction:(id)sender {
    _startEdit = NO;
    _editCheck = NO;
    if (_editEnd == YES) {
        _totalAmmountLabel.text = _totalMainValue;
    } else {
        NSMutableArray *arrayAutorizado = [_data objectForKey:@"GastoAutorizado"];
        for(int i=0;i<arrayAutorizado.count;i++) {
            RequestDetailVO *detailsVO = [[RequestDetailVO alloc] init];
            detailsVO = [Parser tryParseData:arrayAutorizado[i] toObjectOfClass:[RequestDetailVO class]];
            if ([detailsVO.des_tipoGasto containsString:@"TOTAL"]) {
                _totalAmmountLabel.text = [NSString stringWithFormat:@"$%@", detailsVO.imp_total];
            }
        }
    }
    _editEnd = NO;
    [_detailAmmountsTableView reloadData];
    [_cancelButton setHidden:YES];
    [_cancelButton setUserInteractionEnabled:NO];
    [_okButton setHidden:YES];
    [_okButton setUserInteractionEnabled:NO];
    [_beforeTotalLabel setHidden:YES];
    [_editButton setHidden:NO];
    [_editButton setUserInteractionEnabled:YES];
    [_workerLabel setHidden:YES];
    [_managerLabel setHidden:YES];
    _totalLabel.text = @"Total";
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

#pragma mark - Table View Delegate
//DELEGADO DE TABLEVIEW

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
    viewHeader = [[UIView alloc]initWithFrame:CGRectMake(0, 0, _detailAmmountsTableView.frame.size.width, 1.0)];
    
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
    [tableView registerNib:[UINib nibWithNibName:@"DetailRequestShortTableViewCell" bundle:[NSBundle mainBundle]] forCellReuseIdentifier:@"DetailRequestShort"];
    DetailRequestShortTableViewCell *listCell = [tableView dequeueReusableCellWithIdentifier:@"DetailRequestShort"];
    
    if(!listCell)
    {
        listCell = [[DetailRequestShortTableViewCell alloc]initWithStyle:UITableViewCellStyleDefault reuseIdentifier:@"DetailRequestShort"];
        
    }
    [listCell.lineView setHidden:NO];
    RequestDetailVO *detailsVO = detailItems[position];
    if (_editFinish == YES) {
//        listCell.ammountTextField.text = [editData objectForKey:[NSString stringWithFormat:@"%ld", (long)position]];
        listCell.ammountLabel.text = listCell.ammountTextField.text;
    } else {
        NSString *concept = detailsVO.des_tipoGasto;
        concept = [concept capitalizedString];
        listCell.conceptLabel.text = concept;
        listCell.ammountLabel.text = [NSString stringWithFormat:@"$%@",detailsVO.imp_total];
    }
    
    [listCell.conceptLabel setTextColor:[UIColor colorWithRed:(95/255.f) green:(96/255.f) blue:(98/255.f) alpha:1]];
    [listCell.ammountLabel setTextColor:[UIColor colorWithRed:(30/255.f) green:(31/255.f) blue:(31/255.f) alpha:1]];
    [listCell.ammountLabel setHidden:NO];
    [listCell.conceptLabel setHidden:NO];
    [listCell.titleLabel setHidden:YES];
    if (_editCheck == YES) {
        [listCell editModeOn:YES];
        listCell.ammountTextField.delegate = self;
        listCell.ammountTextField.tag = position;
        if (_startEdit == YES) {
            listCell.ammountTextField.text = [editData objectForKey:[NSString stringWithFormat:@"%ld", (long)position]];
            RequestDetailVO *originalVO = originalDataArray[position];
            if (originalVO.clv_editar == 0) {
                [listCell.ammountTextField setUserInteractionEnabled:NO];
                [listCell.ammountTextField setTextColor:[UIColor colorWithRed:(155/255.f) green:(155/255.f) blue:(155/255.f) alpha:1]];
            } else {
                [listCell.ammountTextField setUserInteractionEnabled:YES];
                [listCell.ammountTextField setTextColor:[UIColor blackColor]];
            }
            if ([listCell.ammountTextField.text isEqualToString:@""]) {
                listCell.ammountTextField.text = [NSString stringWithFormat:@"$%@", detailsVO.imp_total];
            }
        } else {
            listCell.ammountTextField.text = listCell.ammountLabel.text;
            RequestDetailVO *originalVO = originalDataArray[position];
            listCell.ammountLabel.text = [NSString stringWithFormat:@"$%@", originalVO.imp_total];
            if ([originalVO.des_tipoGasto containsString:@"TOTAL"]) {
                _beforeTotalLabel.text = [NSString stringWithFormat:@"$%@", originalVO.imp_total];
            }
            if (originalVO.clv_editar == 0) {
                [listCell.ammountTextField setUserInteractionEnabled:NO];
                [listCell.ammountTextField setTextColor:[UIColor colorWithRed:(155/255.f) green:(155/255.f) blue:(155/255.f) alpha:1]];
            } else {
                [listCell.ammountTextField setUserInteractionEnabled:YES];
                [listCell.ammountTextField setTextColor:[UIColor blackColor]];
            }
        }
    } else {
        if (_editEnd == YES) {
            listCell.ammountLabel.text = listCell.ammountTextField.text;
        } else {
            [editData setValue:listCell.ammountLabel.text forKey:[NSString stringWithFormat:@"%ld", (long)position]];
        }
        
        [listCell editModeOn:NO];
    }
    
    [listCell setBackgroundColor:[UIColor clearColor]];
    listCell.selectionStyle = UITableViewCellSelectionStyleNone;
    return listCell;
    
}

//Accion para desaparecer el teclado al tocar la pantalla
- (void)handleSingleTap:(UITapGestureRecognizer *) sender {
    [self.view endEditing:YES];
}

-(void)doneToolbar {
    [self resignFirstResponder];
    [self.view endEditing:YES];
}

#pragma mark - Texfield delegate
//DELEGADO DE TEXTFIELDS

-(void)textFieldDidBeginEditing:(UITextField *)textField {
    CGPoint pointInTable = [textField.superview convertPoint:textField.frame.origin toView:_detailAmmountsTableView];
    CGPoint contentOffset = _detailAmmountsTableView.contentOffset;
    
    contentOffset.y = (pointInTable.y - textField.inputAccessoryView.frame.size.height);
    
    //NSLog(@"contentOffset is: %@", NSStringFromCGPoint(contentOffset));
    
    [_detailAmmountsTableView setContentOffset:contentOffset animated:YES];
}

-(void)textFieldDidEndEditing:(UITextField *)textField {
    _startEdit = YES;
    [textField resignFirstResponder];
    if (textField.text.length >= 10) {
        UIFont *font = textField.font;
        textField.font = [font fontWithSize:10];
    }
    
    if ([textField.superview.superview isKindOfClass:[UITableViewCell class]])
    {
        UITableViewCell *cell = (UITableViewCell*)textField.superview.superview;
        NSIndexPath *indexPath = [_detailAmmountsTableView indexPathForCell:cell];
        
        [_detailAmmountsTableView scrollToRowAtIndexPath:indexPath atScrollPosition:UITableViewScrollPositionMiddle animated:TRUE];
    }
    
    [editData removeObjectForKey:[NSString stringWithFormat:@"%ld", textField.tag]];
    if ([textField.text isEqualToString:@""]) {
        textField.text = @"$0.00";
        [editData setValue:@"0.00" forKey:[NSString stringWithFormat:@"%ld", textField.tag]];
    } else if ([textField.text containsString:@"."]) {
        [editData setValue:textField.text forKey:[NSString stringWithFormat:@"%ld", textField.tag]];
    } else {
        NSString *value =textField.text;
        textField.text = [NSString stringWithFormat:@"%@.00", value];
        [editData setValue:textField.text forKey:[NSString stringWithFormat:@"%ld", textField.tag]];
    }
    [self totalValueFormat];
}

-(BOOL)textField:(UITextField *)textField shouldChangeCharactersInRange:(NSRange)range replacementString:(NSString *)string {
    if ([textField isFirstResponder]) {
        if ([[[textField textInputMode] primaryLanguage] isEqualToString:@"emoji"] || ![[textField textInputMode] primaryLanguage]) {
            return NO;
        }
    }
    
    if ([string isEqualToString:@"."] && [textField.text isEqualToString:@""]) {
        textField.text = @"$0.";
        return NO;
    }
    
    if (textField.text.length > 11 && range.length!=1 && string.length!=0) {
    } else {
        if (([string isEqualToString:@"0"] || [string isEqualToString:@""]) && [textField.text rangeOfString:@"."].location < range.location) {
            return YES;
        }
        
        if (range.length==1 && string.length==0 && (textField.text.length == 2)) {
            textField.text = @"";
            //            if (textField.tag == 0) {
            //                _withdrawTotal = 0;
            //            } else {
            //                _savinsTotal = 0;
            //            }
            return NO;
        }
        
        // First check whether the replacement string's numeric...
        NSCharacterSet *cs = [[NSCharacterSet characterSetWithCharactersInString:@"0123456789"] invertedSet];
        NSString *filtered = [[string componentsSeparatedByCharactersInSet:cs] componentsJoinedByString:@""];
        bool isNumeric = [string isEqualToString:filtered];
        
        // Then if the replacement string's numeric, or if it's
        // a backspace, or if it's a decimal point and the text
        // field doesn't already contain a decimal point,
        // reformat the new complete number using
        // NSNumberFormatterDecimalStyle
        if (isNumeric ||
            [string isEqualToString:@""] ||
            ([string isEqualToString:@"."] &&
             [textField.text rangeOfString:@"."].location == NSNotFound)) {
                
                // Create the decimal style formatter
                NSNumberFormatter *formatter = [[NSNumberFormatter alloc] init];
                [formatter setNumberStyle:NSNumberFormatterDecimalStyle];
                [formatter setMaximumFractionDigits:10];
                
                // Combine the new text with the old; then remove any
                // commas from the textField before formatting
                NSString *combinedText = [textField.text stringByReplacingCharactersInRange:range withString:string];
                NSString *numberWithoutCommas = [combinedText stringByReplacingOccurrencesOfString:@"," withString:@""];
                numberWithoutCommas = [numberWithoutCommas stringByReplacingOccurrencesOfString:@"$" withString:@""];
                NSNumber *number = [formatter numberFromString:numberWithoutCommas];
                
                //                if (textField.tag == 0) {
                //                    _withdrawTotal = number;
                //                } else {
                //                    _savinsTotal = number;
                //                }
                
                NSString *formattedString = [formatter stringFromNumber:number];
                
                // If the last entry was a decimal or a zero after a decimal,
                // re-add it here because the formatter will naturally remove
                // it.
                if ([string isEqualToString:@"."] &&
                    range.location == textField.text.length) {
                    formattedString = [formattedString stringByAppendingString:@"."];
                }
                
                textField.text = [NSString stringWithFormat:@"$%@", formattedString];
                
                
                
                
            }
        
        // Return no, because either the replacement string is not
        // valid or it is and the textfield has already been updated
        // accordingly
        return NO;
    }
    return NO;
}

- (NSString*)formatValue:(float)intValue {
    NSNumberFormatter *formatter = [[NSNumberFormatter alloc] init];
    [formatter setNumberStyle:NSNumberFormatterDecimalStyle];
    [formatter setMaximumFractionDigits:10];
    [formatter setMinimumFractionDigits:2];
    NSString *totalValue = [NSString stringWithFormat:@"%.02f", intValue];
    NSNumber *number = [formatter numberFromString:totalValue];
    return [formatter stringFromNumber:number];
}

- (BOOL)canPerformAction:(SEL)action withSender:(id)sender {
    [[NSOperationQueue mainQueue] addOperationWithBlock:^{
        [[UIMenuController sharedMenuController] setMenuVisible:NO animated:NO];
    }];
    return [super canPerformAction:action withSender:sender];
}

-(void)totalValueFormat {
    _totalValue = 0;
    for (int i=0; i<detailItems.count; i++) {
        NSString *pay = [editData objectForKey:[NSString stringWithFormat:@"%d", i]];
        if (pay == nil) {
            RequestDetailVO *backupDetail = detailItems[i];
            pay = [NSString stringWithFormat:@"$%@", backupDetail.imp_total];
        }
        pay = [pay stringByReplacingOccurrencesOfString:@"," withString:@""];
        pay = [pay stringByReplacingOccurrencesOfString:@"$" withString:@""];
        _totalValue = _totalValue + [pay floatValue];
    }
    _totalAmmountLabel.text = [NSString stringWithFormat:@"$%@", [self formatValue:_totalValue]];
    _totalMainValue = _totalAmmountLabel.text;
    if (_totalAmmountLabel.text.length > 10) {
        UIFont *font = _totalAmmountLabel.font;
        _totalAmmountLabel.font = [font fontWithSize:12];
    }
}

//DELEGADO PARA REGRESAR VALORES MODIFICADOS POR GERENTE

-(void) getValuesToSend {
    for (int i=0; i<newValuesForDetail.count; i++) {
        NSMutableDictionary *newValuesDict = [[NSMutableDictionary alloc] init];
        NSString *keys = [newValuesForDetail[i] objectForKey:@"des_tipoGasto"];
        NSNumber *type = [newValuesForDetail[i] objectForKey:@"idu_tipoGasto"];
        [newValuesDict setValue:keys forKey:@"des_tipoGasto"];
        [newValuesDict setValue:type forKey:@"idu_tipoGasto"];
        NSString *pay = [editData objectForKey:[NSString stringWithFormat:@"%d", i]];
        if (pay == nil) {
            pay = [NSString stringWithFormat:@"$%@", [newValuesForDetail[i] objectForKey:@"imp_total"]];
        }
        if ([keys containsString:@"TOTAL"]) {
            pay = _totalAmmountLabel.text;
        }
        pay = [pay stringByReplacingOccurrencesOfString:@"$" withString:@""];
        [newValuesDict setValue:pay forKey:@"imp_total"];
        [sendArrayValues addObject:newValuesDict];
    }
//    if ([_requestString isEqualToString:@"complemento"]) {
//        [sendData setObject:sendArrayValues forKey:@"VerDetallesComplemento"];
//    } else {
//        [sendData setObject:sendArrayValues forKey:@"GastoAutorizado"];
//    }
    
    _sendValues = YES;
}

@end
