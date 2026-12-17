//
//  Colaborador.h
//  KokoTemplate
//
//  Created by Desarrollo Personal Mac_2 on 10/03/25.
//  Copyright © 2025 Kokonut. All rights reserved.
//

#import <Foundation/Foundation.h>

NS_ASSUME_NONNULL_BEGIN

@interface Colaborador : NSObject

+ (instancetype)sharedInstance;
- (void)resetColaborador;
@property (nonatomic, copy) NSString *email;
@property (nonatomic, copy) NSString *employeNumber;
@property (nonatomic, copy) NSString *photoUrl;
@property (nonatomic, copy) NSString *name;
@property (nonatomic, copy) NSString *firstName;
@property (nonatomic, copy) NSString *last_name;
@property (nonatomic, copy) NSString *psw;
@property (nonatomic, copy) NSString *confirmPsw;
@property (nonatomic, copy) NSString *phone;
@property (nonatomic, copy) NSString *token;
@property (nonatomic, copy) NSString *token_user;
@property (nonatomic, copy) NSString *token_bass;
@property (nonatomic, copy) NSString *provider;
@property (nonatomic, copy) NSString *provider_token;
@property (nonatomic, copy) NSString *provider_user_id;
@property (nonatomic, copy) NSString *apellidomaterno;
@property (nonatomic, copy) NSString *apellidopaterno;
@property (nonatomic, copy) NSString *apellidop;
@property (nonatomic, copy) NSString *nombrecolaborador;
@property (nonatomic, copy) NSString *descripcionpuesto;
@property (nonatomic, copy) NSString *fechanacimiento;
@property (nonatomic, copy) NSString *nombre;
@property (nonatomic, copy) NSString *numerocentro;
@property (nonatomic, copy) NSString *numeroempleado;
@property (nonatomic, copy) NSString *Puesto;
@property (nonatomic, copy) NSString *NombrePuesto;
@property (nonatomic, copy) NSString *sexo;
@property (nonatomic, copy) NSString *Gte;
@property (nonatomic, copy) NSString *Suplente;
@property (nonatomic, copy) NSString *id_dispositivo;
@property (nonatomic, copy) NSString *tokenFirebase;
@property (nonatomic, copy) NSString *token_Bass_Date;
@property (nonatomic, copy) NSString *tokenDate;
@property (nonatomic, copy) NSString *Nss;
@property (nonatomic, copy) NSString *Curp;
@property(nonatomic) bool beneficiosDesdeMenu;
@property (nonatomic, assign) int cliente;
@property (nonatomic, assign) int estado;
@property (nonatomic, assign) int ciudad;
@property (nonatomic, assign) int seccion;
@property (nonatomic, assign) int region;
@property (nonatomic, assign) int EsGte;
@property (nonatomic, assign) int EsSuplente;
@property (nonatomic, assign) int EsFilial;
@property (nonatomic, assign) int Centro;
@property (nonatomic, copy) NSString *userTopicCentro;
@property (nonatomic, copy) NSString *userTopicCiudad;
@property (nonatomic, copy) NSString *userTopicRegion;
@property (nonatomic, copy) NSString *userTopicSeccion;
@property (nonatomic, assign) int empresa;

@end

NS_ASSUME_NONNULL_END
