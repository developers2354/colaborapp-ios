//
//  MonthSelectCalendarViewController.m
//  KokoTemplate
//
//  Created by SNAKE on 7/31/19.
//  Copyright © 2019 Kokonut. All rights reserved.
//

#import "MonthSelectCalendarViewController.h"

#import "ManagerHolidayVO.h"
#import "WorkerHolidayDatesVO.h"
#import "WorkersListTableViewCell.h"
#import "WorkersHolidayCalendarViewController.h"
#import <SDWebImage/SDWebImageDownloader.h>
#import <SDWebImage/SDImageCache.h>
#import <objc/runtime.h>
#define CELL_LIST_ID @"WorkerListCell"

@interface MonthSelectCalendarViewController () <FSCalendarDataSource,FSCalendarDelegate,FSCalendarDelegateAppearance> {
    NSMutableArray*workersItems;
    SDWebImageDownloader *manager;
}
@property (weak, nonatomic) IBOutlet UIView *headerView;
@property (weak, nonatomic) IBOutlet UILabel *monthTitleLabel;
@property (weak, nonatomic) IBOutlet UILabel *dayLabel;
@property (weak, nonatomic) IBOutlet UILabel *monthDayLabel;
@property (weak, nonatomic) IBOutlet UITableView *workerTableView;
@property (weak, nonatomic) IBOutlet FSCalendar *calendar;

@property (strong, nonatomic) NSDateFormatter *dateFormatter1;
@property (strong, nonatomic) NSString *todayDayString;
@property (strong, nonatomic) NSString *listDayString;
@property (weak, nonatomic) IBOutlet NSLayoutConstraint *calendarHeight;
@property (strong, nonatomic) IBOutlet UIView *selectedView;
@property (strong, nonatomic) NSString *dateStringSave;

@end

@implementation MonthSelectCalendarViewController

//VISTA DE CALENDARIO DEL MES

- (void)viewDidLoad {
    [super viewDidLoad];
    _dateStringSave = [[NSString alloc] init];
    workersItems = [[NSMutableArray alloc] init];
    _workerTableView.delegate = self;
    _workerTableView.dataSource = self;
    _workerTableView.tableFooterView = [[UIView alloc] init];
    _workerTableView.backgroundColor = [UIColor colorNamed:@"Background body"];
    _workerTableView.separatorStyle = UITableViewCellSeparatorStyleNone;
    _workerTableView.sectionHeaderHeight = 10;
    _workerTableView.sectionFooterHeight = 0;
    if (@available(iOS 15.0, *)) {
        // iOS 15+ agrega 22pt por defecto entre sections; lo eliminamos.
        _workerTableView.sectionHeaderTopPadding = 0;
    }
    [self setCalendarInfo];
    [self setTableViewInfo];
    manager = [SDWebImageDownloader sharedDownloader];
    NSString *token = [NSString stringWithFormat:@"%@", [SimplePersistance getTokenUser]];
    [manager setValue:[NSString stringWithFormat:@"Bearer %@", token ]  forHTTPHeaderField:@"Authorization"];

}

#pragma mark - Styles

-(void)viewDidLayoutSubviews {
    [super viewDidLayoutSubviews];
    [self setStyles];
}

-(void)setStyles {
   // _headerView.layer.shadowColor = [UIColor colorWithRed:0.0f / 255.0f green:32.0f / 255.0f blue:56.0f / 255.0f alpha:0.60f].CGColor;
    _headerView.layer.shadowOffset = CGSizeMake(1, 2);
    _headerView.layer.shadowOpacity = 0.5;
    _headerView.layer.shadowRadius = 5;
    _selectedView.layer.cornerRadius = 5;
}

#pragma mark - IBActions
- (IBAction)backButton:(id)sender {
    [self.navigationController popViewControllerAnimated:YES];
}

#pragma mark - Calendar

-(void)setCalendarInfo {
    NSLocale *locale = [[NSLocale alloc] initWithLocaleIdentifier:@"es_MX"];
    [_calendar setLocale:locale];
    _calendar.appearance.caseOptions = FSCalendarCaseOptionsHeaderUsesUpperCase;
    _calendar.appearance.caseOptions = FSCalendarCaseOptionsWeekdayUsesSingleUpperCase;
    [_calendar setScope:FSCalendarScopeWeek animated:YES];
    _calendar.placeholderType = FSCalendarPlaceholderTypeNone;
    _todayDayString = [[NSString alloc] init];
    _listDayString = [[NSString alloc] init];
    _calendar.dataSource = self;
    _calendar.delegate = self;
    _dateFormatter1 = [[NSDateFormatter alloc] init];
    NSDateFormatter *formatter = [[NSDateFormatter alloc] init];
    formatter.locale = [NSLocale localeWithLocaleIdentifier:@"es"];
    [formatter setDateFormat:@"yyyy"];
    NSString *year = [formatter stringFromDate:_dateSelected];
    [formatter setDateFormat:@"dd"];
    NSString *day = [formatter stringFromDate:_dateSelected];
    formatter.locale = [NSLocale localeWithLocaleIdentifier:@"es"];
    [formatter setDateFormat:@"LLL"];
    NSString *monthName = [formatter stringFromDate:_dateSelected];
    monthName = [monthName capitalizedString];
    _monthDayLabel.text = [NSString stringWithFormat:@"%@ %@", day, monthName];
    [formatter setDateFormat:@"EEEE"];
    NSString *dayName = [formatter stringFromDate:_dateSelected];
    dayName = [dayName capitalizedString];
    [formatter setDateFormat:@"MM"];
    NSString *monthNumber = [NSString stringWithFormat:@"%@", [formatter stringFromDate:_dateSelected]];
    _listDayString = [NSString stringWithFormat:@"%@-%@-%@", day, monthNumber, year];
    day = @"01";
    _todayDayString = [NSString stringWithFormat:@"%@/%@/%@", year, monthNumber, day];
    _dateFormatter1.dateFormat = @"yyyy/MM/dd";
    _calendar.today = nil;
    [_calendar selectDate:_dateSelected scrollToDate:YES];
    [formatter setDateFormat:@"MMMM"];
    NSString *monthFullName = [formatter stringFromDate:_dateSelected];
    monthFullName = [monthFullName capitalizedString];
    _monthTitleLabel.text = monthFullName;
    _dayLabel.text = dayName;
    
    
    NSDateFormatter *formatter1 = [[NSDateFormatter alloc] init];
    formatter1.locale = [NSLocale localeWithLocaleIdentifier:@"es"];
    [formatter1 setDateFormat:@"yyyy"];
    NSString *yearString = [formatter1 stringFromDate:_dateSelected];
    [formatter1 setDateFormat:@"dd"];
    NSString *dayString = [formatter1 stringFromDate:_dateSelected];
    [formatter1 setDateFormat:@"MM"];
    NSString *monthNumberString = [NSString stringWithFormat:@"%@", [formatter1 stringFromDate:_dateSelected]];
    NSString *selectedDateString = [NSString stringWithFormat:@"%@-%@-%@", dayString, monthNumberString, yearString];
    _dateStringSave = selectedDateString;
    
}

- (NSDate *)minimumDateForCalendar:(FSCalendar *)calendar {
    return [self.dateFormatter1 dateFromString:_todayDayString];
}

- (NSDate *)maximumDateForCalendar:(FSCalendar *)calendar {
    NSCalendar *cal = [[NSCalendar alloc] initWithCalendarIdentifier:NSCalendarIdentifierGregorian];
    [cal setTimeZone:[NSTimeZone systemTimeZone]];
    
    NSRange dayRange = [cal rangeOfUnit:NSCalendarUnitDay
                                       inUnit:NSCalendarUnitMonth
                                      forDate:_dateSelected];
    
    NSInteger numberOfDaysInCurrentMonth = dayRange.length;
    
    NSDateFormatter *formatter = [[NSDateFormatter alloc] init];
    formatter.locale = [NSLocale localeWithLocaleIdentifier:@"es"];
    [formatter setDateFormat:@"yyyy"];
    NSString *year = [formatter stringFromDate:_dateSelected];
    [formatter setDateFormat:@"dd"];
    NSString *day = [formatter stringFromDate:_dateSelected];
    day = [NSString stringWithFormat:@"%ld", (long)numberOfDaysInCurrentMonth];
    [formatter setDateFormat:@"MM"];
    NSString *monthNumber = [NSString stringWithFormat:@"%@", [formatter stringFromDate:_dateSelected]];
    //    NSString *idInOut = [NSString stringWithFormat:@"%d", _idDay];
    //    if ([idInOut isEqualToString:@"0"]) {
    NSString *futureString = [NSString stringWithFormat:@"%@/%@/%@", year, monthNumber, day];
    return [self.dateFormatter1 dateFromString:futureString];
}

- (void)calendar:(FSCalendar *)calendar boundingRectWillChange:(CGRect)bounds animated:(BOOL)animated {
    // Do other updates here
    _calendarHeight.constant = CGRectGetHeight(bounds);
    [self.view layoutIfNeeded];
}

#pragma mark - TableView

-(void)setTableViewInfo {
    // Limpieza defensiva: garantizar que workersItems quede solo con los items del día actual.
    [workersItems removeAllObjects];
    for(int i=0;i<_allUserItems.count;i++) {
        id rawItem = _allUserItems[i];
        if ([rawItem isKindOfClass:[NSDictionary class]]) continue;
        WorkerHolidayDatesVO *datesVO = (WorkerHolidayDatesVO *)rawItem;
        NSArray *datesComponentsIni = [datesVO.fec_ini componentsSeparatedByString:@"-"];
        NSString *dayIni;
        if (_fromRequest != YES) {
            dayIni = [Utils cleanCharacters:datesComponentsIni[0]];
        } else {
            dayIni = [Utils cleanCharacters:datesComponentsIni[2]];
        }
        NSString *monthIni = [Utils cleanCharacters:datesComponentsIni[1]];
        NSString *totalIni = [NSString stringWithFormat:@"%@", dayIni];
        int dateTotalIni = [totalIni intValue];
        
        NSArray *datesComponentsFin = [datesVO.fec_fin componentsSeparatedByString:@"-"];
        NSString *dayFin;
        if (_fromRequest != YES) {
            dayFin = [Utils cleanCharacters:datesComponentsFin[0]];
        } else {
            dayFin = [Utils cleanCharacters:datesComponentsFin[2]];
        }
        NSString *totalFin = [NSString stringWithFormat:@"%@", dayFin];
        int dateTotalFin = [totalFin intValue];
        
        NSArray *selectedDate = [_listDayString componentsSeparatedByString:@"-"];
        NSString *daySelected = [Utils cleanCharacters:selectedDate[0]];
        NSString *totalSelected = [NSString stringWithFormat:@"%@", daySelected];
        int dateTotalSelected = [totalSelected intValue];
        
        NSDateFormatter *formatter = [[NSDateFormatter alloc] init];
        [formatter setDateFormat:@"dd-MM-yyyy HH:mm"];
        NSString *dateString = [NSString stringWithFormat:@"%@", [formatter stringFromDate:_dateSelected]];
        
        NSArray *selectedDateArray = [dateString componentsSeparatedByString:@"-"];
        NSString *actualMonth = [Utils cleanCharacters:selectedDateArray[1]];
        
        if (((dateTotalSelected >= dateTotalIni) && (dateTotalSelected <= dateTotalFin)) && ([actualMonth isEqualToString:monthIni])) {
            [workersItems addObject:datesVO];
        }
    }
    
    [_workerTableView reloadData];
}

//DELEGADOS DE TABLEVIEW

- (NSInteger)tableView:(nonnull UITableView *)tableView numberOfRowsInSection:(NSInteger)section {
    return 1;
}

-(NSInteger)numberOfSectionsInTableView:(UITableView *)tableView {
    return workersItems.count;
}

-(CGFloat)tableView:(UITableView *)tableView heightForRowAtIndexPath:(NSIndexPath *)indexPath {
    // Estructura del card (vertical):
    //   topMargin (6) + nameHeight + spacing (8) + dateIni (16) + 1 + dateFin (16) + bottomMargin (8)
    // = 55 + nameHeight
    UIFont *nameFont = [UIFont fontWithName:@"Circular-Bold" size:16] ?: [UIFont boldSystemFontOfSize:16];
    CGFloat lineHeightExact = nameFont.ascender - nameFont.descender;
    if (indexPath.section >= (NSInteger)workersItems.count) return 55 + ceil(lineHeightExact);
    ManagerHolidayVO *vo = workersItems[indexPath.section];
    NSString *name = [vo.nom_empleado capitalizedString] ?: @"";
    CGFloat tableWidth = _workerTableView.bounds.size.width > 0 ? _workerTableView.bounds.size.width : [UIScreen mainScreen].bounds.size.width;
    CGFloat nameAvailableWidth = MAX(120, tableWidth - 195);
    CGRect rect = [name boundingRectWithSize:CGSizeMake(nameAvailableWidth, CGFLOAT_MAX)
                                     options:NSStringDrawingUsesLineFragmentOrigin
                                  attributes:@{NSFontAttributeName: nameFont}
                                     context:nil];
    NSInteger numLines = (NSInteger)round(rect.size.height / lineHeightExact);
    if (numLines < 1) numLines = 1;
    if (numLines > 2) numLines = 2;
    CGFloat nameHeight = ceil(lineHeightExact * numLines);
    return 55 + nameHeight;
}

-(UIView*)tableView:(UITableView *)tableView viewForHeaderInSection:(NSInteger)section {
    UIView *h = [[UIView alloc] init];
    h.backgroundColor = [UIColor clearColor];
    return h;
}

-(CGFloat)tableView:(UITableView *)tableView heightForHeaderInSection:(NSInteger)section {
    return 10.0;
}

-(UITableViewCell *)tableView:(UITableView *)tableView cellForRowAtIndexPath:(NSIndexPath *)indexPath {
    return [self getCellForTableView:indexPath.section withTableView:tableView];
}

-(void)tableView:(UITableView *)tableView didSelectRowAtIndexPath:(NSIndexPath *)indexPath {
    if (_fromRequest != YES) {
        ManagerHolidayVO *holidayVO = workersItems[indexPath.section];
        WorkersHolidayCalendarViewController *navigation = [[WorkersHolidayCalendarViewController alloc]initWithNibName:@"WorkersHolidayCalendarViewController" bundle:[NSBundle mainBundle]];
        navigation.workerVO = holidayVO;
        navigation.monthStringActual = _monthStringActual;
        navigation.yearStringActual = _yearStringActual;
        [self.navigationController pushViewController:navigation animated:YES];
    }
}

//Configuracion de la celda
-(UITableViewCell *)getCellForTableView:(NSInteger)position withTableView:(UITableView *)tableView {
    [tableView registerNib:[UINib nibWithNibName:@"WorkersListTableViewCell" bundle:[NSBundle mainBundle]] forCellReuseIdentifier:CELL_LIST_ID];
    WorkersListTableViewCell *listCell = [tableView dequeueReusableCellWithIdentifier:CELL_LIST_ID];
    if(!listCell) {
        listCell = [[WorkersListTableViewCell alloc]initWithStyle:UITableViewCellStyleDefault reuseIdentifier:CELL_LIST_ID];
    }
    listCell.selectionStyle = UITableViewCellSelectionStyleNone;
    ManagerHolidayVO *holidayVO = workersItems[position];
    // Nombre con fallback robusto: si nom_empleado vino vacío o como "(null)", uso num_empleado.
    NSString *rawName = holidayVO.nom_empleado ?: @"";
    if ([rawName isEqualToString:@"(null)"] || [rawName isEqualToString:@"<null>"] || [rawName isEqualToString:@"null"]) {
        rawName = @"";
    }
    NSString *displayName = rawName.length > 0 ? [rawName capitalizedString] : @"";
    if (displayName.length == 0 && holidayVO.num_empleado > 0) {
        displayName = [NSString stringWithFormat:@"Empleado %d", holidayVO.num_empleado];
    }
    listCell.workersNameLabel.text = displayName.length > 0 ? displayName : @" ";
    listCell.workersNameLabel.numberOfLines = 0;
    listCell.workersNameLabel.lineBreakMode = NSLineBreakByWordWrapping;

    // Permitir multilínea: desactivar el height=20 fijo del XIB (sólo una vez por celda).
    // El label visualmente tiene ancho = tableWidth - imagen(61) - paddingRight(20) - cardPadding(16) ≈ tableWidth - 97.
    CGFloat tableWidthForName = _workerTableView.bounds.size.width > 0 ? _workerTableView.bounds.size.width : [UIScreen mainScreen].bounds.size.width;
    CGFloat nameLabelWidth = MAX(150, tableWidthForName - 97);
    listCell.workersNameLabel.preferredMaxLayoutWidth = nameLabelWidth;
    static const NSInteger nameHeightDisabledTag = 88887;
    if (!objc_getAssociatedObject(listCell, &nameHeightDisabledTag)) {
        for (UIView *container in @[listCell, listCell.contentView, listCell.workersNameLabel]) {
            for (NSLayoutConstraint *c in container.constraints) {
                if (c.firstItem == listCell.workersNameLabel
                    && c.firstAttribute == NSLayoutAttributeHeight
                    && c.secondItem == nil) {
                    c.active = NO;
                }
            }
        }
        [listCell.workersNameLabel setContentCompressionResistancePriority:UILayoutPriorityRequired
                                                                  forAxis:UILayoutConstraintAxisVertical];
        [listCell.workersNameLabel setContentHuggingPriority:UILayoutPriorityRequired
                                                    forAxis:UILayoutConstraintAxisVertical];
        objc_setAssociatedObject(listCell, &nameHeightDisabledTag, @YES, OBJC_ASSOCIATION_RETAIN_NONATOMIC);
    }
    [listCell.workersNameLabel invalidateIntrinsicContentSize];

    // Margen fijo de 8pt entre el bottom del nombre y el top de "Fecha inicio", sin importar
    // si el nombre es de 1 o 2 líneas.
    CGFloat dateTopConstant = 8.0;

    static const NSInteger dateConstraintsKey = 88886;
    NSArray<NSLayoutConstraint *> *existingDateConstraints = objc_getAssociatedObject(listCell, &dateConstraintsKey);
    if (existingDateConstraints) {
        for (NSLayoutConstraint *c in existingDateConstraints) {
            c.constant = dateTopConstant;
        }
    } else {
        for (NSLayoutConstraint *c in [listCell.contentView.constraints copy]) {
            if ((c.firstItem == listCell.dateIniLabel || c.firstItem == listCell.dateDaysIniLabel)
                && c.secondItem == listCell.workersNameLabel
                && c.firstAttribute == NSLayoutAttributeTop
                && c.secondAttribute == NSLayoutAttributeBottom) {
                c.active = NO;
            }
        }
        NSLayoutConstraint *dateIniTop = [listCell.dateIniLabel.topAnchor
                                          constraintEqualToAnchor:listCell.workersNameLabel.bottomAnchor
                                                         constant:dateTopConstant];
        NSLayoutConstraint *dateDaysIniTop = [listCell.dateDaysIniLabel.topAnchor
                                              constraintEqualToAnchor:listCell.workersNameLabel.bottomAnchor
                                                             constant:dateTopConstant];
        [NSLayoutConstraint activateConstraints:@[dateIniTop, dateDaysIniTop]];
        objc_setAssociatedObject(listCell, &dateConstraintsKey,
                                 @[dateIniTop, dateDaysIniTop],
                                 OBJC_ASSOCIATION_RETAIN_NONATOMIC);
    }

    // Círculo gris simple (sin foto real ni silueta) — diseño igual al listado de referencia.
    listCell.workersProfileImage.hidden = NO;
    listCell.workersProfileImage.alpha = 1.0;
    listCell.workersProfileImage.image = nil;
    listCell.workersProfileImage.backgroundColor = [UIColor colorWithRed:0.83f green:0.83f blue:0.83f alpha:1.0f];
    listCell.workersProfileImage.clipsToBounds = YES;
    [listCell.contentView bringSubviewToFront:listCell.workersProfileImage];

    // Alinear el TOP de la foto con el TOP del nombre. Así en 1 línea la foto no sobresale del
    // texto (queda debajo, no se extiende hacia arriba) y en 2 líneas también queda natural.
    static const NSInteger photoAlignedTag = 88888;
    if (!objc_getAssociatedObject(listCell, &photoAlignedTag)) {
        for (NSLayoutConstraint *c in [listCell.contentView.constraints copy]) {
            if (c.firstItem == listCell.workersProfileImage
                && c.secondItem == listCell.contentView
                && c.firstAttribute == NSLayoutAttributeCenterY) {
                c.active = NO;
            }
        }
        NSLayoutConstraint *photoTop = [listCell.workersProfileImage.topAnchor
                                        constraintEqualToAnchor:listCell.workersNameLabel.topAnchor];
        photoTop.active = YES;
        objc_setAssociatedObject(listCell, &photoAlignedTag, @YES, OBJC_ASSOCIATION_RETAIN_NONATOMIC);
    }
    if (_fromRequest == YES) {
        NSDateFormatter *formatter = [[NSDateFormatter alloc] init];
        formatter.dateFormat = @"yyyy-MM-dd";
        formatter.locale = [NSLocale localeWithLocaleIdentifier:@"es"];
        NSString *today = [NSString stringWithFormat:@"%@", holidayVO.fec_ini];
        NSDate *date = [formatter dateFromString:today];
        [formatter setDateFormat:@"EEEE"];
        NSString *dayName = [formatter stringFromDate:date];
        dayName = [dayName capitalizedString];
        NSArray *datesComponentsIni = [holidayVO.fec_ini componentsSeparatedByString:@"-"];
        NSString *yearIni = [Utils cleanCharacters:datesComponentsIni[0]];
        NSString *monthIni = [Utils cleanCharacters:datesComponentsIni[1]];
        NSString *dayIni = [Utils cleanCharacters:datesComponentsIni[2]];
        NSString *totalIni = [NSString stringWithFormat:@"%@-%@-%@", dayIni, monthIni, yearIni];
        
        formatter.dateFormat = @"yyyy-MM-dd";
        NSString *secondDate = [NSString stringWithFormat:@"%@", holidayVO.fec_fin];
        NSDate *dateTwo = [formatter dateFromString:secondDate];
        [formatter setDateFormat:@"EEEE"];
        NSString *dayNameTwo = [formatter stringFromDate:dateTwo];
        dayNameTwo = [dayNameTwo capitalizedString];
        NSArray *datesComponentsFin = [holidayVO.fec_fin componentsSeparatedByString:@"-"];
        NSString *yearFin = [Utils cleanCharacters:datesComponentsFin[0]];
        NSString *monthFin = [Utils cleanCharacters:datesComponentsFin[1]];
        NSString *dayFin = [Utils cleanCharacters:datesComponentsFin[2]];
        NSString *totalFin = [NSString stringWithFormat:@"%@-%@-%@", dayFin, monthFin, yearFin];
        
    //    [listCell.markLabel setHidden:NO];
    //    [listCell setMarkColor:holidayVO.idu_estatus];
        [listCell showDates];
        listCell.dateDaysIniLabel.text = [NSString stringWithFormat:@"%@, %@", dayName, totalIni];
        listCell.dateDaysFinLabel.text = [NSString stringWithFormat:@"%@, %@", dayNameTwo, totalFin];
    } else {
        listCell.dateDaysIniLabel.text = [NSString stringWithFormat:@"%@", holidayVO.fec_ini];
        listCell.dateDaysFinLabel.text = [NSString stringWithFormat:@"%@", holidayVO.fec_fin];
    }
    
    
    
    [listCell.markLabel setHidden:NO];
    if ([self checkDates]) {
        [listCell setMarkColor:1];
    } else {
        [listCell setMarkColor:0];
    }
    [listCell showDates];

    // Card blanco con sombra suave cubriendo toda la celda. El spacing entre cards lo
    // genera heightForHeaderInSection = 10pt (igual visual que ManagerListViewController).
    listCell.backgroundColor = [UIColor clearColor];
    listCell.contentView.backgroundColor = [UIColor clearColor];
    listCell.layer.shadowOpacity = 0;
    listCell.layer.cornerRadius = 0;

    static const NSInteger cardTag = 88884;
    UIView *cardView = [listCell.contentView viewWithTag:cardTag];
    if (!cardView) {
        cardView = [[UIView alloc] init];
        cardView.tag = cardTag;
        cardView.translatesAutoresizingMaskIntoConstraints = NO;
        cardView.backgroundColor = [UIColor colorNamed:@"Background body"];
        cardView.layer.cornerRadius = 12;
        cardView.layer.borderWidth = 1.0;
        cardView.layer.borderColor = [UIColor colorWithRed:0.85f green:0.85f blue:0.85f alpha:1.0f].CGColor;
        cardView.layer.shadowOpacity = 0;
        cardView.layer.masksToBounds = YES;
        cardView.userInteractionEnabled = NO;
        [listCell.contentView insertSubview:cardView atIndex:0];
        [NSLayoutConstraint activateConstraints:@[
            [cardView.leadingAnchor  constraintEqualToAnchor:listCell.contentView.leadingAnchor constant:8],
            [cardView.trailingAnchor constraintEqualToAnchor:listCell.contentView.trailingAnchor constant:-8],
            [cardView.topAnchor      constraintEqualToAnchor:listCell.contentView.topAnchor],
            [cardView.bottomAnchor   constraintEqualToAnchor:listCell.contentView.bottomAnchor],
        ]];
    }

    // Reposicionar markLabel a la esquina superior izquierda del card (sólo la primera vez).
    static const NSInteger markMarkerTag = 88885;
    if (![listCell.contentView viewWithTag:markMarkerTag]) {
        NSMutableArray<NSLayoutConstraint *> *deact = [NSMutableArray array];
        for (UIView *container in @[listCell, listCell.contentView, listCell.markLabel]) {
            for (NSLayoutConstraint *c in container.constraints) {
                if (c.firstItem == listCell.markLabel || c.secondItem == listCell.markLabel) {
                    [deact addObject:c];
                }
            }
        }
        [NSLayoutConstraint deactivateConstraints:deact];
        listCell.markLabel.translatesAutoresizingMaskIntoConstraints = NO;
        UIView *marker = [[UIView alloc] init];
        marker.tag = markMarkerTag;
        marker.hidden = YES;
        marker.userInteractionEnabled = NO;
        [listCell.contentView addSubview:marker];
        [NSLayoutConstraint activateConstraints:@[
            [listCell.markLabel.topAnchor     constraintEqualToAnchor:listCell.contentView.topAnchor constant:6],
            [listCell.markLabel.leadingAnchor constraintEqualToAnchor:listCell.contentView.leadingAnchor constant:14],
            [listCell.markLabel.widthAnchor   constraintEqualToConstant:7],
            [listCell.markLabel.heightAnchor  constraintEqualToConstant:7],
        ]];
    }

    // Más margen a la derecha para las fechas (no pegadas al borde).
    for (NSLayoutConstraint *c in [listCell.contentView.constraints copy]) {
        if (c.firstItem == listCell.contentView
            && (c.secondItem == listCell.dateDaysIniLabel || c.secondItem == listCell.dateDaysFinLabel)
            && c.firstAttribute == NSLayoutAttributeTrailing) {
            c.constant = 24;
        }
    }

    return listCell;
}

- (BOOL)calendar:(FSCalendar *)calendar shouldSelectDate:(NSDate *)date atMonthPosition:(FSCalendarMonthPosition)monthPosition {
    NSDateFormatter *formatter = [[NSDateFormatter alloc] init];
    formatter.locale = [NSLocale localeWithLocaleIdentifier:@"es"];
    [formatter setDateFormat:@"yyyy"];
    NSString *year = [formatter stringFromDate:date];
    [formatter setDateFormat:@"dd"];
    NSString *day = [formatter stringFromDate:date];
    
    [formatter setDateFormat:@"MM"];
    NSString *monthNumber = [NSString stringWithFormat:@"%@", [formatter stringFromDate:date]];
    NSString *futureString = [NSString stringWithFormat:@"%@-%@-%@", day, monthNumber, year];
    
    [formatter setDateFormat:@"EEEE"];
    NSString *dayName = [formatter stringFromDate:date];
    dayName = [dayName capitalizedString];
     _dayLabel.text = dayName;
    
    [formatter setDateFormat:@"LLL"];
    NSString *monthName = [formatter stringFromDate:date];
    monthName = [monthName capitalizedString];
    _monthDayLabel.text = [NSString stringWithFormat:@"%@ %@", day, monthName];
//    [calendar addSubview:_selectedView];
    
    if ([_datesAllItems containsObject:futureString]) {
        _listDayString = futureString;
        _dateStringSave = futureString;
        _dateSelected = date; // mantener sincronizado el día seleccionado con el filtro de setTableViewInfo
        [workersItems removeAllObjects];
        [self setTableViewInfo];
        [_workerTableView setHidden:NO];

        return YES;
    } else {
        [_workerTableView setHidden:YES];
    }

    return YES;
}

-(BOOL)checkDates {
    if ([_duplicateItems containsObject:_dateStringSave]) {
        return YES;
    } else {
        return NO;
    }
}

#pragma mark - Photo Loading

-(void)bindPhotoForCell:(WorkersListTableViewCell *)cell withVO:(ManagerHolidayVO *)vo {
    // Placeholder por defecto.
    [cell.workersProfileImage setImage:[UIImage imageNamed:@"ic_profile"]];

    NSString *fotoperfil = vo.fotoperfil ?: @"";
    NSString *personId = vo.personId ?: @"";
    // Normalizar "(null)" / "null" / "<null>" que vienen de stringWithFormat:%@, nil.
    if ([fotoperfil isEqualToString:@"(null)"] || [fotoperfil isEqualToString:@"null"] || [fotoperfil isEqualToString:@"<null>"]) {
        fotoperfil = @"";
    }

    // 1) Foto inline como URL → SDWebImage (mismo patrón que código original de esta pantalla).
    if ([fotoperfil hasPrefix:@"http://"] || [fotoperfil hasPrefix:@"https://"]) {
        NSURL *url = [NSURL URLWithString:fotoperfil];
        [cell.workersProfileImage sd_setImageWithURL:url
                                    placeholderImage:[UIImage imageNamed:@"ic_profile"]];
        return;
    }

    // 2) Tenemos personId → usar caché compartido (memoria + disco + WS).
    if (personId.length > 0) {
        EmployeePhotoCache *cache = [EmployeePhotoCache sharedCache];
        if (fotoperfil.length > 0 && ![fotoperfil isEqualToString:@"null"]) {
            [cache storeBase64:fotoperfil forPersonId:personId];
        }
        UIImage *cached = [cache cachedImageForPersonId:personId];
        if (cached) {
            [cell.workersProfileImage setImage:cached];
            return;
        }
        __weak typeof(self) weakSelf = self;
        __weak WorkersListTableViewCell *weakCell = cell;
        [cache imageForPersonId:personId completion:^(UIImage * _Nullable image) {
            if (!image) return;
            typeof(self) strongSelf = weakSelf;
            WorkersListTableViewCell *strongCell = weakCell;
            if (!strongSelf || !strongCell) return;
            NSIndexPath *ip = [strongSelf->_workerTableView indexPathForCell:strongCell];
            if (!ip || ip.section >= (NSInteger)strongSelf->workersItems.count) return;
            ManagerHolidayVO *current = strongSelf->workersItems[ip.section];
            if ([current.personId isEqualToString:personId]) {
                [strongCell.workersProfileImage setImage:image];
            }
        }];
        return;
    }

    // 3) Sólo viene base64 inline (sin personId) → decode directo.
    if (fotoperfil.length > 0 && ![fotoperfil isEqualToString:@"null"]) {
        NSString *b64 = fotoperfil;
        NSRange comma = [b64 rangeOfString:@","];
        if (comma.location != NSNotFound) b64 = [b64 substringFromIndex:comma.location + 1];
        b64 = [[b64 stringByReplacingOccurrencesOfString:@" " withString:@""]
                      stringByReplacingOccurrencesOfString:@"\n" withString:@""];
        NSData *data = [[NSData alloc] initWithBase64EncodedString:b64
                                                           options:NSDataBase64DecodingIgnoreUnknownCharacters];
        UIImage *img = data ? [UIImage imageWithData:data] : nil;
        if (img) {
            [cell.workersProfileImage setImage:img];
        }
    }
}

@end
