//
//  ProfileVO.h
//  KokoTemplate
//
//  Created by Sergio on 7/9/18.
//  Copyright © 2018 Kokonut. All rights reserved.
//

#import "BaseWSResponseVO.h"
#import "SectionsVO.h"

@interface ProfileVO : BaseWSResponseVO

@property (nonatomic, strong) NSString *antiguedad;
@property (nonatomic, strong) NSString *centro;
@property (nonatomic, strong) NSString *ciudad;
@property (nonatomic, strong) NSString *colaborador;
@property (nonatomic, strong) NSString *curp;
@property (nonatomic, strong) NSString *empresa;
@property (nonatomic, assign) int erh;
@property (nonatomic, assign) int esBaja;
@property (nonatomic, assign) int esGte;
@property (nonatomic, assign) int estado;
@property (nonatomic, strong) NSString *fechaIngreso;
@property (nonatomic, assign) int gte;
@property (nonatomic, strong) NSString *nombre;
@property (nonatomic, strong) NSString *nombreCentro;
@property (nonatomic, strong) NSString *nombreCiudad;
@property (nonatomic, strong) NSString *nombreColaborador;
@property (nonatomic, strong) NSString *nombreEmpresa;
@property (nonatomic, strong) NSString *nombreErh;
@property (nonatomic, strong) NSString *nombreGte;
@property (nonatomic, strong) NSString *nombrePuesto;
@property (nonatomic, strong) NSString *nombreRegion;
@property (nonatomic, strong) NSString *nombreSeccion;
@property (nonatomic, strong) NSString *nss;
@property (nonatomic, strong) NSString *puesto;
@property (nonatomic, assign) int region;
@property (nonatomic, strong) NSString *rfc;
@property (nonatomic, strong) NSString *seccion;
@property (nonatomic, strong) NSString *apellidom; // Coincide con JSON
@property (nonatomic, strong) NSString *apellipaterno; 
@property (nonatomic, strong) NSString *apellidop; // Coincide con JSON
@property (nonatomic, strong) NSString *tiponominan; // Coincide con JSON legacy (antes TipoNomina)
@property (nonatomic, strong) NSString *tipoNomina;  // Campo nuevo v2 (camelCase)
@property (nonatomic, strong) NSString *tipoNominaDescripcion;
@property (nonatomic, strong) NSString *correo;
@property (nonatomic, strong) NSString *fotoperfil;    // Campo legacy (solo número de empleado)
@property (nonatomic, strong) NSString *fotoPerfil;    // Campo nuevo v2 (URL completa)
@property (nonatomic, strong) NSString *fechanacimiento; // Campo legacy
@property (nonatomic, strong) NSString *fechaNacimiento; // Campo nuevo v2 (camelCase)
@property (nonatomic, strong) NSString *idestado;       // Campo legacy
@property (nonatomic, strong) NSString *idEstado;       // Campo nuevo v2 (camelCase)
@property (nonatomic, strong) NSString *sexo;
@property (nonatomic, assign) int esSuplente;
@property (nonatomic, assign) int suplente;
@property (nonatomic) NSMutableArray<SectionsVO*>*seccionesApp;
@property (nonatomic, assign) int esFilial;
@property (nonatomic, strong) NSString *token;
@property (nonatomic, strong) NSString *needUpdate;
@end
