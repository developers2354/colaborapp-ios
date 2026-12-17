//
//  DatosPensionIngresosEgresosVO.h
//  KokoTemplate
//
//  Created by Christian Fernandez on 16/08/18.
//  Copyright © 2018 Kokonut. All rights reserved.
//

#import <Foundation/Foundation.h>

@interface DatosPensionIngresosEgresosVO : BaseWSResponseVO

@property(nonatomic, strong) NSString *cdescripcionmovimiento;
@property(nonatomic, strong) NSString *cpercepciondeduccion;
@property(nonatomic, strong) NSNumber *itipomovimiento;
@property(nonatomic, strong) NSString *mimporte;

@end
