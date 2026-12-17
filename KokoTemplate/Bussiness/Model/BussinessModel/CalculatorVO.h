//
//  CalculatorVO.h
//  KokoTemplate
//
//  Created by Sergio on 04/07/23.
//  Copyright © 2023 Kokonut. All rights reserved.
//

#import "BaseWSResponseVO.h"

FOUNDATION_EXPORT BOOL tieneSaldoAER10;
FOUNDATION_EXPORT BOOL tieneSaldoAER60;

@interface CalculatorVO : BaseWSResponseVO

@property (nonatomic, strong) NSString *Antiguedad;
@property (nonatomic, strong) NSString *FechaCorte;
@property (nonatomic, strong) NSString *FechaNacimiento;
@property (nonatomic, assign) float MesesAcumulables;
@property (nonatomic, assign) float SalarioBase;
@property (nonatomic, assign) int TipoNomina;
@property (nonatomic, strong) NSString *imp_aer;
@property (nonatomic, strong) NSString *imp_aer60;
@property (nonatomic, strong) NSString *imp_aportacionesadicionales;
@property (nonatomic, strong) NSString *imp_aportacionesordinarias;
@property (nonatomic, strong) NSString *imp_aportemensual;
@property (nonatomic, strong) NSString *imp_fondodeahorro;
@property (nonatomic, strong) NSString *imp_salariomensual;
@property (nonatomic, assign) NSString * semanasCotizadas;
@property (nonatomic, strong) NSString * saldoAfore;
@property (nonatomic, strong) NSString * saldoAhorro;
@property (nonatomic) BOOL infonavitVigente;
@property (nonatomic, strong) NSString * saldoInfonavit;
@property (nonatomic, strong) NSString *edad;
@property (nonatomic, assign) int ageNumber;
@property (nonatomic, assign) int ageRetire;
@property (nonatomic, strong) NSString *percentageValue;

//Calculo final

@property (nonatomic, strong) NSString *aportacionOrdinaria;
@property (nonatomic, strong) NSString *aportacionVoluntaria;
@property (nonatomic, strong) NSString *fondoAhorro;
@property (nonatomic, strong) NSString *fondoAhorroCapital;
@property (nonatomic, strong) NSString *fondoAhorroInteres;
@property (nonatomic, strong) NSString *cajaAhorro;
@property (nonatomic, strong) NSString *cajaAhorroCapital;
@property (nonatomic, strong) NSString *cajaAhorroInteres;
@property (nonatomic, strong) NSString *saldoAER1;
@property (nonatomic, strong) NSString *saldoAER2;
@property (nonatomic, strong) NSString *pension3Meses;
@property (nonatomic, strong) NSString *antiguedadRetiro;
@property (nonatomic, strong) NSString *edadRetiro;
@property (nonatomic, strong) NSString *prcIMSS;
@property (nonatomic, strong) NSString *prcRetiro;
@property (nonatomic, strong) NSString *saldoAcumuladoPension;
@property (nonatomic, strong) NSString *semanasCotizadasString;
@property (nonatomic, assign) BOOL tieneBeneficioRetiro;

@end
