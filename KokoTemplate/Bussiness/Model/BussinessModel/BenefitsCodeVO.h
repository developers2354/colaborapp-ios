//
//  BenefitsCodeVO.h
//  KokoTemplate
//
//  Created by Sergio on 29/06/21.
//  Copyright © 2021 Kokonut. All rights reserved.
//

#import "BaseWSResponseVO.h"

@interface BenefitsCodeVO : BaseWSResponseVO

@property (nonatomic, strong) NSString *descuento;
@property (nonatomic, strong) NSString *empresa;
@property (nonatomic, strong) NSString *nota;
@property (nonatomic, assign) int numDuraciondescuento;
@property (nonatomic, assign) int opcDescApp;
@property (nonatomic, strong) NSString *requisitos;
@property (nonatomic, strong) NSString *telefono;

@end
