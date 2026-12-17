//
//  HolidayBonusViewController.m
//  KokoTemplate
//
//  Created by Sergio on 06/01/21.
//  Copyright © 2021 Kokonut. All rights reserved.
//

#import "HolidayBonusViewController.h"
#import "DaysBonusCollectionViewCell.h"
#import "HolidayBonusVO.h"

@interface HolidayBonusViewController () {
    YBHud *hud;
    NSMutableArray<HolidayBonusVO*> *monthItems;
    NSIndexPath *currentIndexPath;
}
@property (weak, nonatomic) IBOutlet UILabel *monthLabel;
@property (weak, nonatomic) IBOutlet UIButton *nextMonthButton;
@property (weak, nonatomic) IBOutlet UIButton *previusMonthButton;
@property (weak, nonatomic) IBOutlet UICollectionView *daysCollectionView;
@property (weak, nonatomic) IBOutlet UIButton *okButton;
@property (weak, nonatomic) IBOutlet UIButton *cancelButton;
@property (weak, nonatomic) IBOutlet UIView *customView;
@property (weak, nonatomic) IBOutlet UIView *whiteView;
@property(nonatomic) int monthCount;
@property (strong, nonatomic) NSString *fecSend;

@end

@implementation HolidayBonusViewController
@synthesize delegate;

- (void)viewDidLoad {
    [super viewDidLoad];
    _fecSend = [[NSString alloc] init];
    _monthCount = 0;
    monthItems = [[NSMutableArray alloc] init];
    _daysCollectionView.delegate = self;
    _daysCollectionView.dataSource = self;
    [_okButton setUserInteractionEnabled:NO];
    [_okButton setBackgroundColor:[UIColor colorWithRed:(155/255.f) green:(155/255.f) blue:(155/255.f) alpha:1]];
    [_customView setBackgroundColor:[UIColor colorNamed: @"Primary"]];
    [_daysCollectionView registerNib:[UINib nibWithNibName:@"DaysBonusCollectionViewCell" bundle:nil] forCellWithReuseIdentifier:@"DaysBonusCell"];
    hud = [[YBHud alloc] initWithHudType:DGActivityIndicatorAnimationTypeBallBeat andText:@"Cargando"];
    [hud showInView:self.view animated:YES];
    [self connected];
}

- (void)viewDidLayoutSubviews {
    _customView.layer.cornerRadius = 5;
    _whiteView.layer.cornerRadius = 5;
    _okButton.layer.cornerRadius = _okButton.frame.size.height / 2.0;
    _okButton.clipsToBounds = YES;
}

//Validacion conexion a internet
- (void)connected {
    //SE HACE EL LLAMADO AL SERVICIO DE COLABORADOR EN CASA
    Reachability *reach = [Reachability reachabilityForInternetConnection];
    if ([reach currentReachabilityStatus]) {
        [self startService];
    } else {
        [hud dismiss];
        [self presentViewController:[Alerts showNewAlertWithTitle:@"Alerta" andMessage:@"Error, por favor verifica tu conexión a internet" titleButton:@"Aceptar" setAcceptBlock:^{
            [self dismissViewControllerAnimated:YES completion:nil];
        } btnCancel:NO andSetCancel:nil errorCode:nil whitFontSize:0] animated:YES completion:nil];
    }
}

#pragma mark - IBAction

- (IBAction)okAction:(id)sender {
    hud = [[YBHud alloc] initWithHudType:DGActivityIndicatorAnimationTypeBallBeat andText:@"Cargando"];
    [hud showInView:self.view animated:YES];
    //SE HACE EL LLAMADO AL SERVICIO DE COLABORADOR EN CASA
    Reachability *reach = [Reachability reachabilityForInternetConnection];
    if ([reach currentReachabilityStatus]) {
        NSString *idUser = [NSString stringWithFormat:@"%d", [SimplePersistance GetUserInfo].cliente];
        [self holidayBonus:idUser option:@"3" selectedDate:_fecSend];
    } else {
        [hud dismiss];
        [self presentViewController:[Alerts showNewAlertWithTitle:@"Alerta" andMessage:@"Error, por favor verifica tu conexión a internet" titleButton:@"Aceptar" setAcceptBlock:^{
            [self dismissViewControllerAnimated:YES completion:nil];
        } btnCancel:NO andSetCancel:nil errorCode:nil whitFontSize:0] animated:YES completion:nil];
    }
}

- (IBAction)cancelAction:(id)sender {
    [self dismissViewControllerAnimated:YES completion:nil];
}

- (IBAction)previusAction:(id)sender {
    if (!(_monthCount == 0)) {
        currentIndexPath = nil;
        [_okButton setUserInteractionEnabled:NO];
        [_okButton setBackgroundColor:[UIColor colorWithRed:(155/255.f) green:(155/255.f) blue:(155/255.f) alpha:1]];
        _monthCount = _monthCount - 1;
        _monthLabel.text = [NSString stringWithFormat:@"%@", monthItems[_monthCount].nom_mes];
        [_nextMonthButton setImage:[UIImage imageNamed:@"arrow_R_active"] forState:UIControlStateNormal];
        if (_monthCount == 0) {
            [_previusMonthButton setImage:[UIImage imageNamed:@"arrow_L_disabled"] forState:UIControlStateNormal];
        }
        [_daysCollectionView reloadData];
    } else {
        [_previusMonthButton setImage:[UIImage imageNamed:@"arrow_L_disabled"] forState:UIControlStateNormal];
        [_nextMonthButton setImage:[UIImage imageNamed:@"arrow_R_active"] forState:UIControlStateNormal];
    }
}

- (IBAction)nextAction:(id)sender {
    if (!(monthItems.count -1 == _monthCount)) {
        currentIndexPath = nil;
        [_okButton setUserInteractionEnabled:NO];
        [_okButton setBackgroundColor:[UIColor colorWithRed:(155/255.f) green:(155/255.f) blue:(155/255.f) alpha:1]];
        _monthCount = _monthCount + 1;
        _monthLabel.text = [NSString stringWithFormat:@"%@", monthItems[_monthCount].nom_mes];
        [_previusMonthButton setImage:[UIImage imageNamed:@"arrow_L_active"] forState:UIControlStateNormal];
        if (monthItems.count == _monthCount +1) {
            [_nextMonthButton setImage:[UIImage imageNamed:@"arrow_R_disabled"] forState:UIControlStateNormal];
        }
        [_daysCollectionView reloadData];
    } else {
        [_nextMonthButton setImage:[UIImage imageNamed:@"arrow_R_disabled"] forState:UIControlStateNormal];
        [_previusMonthButton setImage:[UIImage imageNamed:@"arrow_L_active"] forState:UIControlStateNormal];
    }
}

#pragma mark - UICollectionView Delegate

- (NSInteger)collectionView:(nonnull UICollectionView *)collectionView numberOfItemsInSection:(NSInteger)section {
    if (monthItems.count == 0) {
        return  0;
    } else {
        if ([monthItems[_monthCount].fec_diames2 isEqualToString:@""] || monthItems[_monthCount].fec_diames2 == nil) {
            return 1;
        } else {
            return  2;
        }
    }
}

- (UICollectionViewCell *)collectionView:(UICollectionView *)collectionView cellForItemAtIndexPath:(NSIndexPath *)indexPath {
    static NSString* cellIdentifier = @"DaysBonusCell";
    DaysBonusCollectionViewCell * cell = [_daysCollectionView dequeueReusableCellWithReuseIdentifier:cellIdentifier forIndexPath:indexPath];
    _monthLabel.text = [NSString stringWithFormat:@"%@", monthItems[_monthCount].nom_mes];
    NSString *textMessage = [NSString stringWithFormat:@"%@", monthItems[_monthCount].des_periodo];
    if ([textMessage length] > 0) {
        [self showNewAlertWithImage:textMessage titleButton:@"Aceptar" setAcceptBlock:nil];
    }
    if (indexPath.row == 0) {
        NSArray *datesComponentsIni = [monthItems[_monthCount].fec_quincena1 componentsSeparatedByString:@"-"];
        NSString *day = [NSString stringWithFormat:@"%@", datesComponentsIni[0]];
        day = [day stringByReplacingOccurrencesOfString:@"-" withString:@""];
        cell.dayLabel.text = day;
        cell.dateSelectLabel.text = [NSString stringWithFormat:@"%@", monthItems[_monthCount].fec_diames1];
    } else {
        NSArray *datesComponentsIni = [monthItems[_monthCount].fec_quincena2 componentsSeparatedByString:@"-"];
        NSString *day = [NSString stringWithFormat:@"%@", datesComponentsIni[0]];
        day = [day stringByReplacingOccurrencesOfString:@"-" withString:@""];
        cell.dayLabel.text = day;
        cell.dateSelectLabel.text = [NSString stringWithFormat:@"%@", monthItems[_monthCount].fec_diames2];
    }
    cell.dayLabel.clipsToBounds = YES;
    [cell.dayLabel setBackgroundColor:[UIColor colorNamed:@"Primary"]];
    cell.dayLabel.layer.cornerRadius = cell.dayLabel.frame.size.width/2;
    return cell;
}


- (void)collectionView:(UICollectionView *)collectionView didSelectItemAtIndexPath:(NSIndexPath *)indexPath {
    DaysBonusCollectionViewCell *cell = (DaysBonusCollectionViewCell *)[_daysCollectionView cellForItemAtIndexPath: indexPath];
    if (indexPath != currentIndexPath) {
        [_okButton setUserInteractionEnabled:YES];
        [_okButton setBackgroundColor:[UIColor colorNamed:@"Primary"]];
        DaysBonusCollectionViewCell *newCell = (DaysBonusCollectionViewCell *)[_daysCollectionView cellForItemAtIndexPath: currentIndexPath];
        [newCell.dayLabel setBackgroundColor:[UIColor colorNamed:@"Primary"]];
        currentIndexPath = indexPath;
        [cell.dayLabel setBackgroundColor:[UIColor colorWithRed:(109/255.f) green:(195/255.f) blue:(26/255.f) alpha:1.0]];
        cell.dayLabel.layer.cornerRadius = cell.dayLabel.frame.size.width/2;
        if (indexPath.row == 0) {
            _fecSend = [NSString stringWithFormat:@"%@", monthItems[_monthCount].fec_quincena1];
        } else {
            _fecSend = [NSString stringWithFormat:@"%@", monthItems[_monthCount].fec_quincena2];
        }
    } else {
        currentIndexPath = nil;
        [cell.dayLabel setBackgroundColor:[UIColor colorNamed:@"Primary"]];
        cell.dayLabel.layer.cornerRadius = cell.dayLabel.frame.size.width/2;
        _fecSend = @"";
        [_okButton setUserInteractionEnabled:NO];
        [_okButton setBackgroundColor:[UIColor colorWithRed:(155/255.f) green:(155/255.f) blue:(155/255.f) alpha:1]];
    }
}

- (UIEdgeInsets)collectionView:(UICollectionView *)collectionView layout:(nonnull UICollectionViewLayout *)collectionViewLayout insetForSectionAtIndex:(NSInteger)section {
    if (monthItems.count == 0) {
        UIEdgeInsets sectionInset = UIEdgeInsetsMake(32, 40, 0, 50);
        return sectionInset;
    } else {
        if ([monthItems[_monthCount].fec_diames2 isEqualToString:@""] || monthItems[_monthCount].fec_diames2 == nil) {
            // Centering if there are fever pages
            CGSize itemSize = [(UICollectionViewFlowLayout *)collectionViewLayout itemSize];
            CGFloat spacing = [(UICollectionViewFlowLayout *)collectionViewLayout minimumLineSpacing];

            NSInteger count = [self collectionView:collectionView numberOfItemsInSection:section];
            CGFloat totalCellWidth = itemSize.width * count;
            CGFloat totalSpacingWidth = spacing * ((count - 1) < 0 ? 0 : count - 1);
            CGFloat leftInset = (collectionView.bounds.size.width - (totalCellWidth + totalSpacingWidth)) / 2;
            if (leftInset < 0) {
                UIEdgeInsets inset = [(UICollectionViewFlowLayout *)collectionViewLayout sectionInset];
                return inset;
            }
            CGFloat rightInset = leftInset;
            UIEdgeInsets sectionInset = UIEdgeInsetsMake(32, leftInset, 0, rightInset);
            return sectionInset;
        } else {
            UIEdgeInsets sectionInset = UIEdgeInsetsMake(32, 40, 0, 50);
            return sectionInset;
        }
    }
}


#pragma mark - WS

//LLAMADO A SERVICIO
-(void)startService {
    NSString *idUser = [NSString stringWithFormat:@"%d", [SimplePersistance GetUserInfo].cliente];
    [self holidayBonus:idUser option:@"2" selectedDate:nil];
}

-(void)closeDelegateAction {
    [self dismissViewControllerAnimated:YES completion:nil];
    [delegate reloadDate];
}
// inicia el servcio de vacaciones
-(void)holidayBonus:(NSString *)employeNumber option:(NSString *)optionNumber selectedDate:(NSString *)selectedDate {
    [WorkerHolidayWS holidayBonus:employeNumber option:optionNumber selectedDate:selectedDate successBlock:^(id data) {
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
                }else{
                    [self dismissViewControllerAnimated:YES completion:nil];
                }
            } btnCancel:NO andSetCancel:nil errorCode:errorCode whitFontSize:0] animated:YES completion:nil];
        } else {
            NSNumber *clv = [[[data objectForKey:@"data"] objectForKey:@"response"] objectForKey:@"clv_estado"];
            if ([clv intValue] == 1) {
                NSString *message = [[[data objectForKey:@"data"] objectForKey:@"response"] objectForKey:@"des_mensaje"];
                [hud dismiss];
                [self showNewAlertWithImage:message titleButton:@"Aceptar" setAcceptBlock:^{[self dismissViewControllerAnimated:YES completion:nil];}];
            } else {
                NSMutableArray *dates = [[[data objectForKey:@"data"] objectForKey:@"response"] objectForKey:@"fechas_primas"];
                if (dates.count > 0) {
                    NSMutableArray *datesItems = [[NSMutableArray alloc] init];
                    for(int i=0;i<dates.count;i++) {
                        HolidayBonusVO *holidayBonusVO = [[HolidayBonusVO alloc] init];
                        holidayBonusVO = [Parser tryParseData:dates[i] toObjectOfClass:[holidayBonusVO class]];
                        [datesItems addObject:holidayBonusVO];
                    }
                    monthItems = datesItems;
                    [_daysCollectionView reloadData];
                    [_customView setHidden:NO];
                } else {
                    NSString *message = [[[data objectForKey:@"data"] objectForKey:@"response"] objectForKey:@"des_mensaje"];
                    [hud dismiss];
                    [self showNewAlertWithImage:message titleButton:@"Aceptar" setAcceptBlock:^{[self closeDelegateAction];}];
                }
            }
            dispatch_after(dispatch_time(DISPATCH_TIME_NOW, (int64_t)(1.0 * NSEC_PER_SEC)), dispatch_get_main_queue(), ^{
                [hud dismiss];
            });
        }
    } errorBlock:^(id error) {
        [hud dismiss];
        [self presentViewController:[Alerts showNewAlertWithTitle:@"Alerta" andMessage:@"Servicio no disponible en este momento, intente más tarde" titleButton:@"Aceptar" setAcceptBlock:^{
            [self dismissViewControllerAnimated:YES completion:nil];
        } btnCancel:NO andSetCancel:nil errorCode:nil whitFontSize:0] animated:YES completion:nil];
    }];
}

#pragma mark - Alert

-(void) showNewAlertWithImage:(NSString *)message titleButton:(NSString*)titleBtn setAcceptBlock:(void(^)(void))accept {
    dispatch_async(dispatch_get_main_queue(), ^(void) {
        AlertViewController *alert = [[AlertViewController alloc] initWithNibName:@"AlertViewController" bundle:[NSBundle mainBundle]];
        [alert restartView];
        alert.newStyle = YES;
        [alert setAcceptBlock:accept];
        alert.modalPresentationStyle = UIModalPresentationFullScreen;
        alert.modalPresentationStyle = UIModalPresentationCustom;
        [self presentViewController:alert animated:YES completion:nil];
        [alert buttonCancelHidden];
        [alert letterSendDownloadImage];
        UIFont *font = alert.lblMessage.font;
        alert.lblMessageHeightCheck.constant = 51;
        alert.lblMessage.font = [font fontWithSize:14];
        alert.lblMessage.text = message;
        [alert titleHidden];
        [alert.alertImage setImage:[UIImage imageNamed: @"icnEnviado"]];
        [self->hud dismiss];
    });
}

@end
