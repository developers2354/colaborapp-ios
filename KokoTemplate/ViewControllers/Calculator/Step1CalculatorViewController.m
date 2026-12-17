//
//  Step1CalculatorViewController.m
//  KokoTemplate
//
//  Created by Sergio on 13/02/23.
//  Copyright © 2023 Kokonut. All rights reserved.
//

#import "Step1CalculatorViewController.h"
#import "CalculatorDataShowTableViewCell.h"
#import "CalculatorDataShowMonthTableViewCell.h"
#import "CalculatorTitleTableViewCell.h"
#import "ResultImageTableViewCell.h"
#import "CalculatorDataDetailTableViewCell.h"
#import "Step2CalculatorViewController.h"
#import "spaceCalculatorTableViewCell.h"
#import "TitleDateCalculatorTableViewCell.h"
#import "CalculatorWSFacade.h"
#import "CalculatorVO.h"
#import "Colaborador.h"


@interface Step1CalculatorViewController () {
    YBHud *hud;
    NSMutableArray *arrayToShow;
}
@property (weak, nonatomic) IBOutlet UIView *headerView;
@property (weak, nonatomic) IBOutlet UITableView *stepOneTableView;
@property (nonatomic) BOOL checkOn;
@property (weak, nonatomic) IBOutlet UIView *contactView;
@property (nonatomic, assign) NSInteger totalValue;
@property (strong, nonatomic) CalculatorVO *infoVO;
@property (strong, nonatomic) NSString *saveDate;

@end

@implementation Step1CalculatorViewController

- (void)viewDidLoad {
    [super viewDidLoad];
    hud = [[YBHud alloc] initWithHudType:DGActivityIndicatorAnimationTypeBallBeat andText:@"Cargando"];
    [hud showInView:self.view animated:YES];
    arrayToShow = [[NSMutableArray alloc] init];
    _infoVO = [[CalculatorVO alloc] init];
    _totalValue = 0;
    _saveDate = [[NSString alloc] init];
    _stepOneTableView.delegate = self;
    _stepOneTableView.dataSource = self;
    [_stepOneTableView registerNib:[UINib nibWithNibName:@"TitleDateCalculatorTableViewCell" bundle:[NSBundle mainBundle]] forCellReuseIdentifier:@"InfoDateCalculatorCell"];
    [_stepOneTableView registerNib:[UINib nibWithNibName:@"CalculatorDataShowTableViewCell" bundle:[NSBundle mainBundle]] forCellReuseIdentifier:@"CalculatorDataShowCell"];
    [_stepOneTableView registerNib:[UINib nibWithNibName:@"spaceCalculatorTableViewCell" bundle:[NSBundle mainBundle]] forCellReuseIdentifier:@"SpaceCalculatorCell"];
    [_stepOneTableView registerNib:[UINib nibWithNibName:@"CalculatorDataShowMonthTableViewCell" bundle:[NSBundle mainBundle]] forCellReuseIdentifier:@"CalculatorMonthCell"];
    [_stepOneTableView registerNib:[UINib nibWithNibName:@"CalculatorTitleTableViewCell" bundle:[NSBundle mainBundle]] forCellReuseIdentifier:@"CalculatorTitleCell"];
    [_stepOneTableView registerNib:[UINib nibWithNibName:@"CalculatorDataTableViewCell" bundle:[NSBundle mainBundle]] forCellReuseIdentifier:@"CalculatorDataCell"];
    [_stepOneTableView registerNib:[UINib nibWithNibName:@"CalculatorDataDetailTableViewCell" bundle:[NSBundle mainBundle]] forCellReuseIdentifier:@"CalculatorDataDetailCell"];
    [_stepOneTableView registerNib:[UINib nibWithNibName:@"ResultImageTableViewCell" bundle:[NSBundle mainBundle]] forCellReuseIdentifier:@"TotalAmountCell"];
    [_stepOneTableView registerNib:[UINib nibWithNibName:@"ContinueButtonTableViewCell" bundle:[NSBundle mainBundle]] forCellReuseIdentifier:@"ContinueButtonCell"];
    _stepOneTableView.tableFooterView = [[UIView alloc] init];
    _stepOneTableView.bounces = YES;
    tieneSaldoAER10 = NO;
    tieneSaldoAER60 = NO;
    [self connected];
    [self stepService];
    // Do any additional setup after loading the view from its nib.
}

-(void)viewDidLayoutSubviews {
    [super viewDidLayoutSubviews];
   
    _headerView.layer.shadowColor = [UIColor colorWithRed:0.0f / 255.0f green:32.0f / 255.0f blue:56.0f / 255.0f alpha:0.60f].CGColor;
    _headerView.layer.shadowOffset = CGSizeMake(1, 2);
    _headerView.layer.shadowOpacity = 0.5;
    _headerView.layer.shadowRadius = 5;
    
    _contactView.layer.shadowColor = [UIColor colorWithRed:0.0f / 255.0f green:32.0f / 255.0f blue:56.0f / 255.0f alpha:0.60f].CGColor;
    _contactView.layer.shadowOffset = CGSizeMake(-1, -2);
    _contactView.layer.shadowOpacity = 1;
    _contactView.layer.shadowRadius = 2;
    _contactView.hidden = YES;
}

- (void)viewWillLayoutSubviews {
    [super viewWillLayoutSubviews];
}


#pragma mark - IBAction

- (IBAction)backAction:(id)sender {
    [self.navigationController popViewControllerAnimated:YES];
}


#pragma mark - UITableViewDelegate
//DELEGADOS DE TABLEVIEW

- (NSInteger) tableView:(UITableView *)tableView numberOfRowsInSection:(NSInteger)section{
    return  1;
}

- (NSInteger)numberOfSectionsInTableView:(UITableView *)tableView {
    // Return the number of sections.
    int count = (int)arrayToShow.count;
    return count;
}

-(CGFloat)tableView:(UITableView *)tableView heightForRowAtIndexPath:(NSIndexPath *)indexPath {
    NSString *checkSection = [NSString stringWithFormat:@"%@", arrayToShow[indexPath.section]];
    if ([checkSection containsString:@"DATE"]) {
        return 96;
    } else if ([checkSection containsString:@"SPACE"]) {
        return 16;
    } else if ([checkSection containsString:@"MENSUAL"]) {
        return 72;
    } else if ([checkSection containsString:@"MAINTITLE"]) {
        return 63;
    } else if ([checkSection containsString:@"TITLECAJA"] || [checkSection containsString:@"TITLEFONDO"]) {
        if (_checkOn != YES) {
            return 0;
        } else {
            return 63;
        }
    } else if ([checkSection containsString:@"TOTAL:"]) {
        return 130;
    } else if ([checkSection containsString:@"BUTTON"]) {
        return 100;
    } else if ([checkSection containsString:@"FONDO:"] || [checkSection containsString:@"ORDINARIAS:"] || [checkSection containsString:@"ADICIONALES:"] || [checkSection containsString:@"AER:"] || [checkSection containsString:@"60AER:"]) {
        if (_checkOn != YES) {
            return 0;
        } else {
            return 56;
        }
    } else {
        return 157;
    }
}

- (UITableViewCell *)tableView:(UITableView *)tableView cellForRowAtIndexPath:(NSIndexPath *)indexPath {
    static NSString *cellIDentifier = @"";
    NSString *checkSection = [NSString stringWithFormat:@"%@", arrayToShow[indexPath.section]];
    if ([checkSection containsString:@"DATE"]) {
        cellIDentifier = @"InfoDateCalculatorCell";
        TitleDateCalculatorTableViewCell *cell = [tableView dequeueReusableCellWithIdentifier:cellIDentifier];
        if(!cell)
        {
            cell = [[TitleDateCalculatorTableViewCell alloc]initWithStyle:UITableViewCellStyleDefault reuseIdentifier:cellIDentifier];
            
        }
        cell.dateStepLabel.text = _infoVO.FechaCorte;
        cell.selectionStyle = UITableViewCellSelectionStyleNone;
        return cell;
    
    } else if ([checkSection containsString:@"SPACE"]) {
        cellIDentifier = @"SpaceCalculatorCell";
        spaceCalculatorTableViewCell *cell = [tableView dequeueReusableCellWithIdentifier:cellIDentifier];
        if(!cell)
        {
            cell = [[spaceCalculatorTableViewCell alloc]initWithStyle:UITableViewCellStyleDefault reuseIdentifier:cellIDentifier];
            
        }
        cell.selectionStyle = UITableViewCellSelectionStyleNone;
        return cell;
    } else if ([checkSection containsString:@"MAINTITLE"]) {
        cellIDentifier = @"CalculatorTitleCell";
        CalculatorTitleTableViewCell *cell = [tableView dequeueReusableCellWithIdentifier:cellIDentifier];
        if(!cell)
        {
            cell = [[CalculatorTitleTableViewCell alloc]initWithStyle:UITableViewCellStyleDefault reuseIdentifier:cellIDentifier];
            
        }
        return cell;
    } else if ([checkSection containsString:@"TITLECAJA"] || [checkSection containsString:@"TITLEFONDO"]) {
        cellIDentifier = @"CalculatorDataCell";
        CalculatorDataTableViewCell *cell = [tableView dequeueReusableCellWithIdentifier:cellIDentifier];
        if(!cell)
        {
            cell = [[CalculatorDataTableViewCell alloc]initWithStyle:UITableViewCellStyleDefault reuseIdentifier:cellIDentifier];
            
        }
        if ([checkSection containsString:@"TITLECAJA"]) {
            cell.titleData.text = @"Caja de ahorro";
            cell.option = 1;
        } else {
            cell.titleData.text = @"Fondo de ahorro";
            cell.option = 0;
        }
        [cell mainVC:self];
        cell.delegate = self;
        cell.selectionStyle = UITableViewCellSelectionStyleNone;
        return cell;
    } else if ([checkSection containsString:@"BUTTON"]) {
        cellIDentifier = @"ContinueButtonCell";
        ContinueButtonTableViewCell *cell = [tableView dequeueReusableCellWithIdentifier:cellIDentifier];
        if(!cell)
        {
            cell = [[ContinueButtonTableViewCell alloc]initWithStyle:UITableViewCellStyleDefault reuseIdentifier:cellIDentifier];
            
        }
        cell.delegate = self;
        cell.selectionStyle = UITableViewCellSelectionStyleNone;
        return cell;
    } else if ([checkSection containsString:@"MENSUAL:"]) {
        cellIDentifier = @"CalculatorMonthCell";
        CalculatorDataShowMonthTableViewCell *cell = [tableView dequeueReusableCellWithIdentifier:cellIDentifier];
        if(!cell)
        {
            cell = [[CalculatorDataShowMonthTableViewCell alloc]initWithStyle:UITableViewCellStyleDefault reuseIdentifier:cellIDentifier];
            
        }
        cell.selectionStyle = UITableViewCellSelectionStyleNone;
        cell.layer.shadowColor = [UIColor colorWithRed:0.0f / 255.0f green:32.0f / 255.0f blue:56.0f / 255.0f alpha:0.30f].CGColor;
        cell.layer.shadowOffset = CGSizeMake(1, 2);
        cell.layer.shadowRadius = 3.0;
        cell.layer.shadowOpacity = 0.5;
        cell.layer.cornerRadius = 6;
        cell.contentView.clipsToBounds = NO;
        cell.contentView.layer.masksToBounds = NO;
//        cell.clipsToBounds = YES;
        cell.ammountLabel.text = [NSString stringWithFormat:@"%@", checkSection];
        cell.ammountLabel.text = [cell.ammountLabel.text stringByReplacingOccurrencesOfString:@"MENSUAL:" withString:@""];
        return cell;
    } else if ([checkSection containsString:@"TOTAL:"]) {
        cellIDentifier = @"TotalAmountCell";
        ResultImageTableViewCell *cell = [tableView dequeueReusableCellWithIdentifier:cellIDentifier];
        if(!cell)
        {
            cell = [[ResultImageTableViewCell alloc]initWithStyle:UITableViewCellStyleDefault reuseIdentifier:cellIDentifier];
            
        }
        cell.totalValueLabel.text = [NSString stringWithFormat:@"%@", checkSection];
        cell.totalValueLabel.text = [cell.totalValueLabel.text stringByReplacingOccurrencesOfString:@"TOTAL:" withString:@""];
        cell.selectionStyle = UITableViewCellSelectionStyleNone;
        cell.layer.cornerRadius = 3;
        cell.clipsToBounds = YES;
        return cell;
    } else if ([checkSection containsString:@"FONDO:"] || [checkSection containsString:@"ORDINARIAS:"] || [checkSection containsString:@"ADICIONALES:"] || [checkSection containsString:@"AER:"] || [checkSection containsString:@"60AER:"]) {
        cellIDentifier = @"CalculatorDataDetailCell";
        CalculatorDataDetailTableViewCell *cell = [tableView dequeueReusableCellWithIdentifier:cellIDentifier];
        if(!cell)
        {
            cell = [[CalculatorDataDetailTableViewCell alloc]initWithStyle:UITableViewCellStyleDefault reuseIdentifier:cellIDentifier];
            
        }
        [cell mainVC:self];
        if ([checkSection containsString:@"ORDINARIAS:"]) {
            [cell.toolTipButton setHidden:YES];
            [cell.toolTipButton setUserInteractionEnabled:NO];
            cell.titleLabel.text = @"Aportaciones ordinarias";
            cell.ammountLabel.text = checkSection;
            cell.ammountLabel.text = [cell.ammountLabel.text stringByReplacingOccurrencesOfString:@"ORDINARIAS:" withString:@""];
            [cell.lineBackGroundView setBackgroundColor:[UIColor whiteColor]];
        } else if ([checkSection containsString:@"ADICIONALES:"]) {
            [cell.toolTipButton setHidden:YES];
            [cell.toolTipButton setUserInteractionEnabled:NO];
            cell.titleLabel.text = @"Aportaciones adicionales";
            cell.ammountLabel.text = checkSection;
            cell.ammountLabel.text = [cell.ammountLabel.text stringByReplacingOccurrencesOfString:@"ADICIONALES:" withString:@""];
            [cell.lineBackGroundView setBackgroundColor:[UIColor whiteColor]];
        } else if ([checkSection containsString:@"60AER:"]) {
            [cell.toolTipButton setHidden:NO];
            [cell.toolTipButton setUserInteractionEnabled:YES];
            cell.titleLabel.text = @"AER 60";
            cell.ammountLabel.text = checkSection;
            cell.ammountLabel.text = [cell.ammountLabel.text stringByReplacingOccurrencesOfString:@"60AER:" withString:@""];
            cell.option = 3;
            [cell.lineBackGroundView setBackgroundColor:[UIColor colorWithRed:219.0f / 255.0f green:219.0f / 255.0f blue:219.0f / 255.0f alpha:1.0f]];
        } else if ([checkSection containsString:@"AER:"]) {
            [cell.toolTipButton setHidden:NO];
            [cell.toolTipButton setUserInteractionEnabled:YES];
            cell.titleLabel.text = @"AER";
            cell.ammountLabel.text = checkSection;
            cell.ammountLabel.text = [cell.ammountLabel.text stringByReplacingOccurrencesOfString:@"AER:" withString:@""];
            cell.option = 2;
            [cell.lineBackGroundView setBackgroundColor:[UIColor whiteColor]];
        } else {
            [cell.toolTipButton setHidden:YES];
            [cell.toolTipButton setUserInteractionEnabled:NO];
            cell.titleLabel.text = @"Fondo de ahorro";
            cell.ammountLabel.text = checkSection;
            cell.ammountLabel.text = [cell.ammountLabel.text stringByReplacingOccurrencesOfString:@"FONDO:" withString:@""];
            [cell.lineBackGroundView setBackgroundColor:[UIColor colorWithRed:219.0f / 255.0f green:219.0f / 255.0f blue:219.0f / 255.0f alpha:1.0f]];
        }
        cell.selectionStyle = UITableViewCellSelectionStyleNone;
        cell.clipsToBounds = YES;
        return cell;
    } else {
        cellIDentifier = @"CalculatorDataShowCell";
        CalculatorDataShowTableViewCell *cell = [tableView dequeueReusableCellWithIdentifier:cellIDentifier];
        if(!cell)
        {
            cell = [[CalculatorDataShowTableViewCell alloc]initWithStyle:UITableViewCellStyleDefault reuseIdentifier:cellIDentifier];
            
        }
        
        NSString *age = [NSString stringWithFormat:@"%@", [arrayToShow[indexPath.section] objectForKey:@"años"]];
        NSString *antiquity = [NSString stringWithFormat:@"%@", [arrayToShow[indexPath.section] objectForKey:@"meses"]];
        NSString *salary = [NSString stringWithFormat:@"%@", [arrayToShow[indexPath.section] objectForKey:@"base"]];
        
        cell.ageLabel.text = age;
        cell.antiquityLabel.text = antiquity;
        cell.baseSalariLabel.text = salary;
        
        cell.selectionStyle = UITableViewCellSelectionStyleNone;
        return cell;
    }
}

- (void)tableView:(UITableView *)tableView didSelectRowAtIndexPath:(NSIndexPath *)indexPath {
    NSString *checkSection = [NSString stringWithFormat:@"%@", arrayToShow[indexPath.section]];
    if ([checkSection containsString:@"MAINTITLE"]) {
        CalculatorTitleTableViewCell *cell = (CalculatorTitleTableViewCell *)[_stepOneTableView cellForRowAtIndexPath: indexPath];
        [_stepOneTableView beginUpdates];
        if (_checkOn != YES) {
            cell.arrowImage.image = [UIImage imageNamed:@"icnArrowUp"];
            _checkOn = YES;
            [self viewDidLayoutSubviews];
        } else {
            cell.arrowImage.image = [UIImage imageNamed:@"icnArrowDown"];
            _checkOn = NO;
            [self viewDidLayoutSubviews];
        }
        [_stepOneTableView endUpdates];
    }
}

- (void)pressToolTip {
    
}

- (void)goNavigation {
    Step2CalculatorViewController *navigation = [[Step2CalculatorViewController alloc]initWithNibName:@"Step2CalculatorViewController" bundle:[NSBundle mainBundle]];
    navigation.infoVO = _infoVO;
    navigation.arrayData = arrayToShow;
    navigation.saveDate = _saveDate;
    [self.navigationController pushViewController:navigation animated:YES];
}

-(void)callService {
    NSString *idUser = [NSString stringWithFormat:@"%d", [SimplePersistance GetUserInfo].cliente];
    [CalculatorWSFacade calculatorService:idUser option:0 successBlock:^(id data) {
        BaseWSResponseVO *responseData = [Parser tryParseData:[data objectForKey:@"meta"] toObjectOfClass:[BaseWSResponseVO class]];
        if([responseData.status isEqualToString:@"ERROR"]){
            // ERROR
            NSMutableArray *result = [[data objectForKey:@"data"] objectForKey:@"response"];
            NSString *errorCode = [NSString stringWithFormat:@"%@", [result valueForKey:@"errorCode"]];
            [hud dismiss];
            [self presentViewController:[Alerts showNewAlertWithTitle:@"Alerta" andMessage:@"Servicio no disponible en este momento, intente más tarde" titleButton:@"Aceptar" setAcceptBlock:^{
                if ([errorCode isEqualToString:@"-6"]) {
                    LogOutHelper *navigation = [[LogOutHelper alloc] init];
                    [navigation logOutNavigation:self.navigationController];
                }
            } btnCancel:NO andSetCancel:nil errorCode:errorCode whitFontSize:0] animated:YES completion:nil];
        }else{
            [arrayToShow addObject:@"DATE"];
            NSMutableDictionary *dict = [[NSMutableDictionary alloc] init];
            CalculatorVO *calculatorVO = [[CalculatorVO alloc] init];
            NSMutableArray *result = [[data objectForKey:@"data"] objectForKey:@"response"];
//            GeneralTimer *timer = [[GeneralTimer alloc] init];
//            [timer startTimer];
//            [[NSUserDefaults standardUserDefaults] setObject:@"Calculadora" forKey:@"seccion"];
//            [[NSUserDefaults standardUserDefaults] synchronize];
            calculatorVO = [Parser tryParseData:result toObjectOfClass:[calculatorVO class]];
            _infoVO = calculatorVO;
            _saveDate = calculatorVO.Antiguedad;
            NSDateFormatter *dateFormatter = [[NSDateFormatter alloc] init];
            [dateFormatter setDateFormat:@"dd/MM/yyyy"];
            if (![calculatorVO.FechaNacimiento isEqualToString:@""] || calculatorVO.FechaNacimiento != NULL || [calculatorVO.FechaNacimiento isEqualToString:@"nil"]) {
                NSString *birthDateString = [NSString stringWithFormat:@"%@", calculatorVO.FechaNacimiento];
                NSDate *birthDate = [dateFormatter dateFromString:birthDateString];
                NSDate *todayDate = [NSDate date];
                NSDateComponents* ageComponents = [[NSCalendar currentCalendar]
                                                   components:NSCalendarUnitYear
                                                   fromDate:birthDate
                                                   toDate:todayDate
                                                   options:0];
                int age = (int)[ageComponents year];
                NSString *ageString = [NSString stringWithFormat:@"%d años", age];
                calculatorVO.ageNumber = age;
                [dict setObject:ageString forKey:@"años"];
            }
            
            if (![calculatorVO.Antiguedad isEqualToString:@""] || calculatorVO.Antiguedad != NULL || [calculatorVO.Antiguedad isEqualToString:@"nil"]) {
                NSDate *antiquityDate = [dateFormatter dateFromString:calculatorVO.Antiguedad];
                NSDateFormatter *formatter = [[NSDateFormatter alloc] init];
                formatter.locale = [NSLocale localeWithLocaleIdentifier:@"es"];
                [formatter setDateFormat:@"yyyy"];
                NSDate *todayDate = [NSDate date];
                NSDateComponents* ageComponents = [[NSCalendar currentCalendar]
                                                   components:(NSCalendarUnitYear | NSCalendarUnitMonth)
                                                   fromDate:antiquityDate
                                                   toDate:todayDate
                                                   options:0];
                int year = (int)[ageComponents year];
                int monthNumber = (int)[ageComponents month];
                NSString *monthWord;
                if (monthNumber > 1) {
                    monthWord = @"meses";
                } else {
                    monthWord = @"mes";
                }
                NSString *antiquity = [NSString stringWithFormat:@"%d años %d %@", year, monthNumber, monthWord];
                [dict setObject:antiquity forKey:@"meses"];
            }
            
            if (![calculatorVO.imp_salariomensual isEqualToString:@""] || calculatorVO.imp_salariomensual != NULL || [calculatorVO.imp_salariomensual isEqualToString:@"nil"])  {
                NSString *valueText = [NSString stringWithFormat:@"$%@ MXN", [self stringDataValue:calculatorVO.imp_salariomensual sumON:NO]];
                [dict setObject:valueText forKey:@"base"];
            }
            
            if (dict.count > 0) {
                [arrayToShow addObject:dict];
            }
            
            [arrayToShow addObject:@"SPACE"];
            
            if (![calculatorVO.imp_aportemensual isEqualToString:@""] || calculatorVO.imp_aportemensual != NULL || [calculatorVO.imp_aportemensual isEqualToString:@"nil"]) {
                NSString *valueText = [self stringDataValue:calculatorVO.imp_aportemensual sumON:NO];
                [arrayToShow addObject:[NSString stringWithFormat:@"MENSUAL:$%@", valueText]];
            }
            
            [arrayToShow addObject:@"SPACE"];
            [arrayToShow addObject:@"MAINTITLE"];
            
            if ((![calculatorVO.imp_fondodeahorro isEqualToString:@""] || calculatorVO.imp_fondodeahorro != NULL || [calculatorVO.imp_fondodeahorro isEqualToString:@"nil"]) && ![calculatorVO.imp_fondodeahorro isEqualToString:@"0.0000"]) {
                NSString *valueText = [self stringDataValue:calculatorVO.imp_fondodeahorro sumON:TRUE];
                [arrayToShow addObject:@"TITLEFONDO"];
                [arrayToShow addObject:[NSString stringWithFormat:@"FONDO:$%@ MXN", valueText]];
            }
            
            [arrayToShow addObject:@"TITLECAJA"];
            NSMutableArray *checkValues = [[NSMutableArray alloc] init];
            if ((![calculatorVO.imp_aportacionesordinarias isEqualToString:@""] || calculatorVO.imp_aportacionesordinarias != NULL || [calculatorVO.imp_aportacionesordinarias isEqualToString:@"nil"]) && ![calculatorVO.imp_aportacionesordinarias isEqualToString:@"0.0000"]) {
                NSString *valueText = [self stringDataValue:calculatorVO.imp_aportacionesordinarias sumON:TRUE];
                [arrayToShow addObject:[NSString stringWithFormat:@"ORDINARIAS:$%@ MXN", valueText]];
                [checkValues addObject:[NSString stringWithFormat:@"%@", valueText]];
            }
            
            if ((![calculatorVO.imp_aportacionesadicionales isEqualToString:@""] || calculatorVO.imp_aportacionesadicionales != NULL || [calculatorVO.imp_aportacionesadicionales isEqualToString:@"nil"]) && ![calculatorVO.imp_aportacionesadicionales isEqualToString:@"0.0000"]) {
                NSString *valueText = [self stringDataValue:calculatorVO.imp_aportacionesadicionales sumON:TRUE];
                [arrayToShow addObject:[NSString stringWithFormat:@"ADICIONALES:$%@ MXN", valueText]];
                [checkValues addObject:[NSString stringWithFormat:@"%@", valueText]];
            }
            
            if ((![calculatorVO.imp_aer isEqualToString:@""] || calculatorVO.imp_aer != NULL || [calculatorVO.imp_aer isEqualToString:@"nil"]) && ![calculatorVO.imp_aer isEqualToString:@"0.0000"]) {
                tieneSaldoAER10 = YES;
                NSString *valueText = [self stringDataValue:calculatorVO.imp_aer sumON:TRUE];
                [arrayToShow addObject:[NSString stringWithFormat:@"AER:$%@ MXN", valueText]];
                [checkValues addObject:[NSString stringWithFormat:@"%@", valueText]];
            }
            
            if ((![calculatorVO.imp_aer60 isEqualToString:@""] || calculatorVO.imp_aer60 != NULL || [calculatorVO.imp_aer60 isEqualToString:@"nil"]) && ![calculatorVO.imp_aer60 isEqualToString:@"0.0000"]) {
                tieneSaldoAER60 = YES;
                NSString *valueText = [self stringDataValue:calculatorVO.imp_aer60 sumON:TRUE];
                [arrayToShow addObject:[NSString stringWithFormat:@"60AER:$%@ MXN", valueText]];
                [checkValues addObject:[NSString stringWithFormat:@"%@", valueText]];
            }
            
            if (checkValues.count == 0) {
                [arrayToShow removeObject:@"TITLECAJA"];
                if (![calculatorVO.imp_fondodeahorro isEqualToString:@""] || calculatorVO.imp_fondodeahorro != NULL || [calculatorVO.imp_fondodeahorro isEqualToString:@"nil"]) {
                    NSString *total = [NSString stringWithFormat:@"$%@", [self formatValue: _totalValue]];
                    [arrayToShow addObject:[NSString stringWithFormat:@"TOTAL:%@", total]];
                } else {
                    [arrayToShow removeObject:@"MAINTITLE"];
                }
            } else {
                NSString *total = [NSString stringWithFormat:@"$%@", [self formatValue: _totalValue]];
                [arrayToShow addObject:[NSString stringWithFormat:@"TOTAL:%@", total]];
            }
            
            [arrayToShow addObject:@"BUTTON"];
            [_stepOneTableView reloadData];
            
            dispatch_after(dispatch_time(DISPATCH_TIME_NOW, (int64_t)(1.0 * NSEC_PER_SEC)), dispatch_get_main_queue(), ^{
                [hud dismiss];
            });
        }
    } errorBlock:^(id error) {
        [hud dismiss];
        [self presentViewController:[Alerts showNewAlertWithTitle:@"Alerta" andMessage:@"Servicio no disponible en este momento, intente más tarde" titleButton:@"Aceptar" setAcceptBlock:^{
             [self.navigationController popViewControllerAnimated:YES];
        } btnCancel:NO andSetCancel:nil errorCode:0 whitFontSize:0] animated:YES completion:nil];
    }];
}

-(void)stepService {
    Colaborador *colaborador = [Colaborador sharedInstance];
    NSString *idUser = [NSString stringWithFormat:@"%d", colaborador.cliente];
    NSString *name = [NSString stringWithFormat:@"%@", colaborador.name];
    [CalculatorWSFacade stepService:idUser name:name step:1 successBlock:^(id data) {
        BaseWSResponseVO *responseData = [Parser tryParseData:[data objectForKey:@"meta"] toObjectOfClass:[BaseWSResponseVO class]];
        if([responseData.status isEqualToString:@"ERROR"]){
            // ERROR
           // //NSLog(@"Service error");
        }else{
           // //NSLog(@"Service success 1");
        }
    } errorBlock:^(id error) {
        [hud dismiss];
    }];
}

-(NSString*)stringDataValue:(NSString*)string sumON:(BOOL)sumON {
    NSDecimalNumber *decimalNumber = [NSDecimalNumber decimalNumberWithString:string];
    NSInteger value = 0;
    if (decimalNumber != [NSDecimalNumber notANumber]) {
        value = [decimalNumber integerValue];
    }
    
    if (sumON == TRUE) {
        _totalValue = _totalValue + value;
    }

    return [self formatValue:value];
}

- (NSString*)formatValue:(NSInteger)intValue {
    NSNumberFormatter *formatter = [[NSNumberFormatter alloc] init];
    [formatter setNumberStyle:NSNumberFormatterDecimalStyle];
    [formatter setMaximumFractionDigits:12];
    NSString *totalValue = [NSString stringWithFormat:@"%ld", (long)intValue];
    NSNumber *number = [formatter numberFromString:totalValue];
    return [formatter stringFromNumber:number];
}

- (void)connected {
    //SE REVISA CONEXION A INTERNET
    Reachability *reach = [Reachability reachabilityForInternetConnection];
    
    if ([reach currentReachabilityStatus]) {
        [self callService];
    } else {
        [hud dismiss];
        [self presentViewController:[Alerts showNewAlertWithTitle:@"Atención" andMessage:@"Error, por favor verifica tu conexión a internet" titleButton:@"Aceptar" setAcceptBlock:^{
             [self.navigationController popViewControllerAnimated:YES];
        } btnCancel:NO andSetCancel:nil errorCode:0 whitFontSize:0] animated:YES completion:nil];
    }
}

@end
