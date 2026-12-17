//
//  FechasAguinaldoVO.h
//  KokoTemplate
//
//  Created by Christian Fernandez on 09/08/18.
//  Copyright © 2018 Kokonut. All rights reserved.
//

#import <Foundation/Foundation.h>

@interface FechasAguinaldoVO : BaseWSResponseVO


@property(nonatomic, strong) NSNumber *bloque;
@property(nonatomic, strong) NSString *descripcionmovimiento;
@property(nonatomic, strong) NSNumber *empresa;
@property(nonatomic, strong) NSString *fechanomina;
@property(nonatomic, strong) NSString *importe;
@property(nonatomic, strong) NSString *importe2;
@property(nonatomic, strong) NSNumber *numemp;
@property(nonatomic, strong) NSNumber *orden;
@property(nonatomic, strong) NSString *percepciondeduccion;
@property(nonatomic, strong) NSString *tipomovimiento;
@property(nonatomic, strong) NSNumber *totalapagar;
@property(nonatomic, strong) NSString *totalapagar2;
@end
