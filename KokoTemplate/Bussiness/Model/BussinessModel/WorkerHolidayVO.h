//
//  WorkerHolidayVO.h
//  KokoTemplate
//
//  Created by Sergio on 7/3/19.
//  Copyright © 2019 Kokonut. All rights reserved.
//

#import "BaseWSResponseVO.h"
#import "WorkerHolidayDatesVO.h"

NS_ASSUME_NONNULL_BEGIN

@interface WorkerHolidayVO : BaseWSResponseVO

@property (nonatomic, assign) float num_totalvacaciones;
@property (nonatomic, assign) float num_diasvacaciones;
@property (nonatomic, assign) float num_diasporautorizar;
@property (nonatomic, assign) float num_diasautorizados;
@property (nonatomic, assign) float num_diasagendados;
@property (nonatomic, assign) float num_decision;
@property (nonatomic, assign) float num_decisionanterior;
@property (nonatomic, assign) float num_adicionales;
@property (nonatomic, assign) float num_decisionagregadas;
@property (nonatomic, assign) int clv_mediodia;
@property (nonatomic, strong) NSString *fec_primavacacional;
@property (nonatomic) NSMutableArray<WorkerHolidayDatesVO*>*periodos;
@property (nonatomic, strong) NSString *clv_mensaje;
@property (nonatomic, strong) NSString *des_mensaje;
@property (nonatomic, strong) NSString *des_marca;
@property (nonatomic, assign) float num_adicionalesagregadas;
@property (nonatomic, strong) NSString *fec_ini;
@property (nonatomic, strong) NSString *fec_fin;
@property (nonatomic, strong) NSString *num_dias;
@property (nonatomic, assign) int idu_autorizo;
@property (nonatomic, strong) NSString *des_estatus;
@property (nonatomic, strong) NSString *num_gerente;
@property (nonatomic, strong) NSString *nom_gerente;
@property (nonatomic, strong) NSString *color_gerente;
@property (nonatomic, strong) NSString *color;
@property (nonatomic, strong) NSString *colorletra;
@property (nonatomic, strong) NSString *fec_estatus;
@property (nonatomic, assign) int idu_folio;
@property (nonatomic, strong) NSString *des_comentario;
@property (nonatomic, strong) NSString *des_config;
@property (nonatomic, assign) float num_diasdirectivos;
// true cuando el colaborador es de nómina directivo; controla la fila "Días adicionales por nómina directivo".
@property (nonatomic, assign) BOOL employeeCategory;

@end

NS_ASSUME_NONNULL_END
