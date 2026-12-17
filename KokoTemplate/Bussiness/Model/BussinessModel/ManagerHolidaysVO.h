//
//  ManagerHolidaysVO.h
//  KokoTemplate
//
//  Created by Sergio on 7/16/19.
//  Copyright © 2019 Kokonut. All rights reserved.
//

#import "BaseWSResponseVO.h"
#import "ManagerHolidaysLapse.h"

NS_ASSUME_NONNULL_BEGIN

@interface ManagerHolidaysVO : BaseWSResponseVO

@property (nonatomic, assign) float num_diasvacaciones;
@property (nonatomic, assign) float num_diasporautorizar;
@property (nonatomic, assign) float num_diasautorizados;
@property (nonatomic, assign) float num_decision;
@property (nonatomic, assign) float num_decisionanterior;
@property (nonatomic, assign) float num_adicionales;
@property (nonatomic, assign) float num_adicionalesagregadas;
@property (nonatomic, assign) int clv_mediodia;
@property (nonatomic, strong) NSString *fec_primavacacional;
@property (nonatomic) NSMutableArray<ManagerHolidaysLapse*>*periodos;
@property (nonatomic, strong) NSString *clv_mensaje;
@property (nonatomic, strong) NSString *des_mensaje;

@end

NS_ASSUME_NONNULL_END
