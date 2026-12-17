//
//  SimplePersistance.m
//  KokoTemplate
//
//  Created by Christian on 17/11/17.
//  Copyright © 2017 Kokonut. All rights reserved.
//

#import "SimplePersistance.h"


@implementation SimplePersistance

#pragma mark - Colaborador
+(void) setColaborador:(ProfileVO*)profileNewVO{
    Colaborador *colaborador = [Colaborador sharedInstance];
    NSString *firstName;
    if ([profileNewVO.nombreColaborador containsString:@" "]) {
        NSArray *items = [profileNewVO.nombreColaborador componentsSeparatedByString:@" "];
        firstName = [NSString stringWithFormat:@"%@", items[0]];
        firstName = [firstName capitalizedString];
    }else {
        firstName = profileNewVO.nombreColaborador;
        firstName = [firstName capitalizedString];
    }
    colaborador.nombre = firstName;
    colaborador.apellidop = [NSString stringWithFormat:@"%@", profileNewVO.apellidop];
    colaborador.nombrecolaborador = [NSString stringWithFormat:@"%@", profileNewVO.nombreColaborador];
    colaborador.email = [NSString stringWithFormat:@"%@",profileNewVO.correo];
    colaborador.token =profileNewVO.token;
    colaborador.NombrePuesto = profileNewVO.nombrePuesto;
    colaborador.Puesto = profileNewVO.puesto;
    NSString *gerente = [NSString stringWithFormat:@"%d",profileNewVO.gte];
    colaborador.Gte = gerente;
    NSString *suplente = [NSString stringWithFormat:@"%d",profileNewVO.suplente];
    colaborador.Suplente = suplente;
    colaborador.name = [profileNewVO.nombre capitalizedString];
    colaborador.Nss = profileNewVO.nss;
    colaborador.Curp = profileNewVO.curp;
    // v2: fotoPerfil trae la URL completa; legacy: fotoperfil traía solo el número de empleado
    NSString *photoUrl = profileNewVO.fotoPerfil;
    if (photoUrl == nil || [photoUrl isEqualToString:@"<null>"] || photoUrl.length == 0) {
        photoUrl = profileNewVO.fotoperfil; // fallback al campo legacy
    }
    colaborador.photoUrl = photoUrl;
    colaborador.cliente = [profileNewVO.colaborador intValue];
    colaborador.estado = profileNewVO.estado;
    colaborador.ciudad = [profileNewVO.ciudad intValue];
    colaborador.seccion = [profileNewVO.seccion intValue];
    colaborador.region = profileNewVO.region;
    colaborador.EsGte = profileNewVO.esGte;
    colaborador.EsSuplente = profileNewVO.esSuplente;
    colaborador.EsFilial = profileNewVO.esFilial;
    colaborador.Centro = [profileNewVO.centro intValue];
    colaborador.empresa = [profileNewVO.empresa intValue];
}
+(void)resetColaborador{
    [[Colaborador sharedInstance] resetColaborador];
    
    NSUserDefaults *defaults = [NSUserDefaults standardUserDefaults];
    [defaults removeObjectForKey:SESSION_TOKEN];
    [defaults synchronize];
    NSLog(@"Se resetearon los datos");
}

+(void) setBeneficiosDesdeMenu:(Boolean)bdm{
    [Colaborador sharedInstance].beneficiosDesdeMenu = bdm;
}

#pragma mark - User
+(void) SaveUser:(UserVO *)user{
    
    NSUserDefaults *defaults = [NSUserDefaults standardUserDefaults];
    if(user.email != nil && ![user.email isEqualToString:@"<null>"])
        [defaults setValue:user.email forKey:@"email"];
    if(user.photoUrl != nil && ![user.photoUrl isEqualToString:@"<null>"])
        [defaults setValue:user.photoUrl forKey:@"photoUrl"];
    if(user.imageData != nil && ![user.imageData isEqual:[NSNull null]])
        [defaults setValue:user.imageData forKey:@"imageData"];
    if(user.nombre != nil && ![user.nombre isEqualToString:@"<null>"])
        [defaults setValue:user.nombre forKey:@"name"];
    if(user.name != nil && ![user.name isEqualToString:@"<null>"])
        [defaults setValue:user.name forKey:@"fullName"];
    if(user.firstName != nil && ![user.firstName isEqualToString:@"<null>"])
        [defaults setValue:user.firstName forKey:@"firstName"];
    if(user.last_name != nil && ![user.last_name isEqualToString:@"<null>"])
        [defaults setValue:user.last_name forKey:@"lastName"];
    if(user.token != nil && ![user.token isEqualToString:@"<null>"])
        [defaults setValue:user.token forKey:SESSION_TOKEN];
    if(user.token_user != nil && ![user.token_user isEqualToString:@"<null>"])
        [defaults setValue:user.token_user forKey:@"token_user"];
    if(user.token_bass != nil && ![user.token_bass isEqualToString:@"<null>"])
            [defaults setValue:user.token_bass forKey:@"token_bass"];
    if(user.tokenFirebase != nil && ![user.tokenFirebase isEqualToString:@"<null>"])
        [defaults setObject:user.tokenFirebase forKey:@"tokenFirebase"];
    if(user.tokenDate != nil && ![user.tokenDate isEqualToString:@"<null>"])
        [defaults setObject:user.tokenDate forKey:@"tokenDate"];
    if(user.token_Bass_Date != nil && ![user.token_Bass_Date isEqualToString:@"<null>"])
            [defaults setObject:user.token_Bass_Date forKey:@"token_Bass_Date"];
    if(user.cliente > 0) {
        [defaults setObject:[NSNumber numberWithInt:user.cliente] forKey:@"cliente"];
    }
    
    if(user.Puesto != nil && ![user.Puesto isEqualToString:@"<null>"])
        [defaults setValue:user.Puesto forKey:@"puestoNumber"];
    
    if(user.NombrePuesto != nil && ![user.NombrePuesto isEqualToString:@"<null>"])
        [defaults setValue:user.NombrePuesto forKey:@"nombrePuesto"];
    
    if(user.Nss != nil && ![user.Nss isEqualToString:@"<null>"])
        [defaults setValue:user.Nss forKey:@"Nss"];
    
    if(user.Curp != nil && ![user.Curp isEqualToString:@"<null>"])
        [defaults setValue:user.Curp forKey:@"Curp"];
    
    [defaults setObject:[NSNumber numberWithInt:user.Centro] forKey:@"centroNumber"];
    
    [defaults setObject:[NSNumber numberWithInt:user.tipoCliente] forKey:@"tipoCliente"];
    
    [defaults setObject:[NSNumber numberWithInt:user.estado] forKey:@"userEstado"];
    [defaults setObject:[NSNumber numberWithInt:user.ciudad] forKey:@"userCiudad"];
    [defaults setObject:[NSNumber numberWithInt:user.region] forKey:@"userRegion"];
    [defaults setObject:[NSNumber numberWithInt:user.seccion] forKey:@"userSeccion"];
    
    

    
    NSNumber *numberGte = [NSNumber numberWithInteger:user.EsGte];
    NSNumber *numberSup = [NSNumber numberWithInteger:user.EsSuplente];
    NSNumber *numberFil = [NSNumber numberWithInteger:user.EsFilial];
    
    if (numberGte != nil && numberGte != 0) {
        [defaults setObject:[NSNumber numberWithInt:user.EsGte] forKey:@"gerente"];
    }
    
    if (numberSup != nil && numberSup != 0) {
        [defaults setObject:[NSNumber numberWithInt:user.EsSuplente] forKey:@"suplente"];
    }
    
    if (numberFil != nil && numberFil != 0) {
        [defaults setObject:[NSNumber numberWithInt:user.EsFilial] forKey:@"filial"];
    }
    
    if(user.Gte != nil && ![user.Gte isEqualToString:@"<null>"])
        [defaults setValue:user.Gte forKey:@"gerenteNumber"];
    
    if(user.Suplente != nil && ![user.Suplente isEqualToString:@"<null>"])
        [defaults setValue:user.Suplente forKey:@"suplenteNumber"];
    
    [defaults setBool:user.beneficiosDesdeMenu forKey:@"beneficiosDesdeMenu"];
    
    [defaults synchronize];
}

+(UserVO*) GetUserInfo{
    UserVO *u = [[UserVO alloc] init];
    Colaborador *colaborador = [Colaborador sharedInstance];
    u.email = colaborador.email ;
    u.photoUrl = colaborador.photoUrl ;
    u.imageData = [[NSData alloc] init];
    u.name = colaborador.nombre ;
    u.nombre = colaborador.name ;
    u.firstName = colaborador.firstName ;
    u.last_name = colaborador.last_name;
    u.token = colaborador.token ;
    u.token_user = colaborador.token_user ;
    u.tokenFirebase = colaborador.tokenFirebase ;
    u.cliente = colaborador.cliente ;
    u.Puesto = colaborador.Puesto ;
    u.NombrePuesto = colaborador.NombrePuesto ;
    u.Nss = colaborador.Nss ;
    u.Curp = colaborador.Curp ;
    u.Centro = colaborador.Centro;
   // u.tipoCliente = colaborador.tipoCliente ;
    u.estado = colaborador.estado ;
    u.ciudad = colaborador.ciudad ;
    u.region = colaborador.region ;
    u.seccion = colaborador.seccion ;
    u.EsGte = colaborador.EsGte ;
    u.EsSuplente = colaborador.EsSuplente ;
    u.EsFilial = colaborador.EsFilial ;
    u.Gte = colaborador.Gte ;
    u.Suplente = colaborador.Suplente ;
    u.beneficiosDesdeMenu = colaborador.beneficiosDesdeMenu ;
    u.empresa = colaborador.empresa;
    u.apellidop = colaborador.apellidop;
    u.nombreColaborador = colaborador.nombrecolaborador;
    // para el manejo de topicos
    return u;
}



#pragma mark - Session Token
+(void) setToken:(NSString*)token{
    [Colaborador sharedInstance].token = token;
    NSUserDefaults *defaults = [NSUserDefaults standardUserDefaults];
    [defaults setObject:token forKey:SESSION_TOKEN];
    [defaults synchronize];
}

+(void) setTokenFirebase:(NSString*)token{
    [Colaborador sharedInstance].tokenFirebase = token;
    if (token.length > 0) {
        NSUserDefaults *defaults = [NSUserDefaults standardUserDefaults];
        [defaults setObject:token forKey:@"tokenFirebase"];
        [defaults setObject:token forKey:@"firebaseID"];
        [defaults synchronize];
    }
}

+(NSString*) getTokenFirebase {
    NSString *token = [Colaborador sharedInstance].tokenFirebase;
    if (token.length > 0 && ![token isEqualToString:@"<null>"] && ![token isEqualToString:@"(null)"]) {
        return token;
    }
    NSUserDefaults *defaults = [NSUserDefaults standardUserDefaults];
    NSString *fromDefaults = [defaults stringForKey:@"tokenFirebase"];
    if (fromDefaults.length == 0) fromDefaults = [defaults stringForKey:@"firebaseID"];
    return fromDefaults ?: @"";
}

+(void)saveTokenUser:(NSString*)token
{
    NSUserDefaults *defaults = [NSUserDefaults standardUserDefaults];
    [defaults setObject:token forKey:SESSION_TOKEN];
    [defaults synchronize];
}
+(NSString*)getTokenUser
{
    NSUserDefaults *defaults = [NSUserDefaults standardUserDefaults];
    return [defaults objectForKey:SESSION_TOKEN];
}

+(void)deleteToken
{
    NSUserDefaults *defaults = [NSUserDefaults standardUserDefaults];
    [defaults removeObjectForKey:SESSION_TOKEN];
    [defaults synchronize];
    
    [Colaborador sharedInstance].tokenFirebase = nil;
    
    NSLog(@"Token eliminado de la persistencia");
}

// Get token type
+(NSString*)getTokenType{
    NSUserDefaults *defaults = [NSUserDefaults standardUserDefaults];
    return [defaults objectForKey:@"token_type"];
}

// Get Refresh Token
+(NSString*)getRefreshToken
{
    NSUserDefaults *defaults = [NSUserDefaults standardUserDefaults];
    return [defaults objectForKey:@"refresh_token"];
}

+(void)deleteRefreshToken
{
    NSUserDefaults *defaults = [NSUserDefaults standardUserDefaults];
    [defaults removeObjectForKey:@"refresh_token"];
    [defaults synchronize];
}

#pragma mark - Topicos Configs

+(void)saveTopics:(NSString*)topic tipo:(int)tipo
{
    NSUserDefaults *defaults = [NSUserDefaults standardUserDefaults];
    switch (tipo) {
        case 1:
            [defaults setObject: topic forKey:@"userTopicCentro"];
            break;
        case 2:
            [defaults setObject: topic forKey:@"userTopicCiudad"];
            break;
        case 3:
            [defaults setObject: topic forKey:@"userTopicRegion"];
            break;
        case 4:
            [defaults setObject: topic forKey:@"userTopicSeccion"];  
            break;
        default:
            NSLog(@"Tipo inválido");
    }
    [defaults synchronize];
}


#pragma mark - Fetch Config

+(UserVO*) GetAppConfig {
    UserVO *user = [[UserVO alloc] init];
    NSUserDefaults *defaults = [NSUserDefaults standardUserDefaults];
    user.profileEnabled = [defaults boolForKey:@"profileEnabled"];
    return user;
}

+(void) SaveLegals:(NSMutableArray *)legalArray {
    NSUserDefaults *defaults = [NSUserDefaults standardUserDefaults];
    [defaults setObject: legalArray forKey:@"legalArray"];
    [defaults synchronize];
}

+(NSMutableArray*) GetLegals {
    NSMutableArray *legals = [[NSMutableArray alloc] init];
    NSUserDefaults *defaults = [NSUserDefaults standardUserDefaults];
    legals = [defaults objectForKey:@"legalArray"];
    return  legals;
}

@end
