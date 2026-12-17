//
//  Colaborador.m
//  KokoTemplate
//
//  Created by Desarrollo Personal Mac_2 on 10/03/25.
//         bvv Copyright © 2025 Kokonut. All rights reserved.
//

#import "Colaborador.h"

@implementation Colaborador

+ (instancetype)sharedInstance {
    static Colaborador *sharedInstance = nil;
    static dispatch_once_t onceToken;
    dispatch_once(&onceToken, ^{
        sharedInstance = [[self alloc] init];
        // Inicializar propiedades con valores por defecto si es necesario
        sharedInstance.email = @"";
        sharedInstance.employeNumber = @"";
        sharedInstance.photoUrl = @"";
        sharedInstance.name = @"";
        sharedInstance.firstName = @"";
        sharedInstance.last_name = @"";
        sharedInstance.phone = @"";
        sharedInstance.token = @"";
        sharedInstance.token_user = @"";
        sharedInstance.provider = @"";
        sharedInstance.provider_token = @"";
        sharedInstance.provider_user_id = @"";
        sharedInstance.apellidomaterno = @"";
        sharedInstance.apellidopaterno = @"";
        sharedInstance.apellidop = @"";
        sharedInstance.nombrecolaborador = @"";
        sharedInstance.descripcionpuesto = @"";
        sharedInstance.fechanacimiento = @"";
        sharedInstance.nombre = @"";
        sharedInstance.numerocentro = @"";
        sharedInstance.numeroempleado = @"";
        sharedInstance.Puesto = @"";
        sharedInstance.NombrePuesto = @"";
        sharedInstance.sexo = @"";
        sharedInstance.Gte = @"";
        sharedInstance.Suplente = @"";
        sharedInstance.id_dispositivo = @"";
        sharedInstance.tokenFirebase = @"";
        sharedInstance.Nss = @"";
        sharedInstance.Curp = @"";
        sharedInstance.cliente = -1;
        sharedInstance.estado = -1;
        sharedInstance.ciudad = -1;
        sharedInstance.seccion = -1;
        sharedInstance.region = -1;
        sharedInstance.EsGte = -1;
        sharedInstance.EsSuplente = -1;
        sharedInstance.EsFilial = -1;
        sharedInstance.Centro = -1;
        sharedInstance.beneficiosDesdeMenu = false;
        sharedInstance.userTopicCentro = @"";
        sharedInstance.userTopicCiudad = @"";
        sharedInstance.userTopicRegion = @"";
        sharedInstance.userTopicSeccion = @"";
        sharedInstance.empresa = -1;
    });
    return sharedInstance;
}
-(void)resetColaborador{
    self.email = @"";
    self.employeNumber = @"";
    self.photoUrl = @"";
    self.name = @"";
    self.firstName = @"";
    self.last_name = @"";
    self.phone = @"";
    self.token = nil;
    self.token_user = nil;
    self.provider = @"";
    self.provider_token = @"";
    self.provider_user_id = @"";
    self.apellidomaterno = @"";
    self.apellidopaterno = @"";
    self.apellidop = @"";
    self.nombrecolaborador = @"";
    self.descripcionpuesto = @"";
    self.fechanacimiento = @"";
    self.nombre = @"";
    self.numerocentro = @"";
    self.numeroempleado = @"";
    self.Puesto = @"";
    self.NombrePuesto = @"";
    self.sexo = @"";
    self.Gte = @"";
    self.Suplente = @"";
    self.id_dispositivo = @"";
    self.tokenFirebase = @"";
    self.Nss = @"";
    self.Curp = @"";
    self.cliente = -1;
    self.estado = -1;
    self.ciudad = -1;
    self.seccion = -1;
    self.region = -1;
    self.EsGte = -1;
    self.EsSuplente = -1;
    self.EsFilial = -1;
    self.Centro = -1;
    self.beneficiosDesdeMenu = false;
    self.userTopicCentro = @"";
    self.userTopicCiudad = @"";
    self.userTopicRegion = @"";
    self.userTopicSeccion = @"";
    self.empresa = -1;
}
@end
