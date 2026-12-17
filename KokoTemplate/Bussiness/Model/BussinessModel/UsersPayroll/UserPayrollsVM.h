//
//  UserPayrollsVM.h
//  KokoTemplate
//
//  Created by Christian Fernandez on 09/08/18.
//  Copyright © 2018 Kokonut. All rights reserved.
//

#import <Foundation/Foundation.h>

@interface UserPayrollsVM : BaseWSResponseVO

@property(nonatomic, strong) NSString* clv_rfc;
@property(nonatomic, strong) NSString* nom_beneficiario;
@property(nonatomic) NSInteger num_beneficiario;

// Array para solo las opciones de menu
@property(nonatomic, strong) NSMutableArray* serviceMenuData;

@property(nonatomic, strong) NSMutableArray* fechaCorteCuenta;
@property(nonatomic, strong) NSMutableArray* fechaGasolina;
@property(nonatomic, strong) NSMutableArray* fechaAguinaldo;
@property(nonatomic, strong) NSMutableArray* fechaUtilidades;
@property(nonatomic, strong) NSMutableArray* fechaNominas;
@property(nonatomic, strong) NSMutableArray* fechaPensiones;


@end
