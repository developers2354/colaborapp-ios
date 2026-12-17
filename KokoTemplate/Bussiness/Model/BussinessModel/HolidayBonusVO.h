//
//  HolidayBonusVO.h
//  KokoTemplate
//
//  Created by Sergio on 08/01/21.
//  Copyright © 2021 Kokonut. All rights reserved.
//

#import "BaseWSResponseVO.h"

@interface HolidayBonusVO : BaseWSResponseVO

@property (nonatomic, strong) NSString *nom_mes;
@property (nonatomic, strong) NSString *fec_diames1;
@property (nonatomic, strong) NSString *fec_diames2;
@property (nonatomic, strong) NSString *fec_quincena1;
@property (nonatomic, strong) NSString *fec_quincena2;
@property (nonatomic, strong) NSString *fec_primavacacional;
@property (nonatomic, strong) NSString *fec_diaprimavacacional;
@property (nonatomic, strong) NSString *des_periodo;

@end
