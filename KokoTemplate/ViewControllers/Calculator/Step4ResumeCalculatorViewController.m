//
//  Step4ResumeCalculatorViewController.m
//  KokoTemplate
//
//  Created by Sergio on 13/02/23.
//  Copyright © 2023 Kokonut. All rights reserved.
//

#import "Step4ResumeCalculatorViewController.h"
#import "CalculatorDataShowTableViewCell.h"
#import "CalculatorTitleTableViewCell.h"
#import "ResultImageTableViewCell.h"
#import "CalculatorDataTableViewCell.h"
#import "CalculatorDataDetailTableViewCell.h"
#import "MessagePercentageTableViewCell.h"
#import "spaceCalculatorTableViewCell.h"
#import "TitleDateCalculatorTableViewCell.h"
#import "CalculatorWSFacade.h"
#import "CalculatorVO.h"
#import "Colaborador.h"
 
#pragma mark - Cell Reuse Identifiers
static NSString * const kInfoDateCalculatorCell = @"InfoDateCalculatorCell";
static NSString * const kCalculatorDataShowCell = @"CalculatorDataShowCell";
static NSString * const kCalculatorMonthCell = @"CalculatorMonthCell";
static NSString * const kCalculatorTitleCell = @"CalculatorTitleCell";
static NSString * const kCalculatorDataCell = @"CalculatorDataCell";
static NSString * const kCalculatorDataDetailCell = @"CalculatorDataDetailCell";
static NSString * const kTotalAmountCell = @"TotalAmountCell";
static NSString * const kMessagePercentageCell = @"MessagePercentageCell";
static NSString * const kOptionsMessageCell = @"OptionsMessageCell";
static NSString * const kContinueButtonCell = @"ContinueButtonCell";
static NSString * const kSpaceCalculatorCell = @"SpaceCalculatorCell";

#pragma mark - Constants
static NSString * const kDate = @"DATE";
static NSString * const kSpace = @"SPACE";
static NSString * const kMainTitle = @"MAINTITLE";
static NSString * const kEmployeeSavingsTitle = @"TITLECAJA"; // Caja de ahorro
static NSString * const kEmployerSavingsTitle = @"TITLEFONDO"; // Fondo de ahorro
static NSString * const kBenefitsTitle = @"TITLEBENEFITS";
static NSString * const kTotal = @"TOTAL:";
static NSString * const kTotalPerMonth = @"TOTALMONTH:";
static NSString * const kRateOnCheck = @"rateOnCheck";
static NSString * const kFirstOption = @"FIRST_OPTION";
static NSString * const kSecondOption = @"SECOND_OPTION";
static NSString * const kButton = @"BUTTON";
static NSString * const kFondo = @"FONDO:";
static NSString * const kOrdinarias = @"ORDINARIAS:";
static NSString * const kAdicionales = @"ADICIONALES:";
static NSString * const kAER = @"AER:";
static NSString * const k60AER = @"60AER:";
static NSString * const kPensiones = @"PENSIONES:";

#pragma mark - Date formats
static NSString * const yyyyMMddHHmmss = @"yyyy/MM/dd HH:mm:ss";


@interface Step4ResumeCalculatorViewController () {
    NSMutableArray *arrayToShow;
    YBHud *hud;
}
@property (weak, nonatomic) IBOutlet UIView *headerView;
@property (weak, nonatomic) IBOutlet UITableView *setp4TableView;
@property (nonatomic) BOOL checkOn;
@property (nonatomic) BOOL checkKBOn;
@property (weak, nonatomic) IBOutlet UIView *contactView;
@property (strong, nonatomic) CalculatorVO *currentVO;
@property (nonatomic, assign) NSInteger totalValue;
@end

@implementation Step4ResumeCalculatorViewController

- (void)viewDidLoad {
    [super viewDidLoad];
    _currentVO = [[CalculatorVO alloc] init];
        hud = [[YBHud alloc] initWithHudType:DGActivityIndicatorAnimationTypeBallBeat andText:@"Cargando"];
        [hud showInView:self.view animated:YES];
    [self stepService];
    arrayToShow = [[NSMutableArray alloc] init];
    _setp4TableView.delegate = self;
    _setp4TableView.dataSource = self;
    [_setp4TableView registerNib:[UINib nibWithNibName:@"TitleDateCalculatorTableViewCell" bundle:[NSBundle mainBundle]] forCellReuseIdentifier:kInfoDateCalculatorCell];
    [_setp4TableView registerNib:[UINib nibWithNibName:@"CalculatorDataShowTableViewCell" bundle:[NSBundle mainBundle]] forCellReuseIdentifier:kCalculatorDataShowCell];
    [_setp4TableView registerNib:[UINib nibWithNibName:@"CalculatorDataShowMonthTableViewCell" bundle:[NSBundle mainBundle]] forCellReuseIdentifier:kCalculatorMonthCell];
    [_setp4TableView registerNib:[UINib nibWithNibName:@"CalculatorTitleTableViewCell" bundle:[NSBundle mainBundle]] forCellReuseIdentifier:kCalculatorTitleCell];
    [_setp4TableView registerNib:[UINib nibWithNibName:@"CalculatorDataTableViewCell" bundle:[NSBundle mainBundle]] forCellReuseIdentifier:kCalculatorDataCell];
    [_setp4TableView registerNib:[UINib nibWithNibName:@"CalculatorDataDetailTableViewCell" bundle:[NSBundle mainBundle]] forCellReuseIdentifier:kCalculatorDataDetailCell];
    [_setp4TableView registerNib:[UINib nibWithNibName:@"ResultImageTableViewCell" bundle:[NSBundle mainBundle]] forCellReuseIdentifier:kTotalAmountCell];
    [_setp4TableView registerNib:[UINib nibWithNibName:@"MessagePercentageTableViewCell" bundle:[NSBundle mainBundle]] forCellReuseIdentifier:kMessagePercentageCell];
    [_setp4TableView registerNib:[UINib nibWithNibName:@"OptionsMessageTableViewCell" bundle:[NSBundle mainBundle]] forCellReuseIdentifier:kOptionsMessageCell];
    [_setp4TableView registerNib:[UINib nibWithNibName:@"ContinueButtonTableViewCell" bundle:[NSBundle mainBundle]] forCellReuseIdentifier:kContinueButtonCell];
    [_setp4TableView registerNib:[UINib nibWithNibName:@"spaceCalculatorTableViewCell" bundle:[NSBundle mainBundle]] forCellReuseIdentifier:kSpaceCalculatorCell];
    _setp4TableView.tableFooterView = [[UIView alloc] init];
    _setp4TableView.bounces = YES;
    [self connected];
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

#pragma mark - IBAction

- (IBAction)finishAction:(id)sender {
    
}

-(void)openRateModal {
    RateCalculatorViewController *navigation = [[RateCalculatorViewController alloc]initWithNibName:@"RateCalculatorViewController" bundle:[NSBundle mainBundle]];
    navigation.modalPresentationStyle = UIModalPresentationFullScreen;
    navigation.modalPresentationStyle = UIModalPresentationCustom;
    navigation.delegate = self;
    [self presentViewController:navigation animated:YES completion:nil];
}

- (IBAction)backAction:(id)sender {
    [self.navigationController popViewControllerAnimated:YES];
}

- (void)goNavigation:(int)value {
    if (value == 0) {
        [self.navigationController popViewControllerAnimated:YES];
    } else {
        SWRevealViewController *revealController = [self revealViewController];
        UINavigationController *navigationViewController = nil;
        LoansSavingFoundViewController *fond = [[LoansSavingFoundViewController alloc]initWithNibName:@"LoansSavingFoundViewController" bundle:[NSBundle mainBundle]];
        fond.fromCalculator = YES;
        navigationViewController = [[UINavigationController alloc]initWithRootViewController:fond];
        [navigationViewController setNavigationBarHidden:YES];
        [revealController pushFrontViewController:navigationViewController animated:YES];
    }
}
//Boton
- (void)goNavigation {
    NSString *checkDateStatus = [NSString stringWithFormat:@"%@", [[NSUserDefaults standardUserDefaults] stringForKey:kRateOnCheck]];
    if ([checkDateStatus isEqualToString:@"NO"] || [checkDateStatus isEqualToString:@""] || [checkDateStatus containsString:@"(null)"]) {
        [self openRateModal];
    } else {
        NSArray *array = [checkDateStatus componentsSeparatedByString:@"&"];
        NSString *getCheckDateString = [NSString stringWithFormat:@"%@", array[2]];
        NSDateFormatter *formatter = [[NSDateFormatter alloc] init];
        [formatter setTimeZone:[NSTimeZone systemTimeZone]];
        [formatter setDateFormat:yyyyMMddHHmmss];
        NSDate *date = [NSDate date];
        NSCalendar *calendar = [NSCalendar currentCalendar];
        NSDateComponents *dateComp = [NSDateComponents new];
        [dateComp setMonth:1];
        NSDateFormatter* formatterUtc = [[NSDateFormatter alloc] init];
        [formatterUtc setDateFormat:yyyyMMddHHmmss];
        [formatterUtc setTimeZone:[NSTimeZone timeZoneForSecondsFromGMT:0]];
        NSDate *dateFromCheckString = [formatterUtc dateFromString:getCheckDateString];
        NSDate *dateAfterOneMonth = [calendar dateByAddingComponents:dateComp toDate:dateFromCheckString options:0];
        NSString *actualDateString = [formatter stringFromDate:date];
        NSDate *actualDate = [formatterUtc dateFromString:actualDateString];
        if (([dateAfterOneMonth compare:actualDate] == NSOrderedDescending)) {
            DashboardViewController *mainSlides = [[DashboardViewController alloc] initWithNibName:@"DashboardViewController" bundle:[NSBundle mainBundle]];
            [self.navigationController.view.layer addAnimation:[Animations CATransitionFade] forKey:kCATransition];
            [self.navigationController pushViewController:mainSlides animated:NO];
        } else {
            [self openRateModal];
            
        }
    }
}

- (void)closeModal:(BOOL)value {
    [self dismissViewControllerAnimated:YES completion:nil];
    if (value == YES) {
        NSString* mail = [NSString stringWithFormat:@"%@", [SimplePersistance GetUserInfo].email];
        NSDate *petitionDate = [NSDate date];
        NSDateFormatter *formatter = [[NSDateFormatter alloc] init];
        [formatter setDateFormat:yyyyMMddHHmmss];
        [formatter setTimeZone:[NSTimeZone systemTimeZone]];
        NSString *dateString = [formatter stringFromDate:petitionDate];
        [[NSUserDefaults standardUserDefaults] setObject:[NSString stringWithFormat:@"YES&%@&%@", mail, dateString] forKey:kRateOnCheck];
    } else {
        [[NSUserDefaults standardUserDefaults] setObject:[NSString stringWithFormat:@"NO"] forKey:kRateOnCheck];
    }
    
    [[NSUserDefaults standardUserDefaults] synchronize];
    DashboardViewController *mainSlides = [[DashboardViewController alloc] initWithNibName:@"DashboardViewController" bundle:[NSBundle mainBundle]];
    [self.navigationController.view.layer addAnimation:[Animations CATransitionFade] forKey:kCATransition];
    [self.navigationController pushViewController:mainSlides animated:NO];
}

#pragma mark - UITableViewDelegate
//DELEGADOS DE TABLEVIEW

- (NSInteger) tableView:(UITableView *)tableView numberOfRowsInSection:(NSInteger)section{
    return  1;
}

- (NSInteger)numberOfSectionsInTableView:(UITableView *)tableView {
    // Return the number of sections.
    return arrayToShow.count;
}

-(CGFloat)tableView:(UITableView *)tableView heightForRowAtIndexPath:(NSIndexPath *)indexPath {
    NSString *checkSection = [NSString stringWithFormat:@"%@", arrayToShow[indexPath.section]];
    if ([checkSection containsString:kDate]) {
        return 96;
    } else if ([checkSection containsString:kSpace]) {
        return 16;
    } else if ([checkSection containsString:kMainTitle]) {
        return 63;
    } else if ([checkSection containsString:kEmployeeSavingsTitle] || [checkSection containsString:kEmployerSavingsTitle] || ([checkSection containsString:kBenefitsTitle])) {
        if (_checkOn != YES) {
            return 0;
        } else {
            if ([checkSection containsString:kBenefitsTitle]) {
                return 78;
            } else {
                return 97;
            }
        }
    }  else if ([checkSection containsString:kTotal]) {
        return 225;
    } else if ([checkSection containsString:kTotalPerMonth]) {
        if ([_currentVO.prcIMSS isEqualToString:@"0.0%"] || [_currentVO.prcRetiro isEqualToString:@"0.0%"]){
            return 206;
        } else {
            return 372;
        }
    } else if ([checkSection containsString:kFirstOption] || [checkSection containsString:kSecondOption]) {
        return 183;
    } else if ([checkSection containsString:kButton]) {
        return 100;
    } else if ([checkSection containsString:kFondo] || [checkSection containsString:kOrdinarias] || [checkSection containsString:kAdicionales] || [checkSection containsString:kAER] || [checkSection containsString:k60AER] || [checkSection containsString:kPensiones]) {
        if (_checkOn != YES) {
            return 0;
        } else {
            return 56;
        }
    } else {
        return 157;
    }
}

//-(UIView*)tableView:(UITableView *)tableView viewForHeaderInSection:(NSInteger)section {
//    if ((section == 0) || (section == 1)) {
//        UIView *viewHeader = [[UIView alloc]initWithFrame:CGRectMake(0, 0, 1, 1.0)];
//        viewHeader.backgroundColor = [UIColor clearColor];
//        return viewHeader;
//    } else {
//        return nil;
//    }
//}

- (UITableViewCell *)tableView:(UITableView *)tableView cellForRowAtIndexPath:(NSIndexPath *)indexPath {
    NSString *checkSection = [NSString stringWithFormat:@"%@", arrayToShow[indexPath.section]];
    static NSString *cellIDentifier = @"";
    if ([checkSection containsString:kDate]) {
        cellIDentifier = kInfoDateCalculatorCell;
        TitleDateCalculatorTableViewCell *cell = [tableView dequeueReusableCellWithIdentifier:cellIDentifier];
        if(!cell)
        {
            cell = [[TitleDateCalculatorTableViewCell alloc]initWithStyle:UITableViewCellStyleDefault reuseIdentifier:cellIDentifier];
            
        }
        cell.stepImage.image = [UIImage imageNamed:@"Group 688015"];
        cell.titleStepLabel.text = @"¡Tu cálculo está listo!";
        [cell.dateStepLabel setHidden:YES];
        cell.selectionStyle = UITableViewCellSelectionStyleNone;
        return cell;
        
    } else if ([checkSection containsString:kSpace]) {
        cellIDentifier = kSpaceCalculatorCell;
        spaceCalculatorTableViewCell *cell = [tableView dequeueReusableCellWithIdentifier:cellIDentifier];
        if(!cell)
        {
            cell = [[spaceCalculatorTableViewCell alloc]initWithStyle:UITableViewCellStyleDefault reuseIdentifier:cellIDentifier];
            
        }
        cell.selectionStyle = UITableViewCellSelectionStyleNone;
        return cell;
    } else if ([checkSection containsString:kMainTitle]) {
        cellIDentifier = kCalculatorTitleCell;
        CalculatorTitleTableViewCell *cell = [tableView dequeueReusableCellWithIdentifier:cellIDentifier];
        if(!cell)
        {
            cell = [[CalculatorTitleTableViewCell alloc]initWithStyle:UITableViewCellStyleDefault reuseIdentifier:cellIDentifier];
            
        }
        cell.calculatorTitleLabel.text = @"Tus ahorros acumulados son:";
        cell.selectionStyle = UITableViewCellSelectionStyleNone;
        return cell;
    } else if ([checkSection containsString:kEmployeeSavingsTitle] || [checkSection containsString:kEmployerSavingsTitle] || [checkSection containsString:kBenefitsTitle]) {
        cellIDentifier = kCalculatorDataCell;
        CalculatorDataTableViewCell *cell = [tableView dequeueReusableCellWithIdentifier:cellIDentifier];
        if(!cell)
        {
            cell = [[CalculatorDataTableViewCell alloc]initWithStyle:UITableViewCellStyleDefault reuseIdentifier:cellIDentifier];
            
        }
        cell.showOn = YES;
        [cell.capitalLabel setHidden:NO];
        [cell.capitalAmmountLabel setHidden:NO];
        if ([checkSection containsString:kEmployeeSavingsTitle]) {
            cell.titleData.text = @"Caja de ahorro";
            [cell.interestLabel setHidden:NO];
            [cell.interestAmmountLabel setHidden:NO];
            cell.capitalAmmountLabel.text = [NSString stringWithFormat:@"$%@ MXN", [self stringDataValue:_currentVO.cajaAhorroCapital sumON:NO]];
            cell.interestAmmountLabel.text = [NSString stringWithFormat:@"$%@ MXN", [self stringDataValue:_currentVO.cajaAhorroInteres sumON:NO]];
            cell.option = 1;
            [cell showConcepts:0];
        } else if ([checkSection containsString:kBenefitsTitle]) {
            cell.titleData.text = @"Beneficio al retiro";
            [cell.interestLabel setHidden:YES];
            [cell.interestAmmountLabel setHidden:YES];
            cell.capitalAmmountLabel.text = [NSString stringWithFormat:@"$%@ MXN", [self stringDataValue:_currentVO.pension3Meses sumON:NO]];
            cell.option = 6;
            [cell showConcepts:1];
        } else {
            cell.titleData.text = @"Fondo de ahorro";
            [cell.interestLabel setHidden:NO];
            [cell.interestAmmountLabel setHidden:NO];
            cell.capitalAmmountLabel.text = [NSString stringWithFormat:@"$%@ MXN", [self stringDataValue:_currentVO.fondoAhorroCapital sumON:NO]];
            cell.interestAmmountLabel.text = [NSString stringWithFormat:@"$%@ MXN", [self stringDataValue:_currentVO.fondoAhorroInteres sumON:NO]];
            cell.option = 2;
            [cell showConcepts:0];
        }
        [cell mainVC:self];
        
        cell.selectionStyle = UITableViewCellSelectionStyleNone;
        
        return cell;
    } else if ([checkSection containsString:kTotal]) {
        cellIDentifier = kTotalAmountCell;
        ResultImageTableViewCell *cell = [tableView dequeueReusableCellWithIdentifier:cellIDentifier];
        if(!cell)
        {
            cell = [[ResultImageTableViewCell alloc]initWithStyle:UITableViewCellStyleDefault reuseIdentifier:cellIDentifier];
            
        }
        [cell.messageLabel setHidden:NO];
        [cell.imageOne setHidden:YES];
        [cell.imageTwo setHidden:NO];
        cell.totalValueLabel.text = [NSString stringWithFormat:@"%@", checkSection];
        cell.totalValueLabel.text = [cell.totalValueLabel.text stringByReplacingOccurrencesOfString:kTotal withString:@""];
        return cell;
    } else if ([checkSection containsString:kTotalPerMonth]) {
        cellIDentifier = kMessagePercentageCell;
        MessagePercentageTableViewCell *cell = [tableView dequeueReusableCellWithIdentifier:cellIDentifier];
        if(!cell)
        {
            cell = [[MessagePercentageTableViewCell alloc]initWithStyle:UITableViewCellStyleDefault reuseIdentifier:cellIDentifier];
            
        }
        NSString *percentageText = checkSection;
        percentageText = [percentageText stringByReplacingOccurrencesOfString:kTotalPerMonth withString:@""];
        NSArray *array = [percentageText componentsSeparatedByString:@"/"];
        NSString *first = array[0];
        first = [first stringByReplacingOccurrencesOfString:@"/" withString:@""];
        NSArray *arrayFirst = [first componentsSeparatedByString:@"."];
        cell.firstPercentageLabel.text = [NSString stringWithFormat:@"%@%%", arrayFirst[0]];
        cell.firstPercentageLabel.text = [cell.firstPercentageLabel.text stringByReplacingOccurrencesOfString:@"." withString:@""];
        NSString *second = array[1];
        second = [second stringByReplacingOccurrencesOfString:@"/" withString:@""];
        NSArray *arraySecond = [second componentsSeparatedByString:@"."];
        cell.secondPercentajeLabel.text = [NSString stringWithFormat:@"%@%%", arraySecond[0]];
        cell.secondPercentajeLabel.text = [cell.secondPercentajeLabel.text stringByReplacingOccurrencesOfString:@"." withString:@""];
        if ([_currentVO.prcIMSS isEqualToString:@"0.0%"]) {
            cell.heightSecondViewConstraint.constant = 0;
            [cell.secondContentView setHidden:YES];
        } else if ([_currentVO.prcRetiro isEqualToString:@"0.0%"]) {
            cell.heightFirstViewConstraint.constant = 0;
            [cell.firstContentView setHidden:YES];
        }
        cell.selectionStyle = UITableViewCellSelectionStyleNone;
        return cell;
    } else if ([checkSection containsString:kFirstOption] || [checkSection containsString:kSecondOption] ) {
        cellIDentifier = kOptionsMessageCell;
        OptionsMessageTableViewCell *cell = [tableView dequeueReusableCellWithIdentifier:cellIDentifier];
        if(!cell)
        {
            cell = [[OptionsMessageTableViewCell alloc]initWithStyle:UITableViewCellStyleDefault reuseIdentifier:cellIDentifier];
            
        }
        UIFont *newFont = [UIFont fontWithName:@"Circular-Book" size:16.0];
        NSMutableParagraphStyle *paragraphStyle = [[NSMutableParagraphStyle alloc]init] ;
        [paragraphStyle setAlignment:NSTextAlignmentCenter];
        if ([checkSection containsString:kFirstOption]) {
            cell.sendButton.tag = 0;
            cell.titleLabel.text = @"¿Quieres incrementar tu ingreso al retiro?";
            cell.imageContent.image = [UIImage imageNamed:@"Group 69304"];
            cell.messageContent.text = @"¡Puedes hacer ahorro adicional! Ve cuanto aumenta tu ingreso.";
            
            //            [aStr.mutableString setString:@"Recalcular"];
            NSMutableAttributedString *titleString = [[NSMutableAttributedString alloc] initWithString:@"Recalcular"];
            [titleString addAttribute:NSUnderlineStyleAttributeName value:[NSNumber numberWithInteger:NSUnderlineStyleSingle] range:NSMakeRange(0, [titleString length])];
            [titleString addAttribute:NSFontAttributeName value:newFont range:NSMakeRange(0, [titleString length])];
            [titleString addAttribute:NSForegroundColorAttributeName value:[UIColor colorNamed:@"Text_Highlights"] range:NSMakeRange(0, titleString.length)];
            [titleString addAttribute:NSParagraphStyleAttributeName value:paragraphStyle range:NSMakeRange(0, titleString.length)];
            [cell.sendButton setAttributedTitle:titleString forState:UIControlStateNormal];
        } else {
            cell.sendButton.tag = 1;
            cell.titleLabel.text = @"¿Quieres empezar a ahorrar?";
            cell.imageContent.image = [UIImage imageNamed:@"Group 69298"];
            cell.messageContent.text = @"Recuerda que cuanto antes lo hagas, tu ahorro crecerá más.";
            //            [aStr.mutableString setString:@"Cambiar cuota de ahorro"];
            NSMutableAttributedString *titleString = [[NSMutableAttributedString alloc] initWithString:@"Cambiar cuota de ahorro"];
            [titleString addAttribute:NSUnderlineStyleAttributeName value:[NSNumber numberWithInteger:NSUnderlineStyleSingle] range:NSMakeRange(0, [titleString length])];
            [titleString addAttribute:NSFontAttributeName value:newFont range:NSMakeRange(0, [titleString length])];
            [titleString addAttribute:NSForegroundColorAttributeName value:[UIColor colorNamed:@"Text_Highlights"] range:NSMakeRange(0, titleString.length)];
            [titleString addAttribute:NSParagraphStyleAttributeName value:paragraphStyle range:NSMakeRange(0, titleString.length)];
            [cell.sendButton setAttributedTitle:titleString forState:UIControlStateNormal];
        }
        cell.delegate = self;
        cell.selectionStyle = UITableViewCellSelectionStyleNone;
        return cell;
    } else if ([checkSection containsString:kButton]) {
        cellIDentifier = kContinueButtonCell;
        ContinueButtonTableViewCell *cell = [tableView dequeueReusableCellWithIdentifier:cellIDentifier];
        if(!cell)
        {
            cell = [[ContinueButtonTableViewCell alloc]initWithStyle:UITableViewCellStyleDefault reuseIdentifier:cellIDentifier];
            
        }
        cell.delegate = self;
        [cell.continueButton setTitle:@"Finalizar" forState:UIControlStateNormal];
        cell.selectionStyle = UITableViewCellSelectionStyleNone;
        return cell;
    } else if ([checkSection containsString:kFondo] || [checkSection containsString:kOrdinarias] || [checkSection containsString:kAdicionales] || [checkSection containsString:kAER] || [checkSection containsString:k60AER] || [checkSection containsString:kPensiones]) {
        cellIDentifier = kCalculatorDataDetailCell;
        CalculatorDataDetailTableViewCell *cell = [tableView dequeueReusableCellWithIdentifier:cellIDentifier];
        if(!cell)
        {
            cell = [[CalculatorDataDetailTableViewCell alloc]initWithStyle:UITableViewCellStyleDefault reuseIdentifier:cellIDentifier];
            
        }
        [cell mainVC:self];
        if ([checkSection containsString:kOrdinarias]) {
            [cell.toolTipButton setHidden:YES];
            [cell.toolTipButton setUserInteractionEnabled:NO];
            cell.titleLabel.text = @"Aportaciones ordinarias";
            [cell.lineBackGroundView setBackgroundColor:[UIColor whiteColor]];
            cell.ammountLabel.text = checkSection;
            cell.ammountLabel.text = [cell.ammountLabel.text stringByReplacingOccurrencesOfString:kOrdinarias withString:@""];
        } else if ([checkSection containsString:kAdicionales]) {
            [cell.toolTipButton setHidden:YES];
            [cell.toolTipButton setUserInteractionEnabled:NO];
            cell.titleLabel.text = @"Aportaciones adicionales";
            [cell.lineBackGroundView setBackgroundColor:[UIColor whiteColor]];
            cell.ammountLabel.text = checkSection;
            cell.ammountLabel.text = [cell.ammountLabel.text stringByReplacingOccurrencesOfString:kAdicionales withString:@""];
        } else if ([checkSection containsString:k60AER]) {
            [cell.toolTipButton setHidden:NO];
            [cell.toolTipButton setUserInteractionEnabled:YES];
            cell.titleLabel.text = @"AER 60";
            [cell.lineBackGroundView setBackgroundColor:[UIColor colorWithRed:219.0f / 255.0f green:219.0f / 255.0f blue:219.0f / 255.0f alpha:1.0f]];
            cell.ammountLabel.text = checkSection;
            cell.ammountLabel.text = [cell.ammountLabel.text stringByReplacingOccurrencesOfString:k60AER withString:@""];
            cell.option = 3;
        } else if ([checkSection containsString:kAER]) {
            [cell.toolTipButton setHidden:NO];
            [cell.toolTipButton setUserInteractionEnabled:YES];
            cell.titleLabel.text = @"AER";
            [cell.lineBackGroundView setBackgroundColor:[UIColor whiteColor]];
            cell.option = 2;
            cell.ammountLabel.text = checkSection;
            cell.ammountLabel.text = [cell.ammountLabel.text stringByReplacingOccurrencesOfString:kAER withString:@""];
        } else if ([checkSection containsString:kPensiones]) {
            [cell.toolTipButton setHidden:YES];
            [cell.toolTipButton setUserInteractionEnabled:NO];
            cell.titleLabel.text = @"Beneficio al retiro";
            cell.ammountLabel.text = checkSection;
            cell.ammountLabel.text = [cell.ammountLabel.text stringByReplacingOccurrencesOfString:kPensiones withString:@""];
            cell.option = 3;
            [cell.lineBackGroundView setBackgroundColor:[UIColor colorWithRed:219.0f / 255.0f green:219.0f / 255.0f blue:219.0f / 255.0f alpha:1.0f]];
        } else {
            [cell.toolTipButton setHidden:YES];
            [cell.toolTipButton setUserInteractionEnabled:NO];
            cell.titleLabel.text = @"Fondo de ahorro";
            cell.ammountLabel.text = checkSection;
            cell.ammountLabel.text = [cell.ammountLabel.text stringByReplacingOccurrencesOfString:kFondo withString:@""];
            [cell.lineBackGroundView setBackgroundColor:[UIColor colorWithRed:219.0f / 255.0f green:219.0f / 255.0f blue:219.0f / 255.0f alpha:1.0f]];
        }
        cell.selectionStyle = UITableViewCellSelectionStyleNone;
        cell.clipsToBounds = YES;
        return cell;
    } else {
        cellIDentifier = kCalculatorDataShowCell;
        CalculatorDataShowTableViewCell *cell = [tableView dequeueReusableCellWithIdentifier:cellIDentifier];
        if(!cell)
        {
            cell = [[CalculatorDataShowTableViewCell alloc]initWithStyle:UITableViewCellStyleDefault reuseIdentifier:cellIDentifier];
            
        }
        cell.baseSalaryTitle.text = @"Semanas cotizadas IMSS:";
        cell.ageLabel.text = _currentVO.edadRetiro;
        cell.antiquityLabel.text = _currentVO.antiguedadRetiro;
        cell.baseSalariLabel.text = _currentVO.semanasCotizadasString;
        cell.selectionStyle = UITableViewCellSelectionStyleNone;
        return cell;
    }
}

- (void)tableView:(UITableView *)tableView didSelectRowAtIndexPath:(NSIndexPath *)indexPath {
    NSString *checkSection = [NSString stringWithFormat:@"%@", arrayToShow[indexPath.section]];
    if ([checkSection containsString:kMainTitle]) {
        _checkKBOn = NO;
        CalculatorTitleTableViewCell *cell = (CalculatorTitleTableViewCell *)[_setp4TableView cellForRowAtIndexPath: indexPath];
        [_setp4TableView beginUpdates];
        if (_checkOn != YES) {
            cell.arrowImage.image = [UIImage imageNamed:@"icnArrowUp"];
            _checkOn = YES;
//            _ammountSpace = 300;
            [self viewDidLayoutSubviews];
        } else {
            cell.arrowImage.image = [UIImage imageNamed:@"icnArrowDown"];
            _checkOn = NO;
//            _ammountSpace = -300;
            [self viewDidLayoutSubviews];
        }
        [_setp4TableView endUpdates];
    }
}

-(void)stepService {
    Colaborador *colaborador = [Colaborador sharedInstance];
    NSString *idUser = [NSString stringWithFormat:@"%d", colaborador.cliente];
    NSString *name = [NSString stringWithFormat:@"%@", colaborador.name];
    [CalculatorWSFacade stepService:idUser name:name step:4 successBlock:^(id data) {
        BaseWSResponseVO *responseData = [Parser tryParseData:[data objectForKey:@"meta"] toObjectOfClass:[BaseWSResponseVO class]];
        if([responseData.status isEqualToString:@"ERROR"]){
            // ERROR
            ////NSLog(@"Service error");
        }else{
            ////NSLog(@"Service success 4");
        }
    } errorBlock:^(id error) {
        [self->hud dismiss];
        // ERROR
        ////NSLog(@"Service error");
    }];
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

-(void)callService {
    [CalculatorWSFacade finalCalculationService:[NSString stringWithFormat:@"%@", _infoVO.imp_salariomensual] birth:[NSString stringWithFormat:@"%@", _infoVO.FechaNacimiento] antiquity:[NSString stringWithFormat:@"%@", _infoVO.Antiguedad] savings:[NSString stringWithFormat:@"%@", _infoVO.imp_fondodeahorro] ordinary:[NSString stringWithFormat:@"%@", _infoVO.imp_aportacionesordinarias] voluntary:[NSString stringWithFormat:@"%@", _infoVO.imp_aportacionesadicionales] aer:[NSString stringWithFormat:@"%@", _infoVO.imp_aer] aer60:[NSString stringWithFormat:@"%@", _infoVO.imp_aer60]  months:[NSString stringWithFormat:@"%f", _infoVO.MesesAcumulables] age:_ageValue isDirector:_infoVO.TipoNomina percentageSaving:_percentage infonavitSaving:[NSString stringWithFormat:@"%@", _infoVO.saldoInfonavit] monthSalary:[NSString stringWithFormat:@"%f", _infoVO.SalarioBase] weeks:[NSString stringWithFormat:@"%@", _infoVO.semanasCotizadas] aforeSaving:[NSString stringWithFormat:@"%@", _infoVO.saldoAfore] aforeVoluntary:[NSString stringWithFormat:@"%@", _infoVO.saldoAhorro] successBlock:^(id data) {
        BaseWSResponseVO *responseData = [Parser tryParseData:[data objectForKey:@"meta"] toObjectOfClass:[BaseWSResponseVO class]];
        if([responseData.status isEqualToString:@"ERROR"]){
            // ERROR
            NSMutableArray *result = [[data objectForKey:@"data"] objectForKey:@"response"];
            NSString *errorCode = [NSString stringWithFormat:@"%@", [result valueForKey:@"errorCode"]];
            [self->hud dismiss];
            [self presentViewController:[Alerts showNewAlertWithTitle:@"Alerta" andMessage:@"Servicio no disponible en este momento, intente más tarde" titleButton:@"Aceptar" setAcceptBlock:^{
                if ([errorCode isEqualToString:@"-6"]) {
                    LogOutHelper *navigation = [[LogOutHelper alloc] init];
                    [navigation logOutNavigation:self.navigationController];
                } else {
                    [self.navigationController popViewControllerAnimated:YES];
                }
            } btnCancel:NO andSetCancel:nil errorCode:errorCode whitFontSize:0] animated:YES completion:nil];
        }else{
            [self->arrayToShow addObject:kDate];
            CalculatorVO *calculatorVO = [[CalculatorVO alloc] init];
            NSMutableArray *result = [[data objectForKey:@"data"] objectForKey:@"response"];
            calculatorVO = [Parser tryParseData:result toObjectOfClass:[calculatorVO class]];
            calculatorVO.semanasCotizadasString = [[[data objectForKey:@"data"] objectForKey:@"response"] objectForKey:@"semanasCotizadas"];
            [self->arrayToShow addObject:self->_arrayData[1]];
            [self->arrayToShow addObject:kSpace];
            [self->arrayToShow addObject:kMainTitle];
            self->_currentVO = calculatorVO;
            
            if ((![calculatorVO.fondoAhorro isEqualToString:@""] || calculatorVO.fondoAhorro != NULL || [calculatorVO.fondoAhorro isEqualToString:@"nil"]) && ![calculatorVO.fondoAhorro isEqualToString:@"0.0"]) {
                NSString *valueText = [self stringDataValue:calculatorVO.fondoAhorro sumON:TRUE];
                [self->arrayToShow addObject:kEmployerSavingsTitle];
                [self->arrayToShow addObject:[NSString stringWithFormat:@"%@$%@ MXN", kFondo, valueText]];
            }
            
            [self->arrayToShow addObject:kEmployeeSavingsTitle];
            NSMutableArray *checkValues = [[NSMutableArray alloc] init];
            if ((![calculatorVO.aportacionOrdinaria isEqualToString:@""] || calculatorVO.aportacionOrdinaria != NULL || [calculatorVO.aportacionOrdinaria isEqualToString:@"nil"]) && ![calculatorVO.aportacionOrdinaria isEqualToString:@"0.0"]) {
                NSString *valueText = [self stringDataValue:calculatorVO.aportacionOrdinaria sumON:TRUE];
                [self->arrayToShow addObject:[NSString stringWithFormat:@"%@$%@ MXN", kOrdinarias, valueText]];
                [checkValues addObject:[NSString stringWithFormat:@"%@", valueText]];
            }
            
            if ((![calculatorVO.aportacionVoluntaria isEqualToString:@""] || calculatorVO.aportacionVoluntaria != NULL || [calculatorVO.aportacionVoluntaria isEqualToString:@"nil"]) && ![calculatorVO.aportacionVoluntaria isEqualToString:@"0.0"]) {
                NSString *valueText = [self stringDataValue:calculatorVO.aportacionVoluntaria sumON:TRUE];
                [self->arrayToShow addObject:[NSString stringWithFormat:@"%@$%@ MXN", kAdicionales, valueText]];
                [checkValues addObject:[NSString stringWithFormat:@"%@", valueText]];
            }
            
            if ((![calculatorVO.saldoAER1 isEqualToString:@""] || calculatorVO.saldoAER1 != NULL || [calculatorVO.saldoAER1 isEqualToString:@"nil"]) && ![calculatorVO.saldoAER1 isEqualToString:@"0.0"] && tieneSaldoAER10) {
                NSString *valueText = [self stringDataValue:calculatorVO.saldoAER1 sumON:TRUE];
                [self->arrayToShow addObject:[NSString stringWithFormat:@"%@$%@ MXN", kAER, valueText]];
                [checkValues addObject:[NSString stringWithFormat:@"%@", valueText]];
            }
            
            if ((![calculatorVO.saldoAER2 isEqualToString:@""] || calculatorVO.saldoAER2 != NULL || [calculatorVO.saldoAER2 isEqualToString:@"nil"]) && ![calculatorVO.saldoAER2 isEqualToString:@"0.0"] && tieneSaldoAER60) {
                NSString *valueText = [self stringDataValue:calculatorVO.saldoAER2 sumON:TRUE];
                [self->arrayToShow addObject:[NSString stringWithFormat:@"%@$%@ MXN", k60AER, valueText]];
                [checkValues addObject:[NSString stringWithFormat:@"%@", valueText]];
            }
            
            if (calculatorVO.tieneBeneficioRetiro) {
                NSArray *dataArrayPension = [calculatorVO.pension3Meses componentsSeparatedByString:@"."];
                NSString *valueStringPension = [NSString stringWithFormat:@"%@", dataArrayPension[0]];
                valueStringPension = [valueStringPension stringByReplacingOccurrencesOfString:@"." withString:@""];
                NSArray *dataArraySaldo = [calculatorVO.saldoAcumuladoPension componentsSeparatedByString:@"."];
                NSString *valueStringSaldo = [NSString stringWithFormat:@"%@", dataArraySaldo[0]];
                valueStringSaldo = [valueStringSaldo stringByReplacingOccurrencesOfString:@"." withString:@""];
                int value = [valueStringPension intValue] + [valueStringSaldo intValue];
                NSString *valueText = [self stringDataValue:[NSString stringWithFormat:@"%d", value] sumON:TRUE];
                [self->arrayToShow addObject:kBenefitsTitle];
                [self->arrayToShow addObject:[NSString stringWithFormat:@"%@$%@ MXN", kPensiones, valueText]];
            }
            
            if (checkValues.count == 0) {
                [self->arrayToShow removeObject:kEmployeeSavingsTitle];
                if (![calculatorVO.fondoAhorro isEqualToString:@""] || calculatorVO.fondoAhorro != NULL || [calculatorVO.fondoAhorro isEqualToString:@"nil"]) {
                    NSString *total = [NSString stringWithFormat:@"$%@", [self formatValue: self->_totalValue]];
                    [self->arrayToShow addObject:[NSString stringWithFormat:@"%@%@", kTotal, total]];
                } else {
                    [self->arrayToShow removeObject:kMainTitle];
                }
            } else {
                NSString *total = [NSString stringWithFormat:@"$%@", [self formatValue: self->_totalValue]];
                [self->arrayToShow addObject:[NSString stringWithFormat:@"%@%@", kTotal, total]];
            }
            
            [self->arrayToShow addObject:kSpace];
            NSString *valueFP = [NSString stringWithFormat:@"%@/%@", calculatorVO.prcRetiro, calculatorVO.prcIMSS];
            [self->arrayToShow addObject:[NSString stringWithFormat:@"%@%@", kTotalPerMonth, valueFP]];
            [self->arrayToShow addObject:kSpace];
            [self->arrayToShow addObject:kFirstOption];
            [self->arrayToShow addObject:kSpace];
            [self->arrayToShow addObject:kSecondOption];
            [self->arrayToShow addObject:kButton];
            
            
            [self->_setp4TableView reloadData];
            [self->hud dismiss];
        }
    } errorBlock:^(id error) {
        [self->hud dismiss];
        [self presentViewController:[Alerts showNewAlertWithTitle:@"Alerta" andMessage:@"Servicio no disponible en este momento, intente más tarde" titleButton:@"Aceptar" setAcceptBlock:^{
             [self.navigationController popViewControllerAnimated:YES];
        } btnCancel:NO andSetCancel:nil errorCode:0 whitFontSize:0] animated:YES completion:nil];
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

@end
