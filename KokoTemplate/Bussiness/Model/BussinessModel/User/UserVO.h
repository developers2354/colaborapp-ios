//
//  UserVO.h
//  KokoTemplate
//
//  Created by Christian on 17/11/17.
//  Copyright © 2017 Kokonut. All rights reserved.
//

#import <Foundation/Foundation.h>

@interface UserVO : BaseWSResponseVO

@property(nonatomic, strong) NSString *email;
@property(nonatomic, strong) NSString *employeNumber;
@property(nonatomic, strong) NSString* photoUrl;
@property(nonatomic, strong) NSString *name;
@property(nonatomic, strong) NSString *firstName;
@property(nonatomic, strong) NSString *last_name;
@property(nonatomic, strong) NSString *psw;
@property(nonatomic, strong) NSString *confirmPsw;
@property(nonatomic, strong) NSString *phone;
@property(nonatomic, strong) NSData *imageData;
@property(nonatomic, strong) NSString *token;
@property(nonatomic, strong) NSString *token_user;
@property(nonatomic, strong) NSString *token_bass;
@property(nonatomic, strong) NSString *provider;
@property(nonatomic, strong) NSString *provider_token;
@property(nonatomic, strong) NSString *provider_user_id;
@property(nonatomic) BOOL check_if_register;
@property(nonatomic, strong) NSString *apellidomaterno;
@property(nonatomic, strong) NSString *apellidopaterno;
@property(nonatomic, strong) NSString *apellidop;
@property(nonatomic, strong) NSString *nombreColaborador;
@property(nonatomic, strong) NSString *descripcionpuesto;
@property(nonatomic, strong) NSString *fechanacimiento;
@property(nonatomic, strong) NSString *nombre;
@property(nonatomic, strong) NSString *numerocentro;
@property(nonatomic, strong) NSString *numeroempleado;
@property(nonatomic, strong) NSString *Puesto;
@property(nonatomic, strong) NSString *NombrePuesto;
@property(nonatomic, strong) NSString *sexo;
@property(nonatomic) int cliente;
@property(nonatomic) int EsGte;
@property(nonatomic) int EsSuplente;
@property(nonatomic, strong) NSString *Gte;
@property(nonatomic, strong) NSString *Suplente;
@property(nonatomic, strong) NSString *id_dispositivo;
@property(nonatomic) int tipoCliente;
@property(nonatomic) int estado;
@property(nonatomic) int Centro;
@property(nonatomic) int ciudad;
@property(nonatomic) int region;
@property(nonatomic) int seccion;
@property(nonatomic) bool beneficiosDesdeMenu;
@property(nonatomic, strong) NSString *tokenFirebase;
@property(nonatomic, strong) NSString *token_Bass_Date;
@property(nonatomic, strong) NSString *tokenDate;
@property(nonatomic) int EsFilial;
@property(nonatomic, strong) NSString *Nss;
@property(nonatomic, strong) NSString *Curp;
@property(nonatomic) int empresa;



//Fetch Config
@property (nonatomic, assign) BOOL profileEnabled;

@end
