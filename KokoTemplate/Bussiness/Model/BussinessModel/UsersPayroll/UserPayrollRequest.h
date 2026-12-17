//
//  UserPayrollRequest.h
//  KokoTemplate
//
//  Created by Christian Fernandez on 15/08/18.
//  Copyright © 2018 Kokonut. All rights reserved.
//

#import <Foundation/Foundation.h>

@interface UserPayrollRequest : NSObject

@property (nonatomic, strong) NSString *num_empleado;
@property (nonatomic, strong) NSString *correo;
@property (nonatomic, strong) NSNumber *tipo_Constancia;
@property (nonatomic, strong) NSNumber *solicitud;
@property (nonatomic, strong) NSString *opcionEnvio;
@property (nonatomic, strong) NSString *fecha;
@property (nonatomic, strong) NSMutableDictionary *datos;

@end
