//
//  RealmInitialConfig.m
//  KokoTemplate
//
//  Created by Uriel on 18/03/20.
//  Copyright © 2020 Kokonut. All rights reserved.
//

#import "RealmInitialConfig.h"
#import "KokoTemplate-Swift.h"

@implementation RealmInitialConfig

+(NSMutableArray*)byUser:(UserVO*)user {
  NSMutableArray *servicesArray = [[NSMutableArray alloc]init];
  
    RealmFacade *rlm = [RealmFacade sharedInstance];
      //Service array on realm
    NSArray *getSections = [rlm getUserSections];
      //DASHBOARD SAVED ARRAY
    NSString *userMail = user.email;
    NSArray *userConfiguredItems = [rlm getDashboardUserOrder:userMail];
    NSString *checkModule = [NSString stringWithFormat:@"%@", [[NSUserDefaults standardUserDefaults] stringForKey:@"BLOCK_STAYHOME"]];
    NSString *checkModuleQR = [NSString stringWithFormat:@"%@", [[NSUserDefaults standardUserDefaults] stringForKey:@"BLOCK_QR"]];
    NSString *checkModuleCovid = [NSString stringWithFormat:@"%@", [[NSUserDefaults standardUserDefaults] stringForKey:@"BLOCK_COVID_SURVEY"]];
    NSString *checkModuleWheater = [NSString stringWithFormat:@"%@", [[NSUserDefaults standardUserDefaults] stringForKey:@"BLOCK_WHEATER"]];
    NSString *checkModuleVacant = [NSString stringWithFormat:@"%@", [[NSUserDefaults standardUserDefaults] stringForKey:@"BLOCK_VACANT"]];
    NSString *checkModuleCalculator = [NSString stringWithFormat:@"%@", [[NSUserDefaults standardUserDefaults] stringForKey:@"BLOCK_CALCULATOR"]];
    NSString *checkModulelineaDenuncia = [NSString stringWithFormat:@"%@", [[NSUserDefaults standardUserDefaults] stringForKey:@"BLOCK_LINEA_DE_DENUNCIA"]];
    
    NSString *checkModuleFondo = [NSString stringWithFormat:@"%@", [[NSUserDefaults standardUserDefaults] stringForKey:@"BLOCK_SAVINGS"]];
    NSString *checkModuleNomina = [NSString stringWithFormat:@"%@", [[NSUserDefaults standardUserDefaults] stringForKey:@"BLOCK_PAYSHEET"]];
    NSString *checkModuleCartasLaborales = [NSString stringWithFormat:@"%@", [[NSUserDefaults standardUserDefaults] stringForKey:@"BLOCK_CARTASCONFIG"]];
    NSString *checkModuleBeneficios = [NSString stringWithFormat:@"%@", [[NSUserDefaults standardUserDefaults] stringForKey:@"BLOCK_BENEFICIOS"]];
    NSString *checkModuleVisionarios = [NSString stringWithFormat:@"%@", [[NSUserDefaults standardUserDefaults] stringForKey:@"BLOCK_VISIONARIOS"]];
    NSString *checkModuleComunicados = [NSString stringWithFormat:@"%@", [[NSUserDefaults standardUserDefaults] stringForKey:@"BLOCK_COMUNICADOS"]];
    NSString *checkModuleGastosDeViaje = [NSString stringWithFormat:@"%@", [[NSUserDefaults standardUserDefaults] stringForKey:@"BLOCK_TRAVEL_EXPENSES"]];
    NSString *checkModuleVacaciones = [NSString stringWithFormat:@"%@", [[NSUserDefaults standardUserDefaults] stringForKey:@"BLOCK_HOLIDAYS"]];
    NSString *checkModuleUniversidad = [NSString stringWithFormat:@"%@", [[NSUserDefaults standardUserDefaults] stringForKey:@"BLOCK_COLLAGE"]];
    NSString *checkModuleIne = [NSString stringWithFormat:@"%@", [[NSUserDefaults standardUserDefaults] stringForKey:@"BLOCK_INE"]];
    NSString *checkModuleCoCrea = [NSString stringWithFormat:@"%@", [[NSUserDefaults standardUserDefaults] stringForKey:@"BLOCK_COCREA"]];
    NSString *checkModuleCelula = [NSString stringWithFormat:@"%@", [[NSUserDefaults standardUserDefaults] stringForKey:@"BLOCK_CELULA_ICON"]];
    NSString *checkModuleBienestarDeeplink = [NSString stringWithFormat:@"%@", [[NSUserDefaults standardUserDefaults] stringForKey:@"BLOCK_BIENESTAR_INTEGRAL"]];
    NSString *checkGafeteDigital = [NSString stringWithFormat:@"%@", [[NSUserDefaults standardUserDefaults] stringForKey:@"BLOCK_BADGE"]];

 

    
    int valueFilial = (int)[SimplePersistance GetUserInfo].EsFilial;
    bool usuarioAdmin = [Utils validarUsuario];
    if (getSections.count > 0 || valueFilial == 1) {
        if (getSections.count == 0) {
            [rlm deleteDashboard:userMail];
            [rlm saveDashboardUserOrder:servicesArray];
        } else {
            BOOL checkSection = NO;
            for (int h=0; h<getSections.count; h++) {
                SectionsVO *sectionJson = getSections[h];
                if ([self checkSection:sectionJson.seccion_nombre user:user]) {
                    checkSection = TRUE;
                    break;
                }
            }
            
            if (checkSection == true || userConfiguredItems.count == 0) {
                for (int i=0; i<getSections.count; i++)  {
                    UserServiceVO *sectionCreate = [[UserServiceVO alloc] init];
                    SectionsVO *sectionJson = getSections[i];
                    if (!(sectionJson.idu_seccion == 19) && !(sectionJson.idu_seccion == 8) && !(sectionJson.idu_seccion == 4) && !(sectionJson.idu_seccion == 12) && !(sectionJson.idu_seccion == 13) && !(sectionJson.idu_seccion == 15) && !(sectionJson.idu_seccion == 16)) {
                        sectionCreate.title = sectionJson.seccion_nombre;
                        GetSectionIDandImage *getStuff = [[GetSectionIDandImage alloc] init];
                        sectionCreate.image = [getStuff getImageName:sectionCreate.title];
                        sectionCreate.identyfier = [getStuff getIDSection:sectionCreate.title];
                        sectionCreate.userId = userMail;
                        [servicesArray addObject:[[UserServiceVM alloc] initWithModel:sectionCreate]];
                    }
                }
                [rlm deleteDashboard:userMail];
                [rlm saveDashboardUserOrder:servicesArray];
            } else {
                servicesArray = [userConfiguredItems mutableCopy];
                [rlm updateDashboardUserOrder:servicesArray forUser:userMail];
            }
        }
    } else {
        if((userConfiguredItems == nil || userConfiguredItems.count <= 8) || [checkModule isEqualToString:@"YES"] || [checkModuleCovid isEqualToString:@"YES"] || [checkModuleQR isEqualToString:@"YES"] /*||[checkModuleWheater isEqualToString:@"YES"] */||[checkModulelineaDenuncia isEqualToString:@"YES"] || [checkModuleCalculator isEqualToString:@"YES"] || [checkGafeteDigital isEqualToString:@"YES"]){
            
            if ([checkModuleFondo isEqualToString:@"NO"] || usuarioAdmin) {
                //DASHBOARD CONFIG INICIAL
                UserServiceVO* gastosDeViaje = [[UserServiceVO alloc] init];
                gastosDeViaje.title = @"Fondo de ahorro";
                gastosDeViaje.image = @"icono_Fondo_de_Ahorro";
                gastosDeViaje.identyfier = @"1";
                gastosDeViaje.userId = userMail;
                [servicesArray addObject:[[UserServiceVM alloc] initWithModel:gastosDeViaje]];
            }
            if ([checkModuleBeneficios isEqualToString:@"NO"]|| usuarioAdmin) {
                UserServiceVO* prestamosFondoDeAhorro = [[UserServiceVO alloc] init];
                prestamosFondoDeAhorro.title = @"Beneficios";
                prestamosFondoDeAhorro.image = @"icono_Beneficios";
                prestamosFondoDeAhorro.identyfier = @"2";
                prestamosFondoDeAhorro.userId = userMail;
                [servicesArray addObject:[[UserServiceVM alloc] initWithModel:prestamosFondoDeAhorro]];
            }
            if ([checkModuleCartasLaborales isEqualToString:@"NO"]|| usuarioAdmin) {
                UserServiceVO* beneficios = [[UserServiceVO alloc] init];
                beneficios.title = @"Cartas laborales";
                beneficios.image = @"icono_Cartas _laborales";
                beneficios.identyfier = @"3";
                beneficios.userId = userMail;
                [servicesArray addObject:[[UserServiceVM alloc] initWithModel:beneficios]];
            }
            if ([checkModuleNomina isEqualToString:@"NO"]|| usuarioAdmin) {
                UserServiceVO* cartasLaborales = [[UserServiceVO alloc] init];
                cartasLaborales.title = @"Comprobante de pago";
                cartasLaborales.image = @"icono_Comprobante_de_pago";
                cartasLaborales.identyfier = @"4";
                cartasLaborales.userId = userMail;
                [servicesArray addObject:[[UserServiceVM alloc] initWithModel:cartasLaborales]];
            }
            
            NSInteger empresa = [SimplePersistance GetUserInfo].empresa;
            FIRRemoteConfig *remoteConfig = [FIRRemoteConfig remoteConfig];
            FIRRemoteConfigValue *configValue = [remoteConfig configValueForKey:@"configuracion_general"];
            
            NSString *jsonString = configValue.stringValue;
            NSError *error;
            NSData *data = [jsonString dataUsingEncoding:NSUTF8StringEncoding];
            NSDictionary *configDict = [NSJSONSerialization JSONObjectWithData:data options:0 error:&error];
            
            NSString *allowedCompaniesString = configDict[@"Empresas_Gafete"];
            NSString *companiesWithSeparators = [NSString stringWithFormat:@",%@,", allowedCompaniesString];
            NSString *searchString = [NSString stringWithFormat:@",%ld,", (long)empresa];
            BOOL isCompanyAllowed = [companiesWithSeparators containsString:searchString];
            if (([checkGafeteDigital isEqualToString:@"NO"] && isCompanyAllowed)|| usuarioAdmin) {
                UserServiceVO* gafete = [[UserServiceVO alloc] init];
                gafete.title = @"Mi Gafete";
                gafete.image = @"icono_gafeteV2";
                gafete.identyfier = @"18";
                gafete.userId = userMail;
                
                if ([self checkItem:gafete array:servicesArray] != YES) {
                    [servicesArray addObject:[[UserServiceVM alloc] initWithModel:gafete]];
                }
                
            }
            
            if ([checkModuleVisionarios isEqualToString:@"NO"]|| usuarioAdmin) {
                UserServiceVO* universidadCoppel = [[UserServiceVO alloc] init];
                universidadCoppel.title = @"Visionarios";
                universidadCoppel.image = @"icono_Visionarios";
                universidadCoppel.identyfier = @"5";
                universidadCoppel.userId = userMail;
                [servicesArray addObject:[[UserServiceVM alloc] initWithModel:universidadCoppel]];
            }
            if ([checkModuleComunicados isEqualToString:@"NO"]|| usuarioAdmin) {
                UserServiceVO* comprobanteNomina = [[UserServiceVO alloc] init];
                comprobanteNomina.title = @"Comunicados";
                comprobanteNomina.image = @"icono_Comunicados";
                comprobanteNomina.identyfier = @"6";
                comprobanteNomina.userId = userMail;
                [servicesArray addObject:[[UserServiceVM alloc] initWithModel:comprobanteNomina]];
            }
            if ([checkModuleGastosDeViaje isEqualToString:@"NO"]|| usuarioAdmin) {
                UserServiceVO* gastos = [[UserServiceVO alloc] init];
                gastos.title = @"Gastos de viaje";
                gastos.image = @"icono_Gastos_de_viaje";
                gastos.identyfier = @"7";
                gastos.userId = userMail;
                [servicesArray addObject:[[UserServiceVM alloc] initWithModel:gastos]];
            }
            if ([checkModuleIne isEqualToString:@"NO"]) {
                //INE ICONO MENU PRINCIPALs
                UserServiceVO* ine = [[UserServiceVO alloc] init];
                ine.title = @"Ine";
                ine.image = @"iconIdentity";
                ine.identyfier = @"17";
                ine.userId = userMail;
                [servicesArray addObject:[[UserServiceVM alloc] initWithModel:ine]];
            }
            
            if ([checkModulelineaDenuncia isEqualToString:@"NO"]|| usuarioAdmin) {
                UserServiceVO* lineaDenuncia = [[UserServiceVO alloc] init];
                lineaDenuncia.title = @"Línea de Denuncia";
                lineaDenuncia.image = @"icono_Línea_de _denuncia";
                lineaDenuncia.identyfier = @"15";
                lineaDenuncia.userId = userMail;
                if ([self checkItem:lineaDenuncia array:servicesArray] != YES) {
                    [servicesArray addObject:[[UserServiceVM alloc] initWithModel:lineaDenuncia]];
                }
            }
            if ([checkModuleVacaciones isEqualToString:@"NO"]|| usuarioAdmin) {
                UserServiceVO* vacaciones = [[UserServiceVO alloc] init];
                vacaciones.title = @"Solicitud de vacaciones";
                vacaciones.image = @"icono_Solicitud_de _vacaciones";
                vacaciones.identyfier = @"8";
                vacaciones.userId = userMail;
                [servicesArray addObject:[[UserServiceVM alloc] initWithModel:vacaciones]];
            }
            if ([checkModuleUniversidad isEqualToString:@"NO"]|| usuarioAdmin) {
                UserServiceVO* universidad = [[UserServiceVO alloc] init];
                universidad.title = @"Universidad Coppel";
                universidad.image = @"icono_Universidad_Main";
                universidad.identyfier = @"9";
                universidad.userId = userMail;
                [servicesArray addObject:[[UserServiceVM alloc] initWithModel:universidad]];
            }
            if ([checkModule isEqualToString:@"NO"]|| usuarioAdmin) {
                UserServiceVO* videos = [[UserServiceVO alloc] init];
                videos.title = @"Videos";
                videos.image = @"icono_Videos";
                videos.identyfier = @"10";
                videos.userId = userMail;
                [servicesArray addObject:[[UserServiceVM alloc] initWithModel:videos]];
            }
            
            if ([checkModuleCovid isEqualToString:@"NO"]|| usuarioAdmin) {
                UserServiceVO* encuestacovid = [[UserServiceVO alloc] init];
                encuestacovid.title = @"COVID-19 GC";
                encuestacovid.image = @"icono_covid19";
                encuestacovid.identyfier = @"11";
                encuestacovid.userId = userMail;
                [servicesArray addObject:[[UserServiceVM alloc] initWithModel:encuestacovid]];
            }
            
            if ([checkModuleQR isEqualToString:@"NO"]|| usuarioAdmin) {
                UserServiceVO* qr = [[UserServiceVO alloc] init];
                qr.title = @"Lectura de QR";
                qr.image = @"icono_lectura_qr";
                qr.identyfier = @"12";
                qr.userId = userMail;
                [servicesArray addObject:[[UserServiceVM alloc] initWithModel:qr]];
            }
            
            if ([checkModuleWheater isEqualToString:@"NO"]) {
                UserServiceVO* wheater = [[UserServiceVO alloc] init];
                wheater.title = @"Clima organizacional";
                wheater.image = @"icono_clima_organizacional";
                wheater.identyfier = @"13";
                wheater.userId = userMail;
                [servicesArray addObject:[[UserServiceVM alloc] initWithModel:wheater]];
            }
            
            if ([checkModuleVacant isEqualToString:@"NO"]|| usuarioAdmin) {
                UserServiceVO* vacant = [[UserServiceVO alloc] init];
                vacant.title = @"Oportunidades Internas";
                vacant.image = @"icono_oportunidades_internas";
                vacant.identyfier = @"14";
                vacant.userId = userMail;
                if ([self checkItem:vacant array:servicesArray] != YES) {
                    [servicesArray addObject:[[UserServiceVM alloc] initWithModel:vacant]];
                }
            }
            /* if ([checkModulelineaDenuncia isEqualToString:@"NO"]) {
             UserServiceVO* lineaDenuncia = [[UserServiceVO alloc] init];
             lineaDenuncia.title = @"Línea de Denuncia";
             lineaDenuncia.image = @"ic_linea_denuncia";
             lineaDenuncia.identyfier = @"15";
             lineaDenuncia.userId = userMail;
             if ([self checkItem:lineaDenuncia array:servicesArray] != YES) {
             [servicesArray addObject:[[UserServiceVM alloc] initWithModel:lineaDenuncia]];
             }
             }*/
            if ([checkModuleCalculator isEqualToString:@"NO"]|| usuarioAdmin) {
                UserServiceVO* calculator = [[UserServiceVO alloc] init];
                calculator.title = @"Calculadora \npara el retiro";
                calculator.image = @"icono_calculadora_retiro";
                calculator.identyfier = @"16";
                calculator.userId = userMail;
                if ([self checkItem:calculator array:servicesArray] != YES) {
                    [servicesArray addObject:[[UserServiceVM alloc] initWithModel:calculator]];
                }
            }
            
            if ([checkModuleCelula isEqualToString:@"NO"]|| usuarioAdmin) {
                UserServiceVO* celula = [[UserServiceVO alloc] init];
                celula.title = @"Célula";
                celula.image = @"icono_Celula";
                celula.identyfier = @"17";
                celula.userId = userMail;
                if ([self checkItem:celula array:servicesArray] != YES) {
                    [servicesArray addObject:[[UserServiceVM alloc] initWithModel:celula]];
                }
            }
            
            if ([checkModuleBienestarDeeplink isEqualToString:@"NO"] || usuarioAdmin) {
                UserServiceVO* bienestar = [[UserServiceVO alloc] init];
                bienestar.title = @"Bienestar Integral";
                bienestar.image = @"icono_bienestar_integral";
                bienestar.identyfier = @"20";
                bienestar.userId = userMail;
                if ([self checkItem:bienestar array:servicesArray] != YES) {
                    [servicesArray addObject:[[UserServiceVM alloc] initWithModel:bienestar]];
                }
            }
            
            
            [rlm deletAllObject];
            [rlm saveDashboardUserOrder:servicesArray];
        }else{
            //DASHBOARD UPDATE ITEMS
            // Last Configured items
            servicesArray = [userConfiguredItems mutableCopy];
            
            NSInteger empresa = [SimplePersistance GetUserInfo].empresa;
            FIRRemoteConfig *remoteConfig = [FIRRemoteConfig remoteConfig];
            FIRRemoteConfigValue *configValue = [remoteConfig configValueForKey:@"configuracion_general"];
            
            NSString *jsonString = configValue.stringValue;
            NSError *error;
            NSData *data = [jsonString dataUsingEncoding:NSUTF8StringEncoding];
            NSDictionary *configDict = [NSJSONSerialization JSONObjectWithData:data options:0 error:&error];
            
            NSString *allowedCompaniesString = configDict[@"Empresas_Gafete"];
            NSString *companiesWithSeparators = [NSString stringWithFormat:@",%@,", allowedCompaniesString];
            NSString *searchString = [NSString stringWithFormat:@",%ld,", (long)empresa];
            BOOL isCompanyAllowed = [companiesWithSeparators containsString:searchString];
            
            BOOL tienePermisoGafete = ([checkGafeteDigital isEqualToString:@"NO"] && isCompanyAllowed) || usuarioAdmin;
            NSMutableArray *cleanList = [[NSMutableArray alloc] init];
            BOOL iconoGafeteExiste = NO;
            
            for (UserServiceVM *item in userConfiguredItems) {
                BOOL conservarItem = YES;
                
                if ([item.model.identyfier isEqualToString:@"18"]) {
                    if (tienePermisoGafete) {
                        iconoGafeteExiste = YES;
                        conservarItem = YES;
                    } else {
                        conservarItem = NO;
                    }
                }
                
                if (conservarItem) {
                    [cleanList addObject:item];
                }
            }
            servicesArray = cleanList;
            
            if (tienePermisoGafete && !iconoGafeteExiste) {
                
                UserServiceVO* gafete = [[UserServiceVO alloc] init];
                gafete.title = @"Mi Gafete";
                gafete.image = @"icono_gafeteV2";
                gafete.identyfier = @"18";
                gafete.userId = userMail;
                
                UserServiceVM *gafeteVM = [[UserServiceVM alloc] initWithModel:gafete];
                        
                        if (servicesArray.count >= 3) {
                            [servicesArray insertObject:gafeteVM atIndex:3];
                        } else {
                            [servicesArray addObject:gafeteVM];
                        }
            }
            /*
            if ([checkModuleFondo isEqualToString:@"NO"] || usuarioAdmin) {
                //DASHBOARD CONFIG INICIAL
                UserServiceVO* gastosDeViaje = [[UserServiceVO alloc] init];
                gastosDeViaje.title = @"Fondo de ahorro";
                gastosDeViaje.image = @"icono_Fondo_de_Ahorro";
                gastosDeViaje.identyfier = @"1";
                gastosDeViaje.userId = userMail;
                [servicesArray addObject:[[UserServiceVM alloc] initWithModel:gastosDeViaje]];
            } */
            
            if ([checkModuleQR isEqualToString:@"NO"]|| usuarioAdmin) {
               UserServiceVO* qr = [[UserServiceVO alloc] init];
                qr.title = @"Lectura de QR";
                qr.image = @"icono_lectura_qr";
                qr.identyfier = @"12";
                qr.userId = userMail;
                if ([self checkItem:qr array:servicesArray] != YES) {
                    [servicesArray addObject:[[UserServiceVM alloc] initWithModel:qr]];
                }
            }
            
            if ([checkModule isEqualToString:@"NO"]|| usuarioAdmin) {
                UserServiceVO* videos = [[UserServiceVO alloc] init];
                videos.title = @"Videos";
                videos.image = @"Icono_iOS";
                videos.identyfier = @"10";
                videos.userId = userMail;
                if ([self checkItem:videos array:servicesArray] != YES) {
                    [servicesArray addObject:[[UserServiceVM alloc] initWithModel:videos]];
                }
            }
            
            if ([checkModuleCovid isEqualToString:@"NO"]|| usuarioAdmin) {
                UserServiceVO* encuestacovid = [[UserServiceVO alloc] init];
                encuestacovid.title = @"COVID-19 GC";
                encuestacovid.image = @"icono_covid19";
                encuestacovid.identyfier = @"11";
                encuestacovid.userId = userMail;
                if ([self checkItem:encuestacovid array:servicesArray] != YES) {
                    [servicesArray addObject:[[UserServiceVM alloc] initWithModel:encuestacovid]];
                }
            }
            
            if ([checkModuleWheater isEqualToString:@"NO"]|| usuarioAdmin) {
                UserServiceVO* wheater = [[UserServiceVO alloc] init];
                wheater.title = @"Clima organizacional";
                wheater.image = @"icono_clima_organizacional";
                wheater.identyfier = @"13";
                wheater.userId = userMail;
                if ([self checkItem:wheater array:servicesArray] != YES) {
                    [servicesArray addObject:[[UserServiceVM alloc] initWithModel:wheater]];
                }
            }
            
            if ([checkModuleVacant isEqualToString:@"NO"]|| usuarioAdmin) {
                UserServiceVO* vacant = [[UserServiceVO alloc] init];
                vacant.title = @"Oportunidades Internas";
                vacant.image = @"icono_oportunidades_internas";
                vacant.identyfier = @"14";
                vacant.userId = userMail;
                if ([self checkItem:vacant array:servicesArray] != YES) {
                    [servicesArray addObject:[[UserServiceVM alloc] initWithModel:vacant]];
                }
            }
            
            if ([checkModuleCalculator isEqualToString:@"NO"]|| usuarioAdmin) {
                UserServiceVO* calculator = [[UserServiceVO alloc] init];
                calculator.title = @"Calculadora \npara el retiro";
                calculator.image = @"icono_calculadora_retiro";
                calculator.identyfier = @"16";
                calculator.userId = userMail;
                
                if ([self checkItem:calculator array:servicesArray] != YES) {
                    [servicesArray addObject:[[UserServiceVM alloc] initWithModel:calculator]];
                }
            }
            
            if ([checkModuleBienestarDeeplink isEqualToString:@"NO"] || usuarioAdmin) {
                UserServiceVO* bienestar = [[UserServiceVO alloc] init];
                bienestar.title = @"Bienestar Integral";
                bienestar.image = @"icono_bienestar_integral";
                bienestar.identyfier = @"20";
                bienestar.userId = userMail;
                if ([self checkItem:bienestar array:servicesArray] != YES) {
                    [servicesArray addObject:[[UserServiceVM alloc] initWithModel:bienestar]];
                }
            }
  
            
            [rlm updateDashboardUserOrder:servicesArray forUser:userMail];
        }
    }
    
    
    
  return servicesArray;
}

+(BOOL)checkItem:(UserServiceVO*)objectToCheck array:(NSMutableArray*)array{
   __block BOOL check = NO;
    [array indexesOfObjectsPassingTest:^BOOL(id obj, NSUInteger idx, BOOL *stop) {
        UserServiceVO *myObject = (UserServiceVO *)obj;
        if ([myObject.identyfier isEqualToString:objectToCheck.identyfier]) {
            check = YES;
            *stop = YES;
            return YES;
        } else {
            check = NO;
            return NO;
        }
    }];
    return check;
}

+(BOOL)checkSection:(NSString*)name user:(UserVO*)user  {
    RealmFacade *rlm = [RealmFacade sharedInstance];
    NSString *userMail = user.email;
    NSArray *userConfiguredItems = [rlm getDashboardUserOrder:userMail];
    
    NSMutableArray *sectionNameArrays = [[NSMutableArray alloc] init];
    for (int i=0; i<userConfiguredItems.count; i++) {
        UserServiceVO* sectionsSaved = userConfiguredItems[i];
        [sectionNameArrays addObject:[NSString stringWithFormat:@"%@", sectionsSaved.title]];
    }
    
    NSArray *getSections = [rlm getUserSections];
    
    if (getSections.count == 1) {
        return YES;
    }
    
    if ([name isEqualToString:@"Encuestas"] || [name isEqualToString:@"Perfil"] || [name isEqualToString:@"CoCrea"] || [name isEqualToString:@"Colaborador"] || [name isEqualToString:@"Gerente (Viaje)"] || [name isEqualToString:@"Gerente (Vacaciones)"]){
        return NO;
    }
    
    if (![sectionNameArrays containsObject:name]) {
        return  YES;
    }
    
    int valueProfile = 0;
    for (int h=0; h<getSections.count; h++) {
        SectionsVO *sectionJson = getSections[h];
        if ([sectionJson.seccion_nombre isEqualToString:@"Perfil"]) {
            valueProfile = 1;
            break;
        }
    }

    if ((getSections.count - valueProfile) != sectionNameArrays.count) {
        return YES;
    } else {
        NSMutableArray *saveNamesArray = [[NSMutableArray alloc] init];
        for (int l=0; l<getSections.count; l++) {
            SectionsVO* sectionsSaved = getSections[l];
            if (![sectionsSaved.seccion_nombre isEqualToString:@"Perfil"]) {
                [saveNamesArray addObject:[NSString stringWithFormat:@"%@", sectionsSaved.seccion_nombre]];
            }
        }
        BOOL sameInfoCheck = [sectionNameArrays isEqualToArray:saveNamesArray];
        if (sameInfoCheck != YES) {
            return YES;
        }
    }

    return NO;
}

@end
