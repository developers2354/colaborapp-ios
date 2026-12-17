//
//  WorkerHolidayDatesVO.h
//  KokoTemplate
//
//  Created by Sergio on 7/3/19.
//  Copyright © 2019 Kokonut. All rights reserved.
//

#import "BaseWSResponseVO.h"

NS_ASSUME_NONNULL_BEGIN

@interface WorkerHolidayDatesVO : BaseWSResponseVO

@property (nonatomic, assign) int idu_estatus;
@property (nonatomic, strong) NSString *nom_estatus;
@property (nonatomic, strong) NSString *color;
@property (nonatomic, strong) NSString *colorletra;
@property (nonatomic, strong) NSString *color_marca;
@property (nonatomic, strong) NSString *num_dias;
@property (nonatomic, strong) NSString *fec_ini;
@property (nonatomic, strong) NSString *fec_fin;
@property (nonatomic, assign) long long idu_folio;
@property (nonatomic, assign) int idu_marca;
@property (nonatomic) NSMutableArray*periodos;
@property (nonatomic, strong) NSString *des_comentario;
@property (nonatomic) NSMutableArray*rango_dias;
@property (nonatomic, strong) NSString *subseccion_nombre;
@property (nonatomic, assign) int idu_seccion;
@property (nonatomic, strong) NSString *nombreImagen;
// Vacaciones: fechas reales del periodo (yyyy-MM-dd). Un periodo reagendado puede tener huecos
// (ej. inicio 13 y fin 18 con solo 13 y 18); nil o vacío = todo el rango fec_ini–fec_fin.
// Se llenan a mano con WorkerHolidayWS applyRealDatesFromPeriod:toDatesVO: (Parser ignora arrays).
@property (nonatomic, strong, nullable) NSArray<NSString *> *absenceDates;
// Vacaciones: fechas (yyyy-MM-dd) que son medio día; en los calendarios se pintan solo con borde.
@property (nonatomic, strong, nullable) NSArray<NSString *> *halfDayDates;

@end

NS_ASSUME_NONNULL_END
