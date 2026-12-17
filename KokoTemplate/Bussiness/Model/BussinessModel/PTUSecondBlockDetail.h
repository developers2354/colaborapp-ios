//
//  PTUSecondBlockDetail.h
//  KokoTemplate
//
//  Created by Sergio on 10/5/18.
//  Copyright © 2018 Kokonut. All rights reserved.
//

#import "BaseWSResponseVO.h"

NS_ASSUME_NONNULL_BEGIN

@interface PTUSecondBlockDetail : BaseWSResponseVO

@property (nonatomic, assign) int bloque;
@property (nonatomic, strong) NSString *descripcionmovimiento;
@property (nonatomic, assign) int empresa;
@property (nonatomic, strong) NSString *fechanomina;
@property (nonatomic, strong) NSString *importe;
@property (nonatomic, strong) NSString *importe2;
@property (nonatomic, assign) int numemp;
@property (nonatomic, assign) int orden;
@property (nonatomic, strong) NSString *percepciondeduccion;
@property (nonatomic, assign) int tipomovimiento;

@end

NS_ASSUME_NONNULL_END
