//
//  GetSectionIDandImage.m
//  KokoTemplate
//
//  Created by Sergio on 11/01/22.
//  Copyright © 2022 Kokonut. All rights reserved.
//

#import "GetSectionIDandImage.h"

@implementation GetSectionIDandImage

-(NSString*)getImageName:(NSString*) sectionName {
    NSArray *items = @[@"Fondo de ahorro", @"Beneficios", @"Cartas Laborales", @"Comprobante de pago", @"Visionarios", @"Comunicados", @"Gastos de viaje", @"Solicitud de vacaciones", @"Universidad Coppel", @"Videos", @"COVID-19 GC", @"Lectura de QR", @"Clima Organizacional", @"CoCrea", @"Oportunidades Internas",@"Ine",@"Mi Gafete"];
    
    int item = (int)[items indexOfObject:sectionName];
    NSString *imageName = @"";
    switch (item) {
        case 0:
            imageName = @"icnFondoAhorro";
        break;
        case 1:
            imageName = @"icnBeneficios";
        break;
        case 2:
            imageName = @"icnCartasLaborales";
        break;
        case 3:
            imageName = @"icnEdoCuenta";
        break;
        case 4:
            imageName = @"icono_Visionarios";
        break;
        case 5:
            imageName = @"icono_Comunicados";
        break;
        case 6:
            imageName = @"gastosViajeDashboard";
        break;
        case 7:
            imageName = @"icnSolicitudVacaciones";
        break;
        case 8:
            imageName = @"icnUniversidad";
        break;
        case 9:
            imageName = @"Icono_iOS";
        break;
        case 10:
            imageName = @"icnCovid";
        break;
        case 11:
            imageName = @"icono_lectura_qr";
        break;
        case 12:
            imageName = @"icono_clima_organizacional";
        break;
        case 13:
            imageName = @"icono_cocrea";
        break;
        case 14:
            imageName = @"icono_oportunidades_internas";
        break;
        case 15:
            imageName = @"iconIdentity";
        break;
        case 16:
            imageName = @"icono_gafeteV2";
        break;
    }
    
    return imageName;
}

-(NSString*)getIDSection:(NSString*) sectionName {
    NSArray *items = @[@"Fondo de ahorro", @"Beneficios", @"Cartas Laborales", @"Comprobante de pago", @"Visionarios", @"Comunicados", @"Gastos de viaje", @"Solicitud de vacaciones", @"Universidad Coppel", @"Videos", @"COVID-19 GC", @"Lectura de QR", @"Clima Organizacional", @"Oportunidades Internas",@"Ine",@"Mi Gafete"];
    
    int item = (int)[items indexOfObject:sectionName];
    NSString *imageName = @"";
    switch (item) {
        case 0:
            imageName = @"1";
        break;
        case 1:
            imageName = @"2";
        break;
        case 2:
            imageName = @"3";
        break;
        case 3:
            imageName = @"4";
        break;
        case 4:
            imageName = @"5";
        break;
        case 5:
            imageName = @"6";
        break;
        case 6:
            imageName = @"7";
        break;
        case 7:
            imageName = @"8";
        break;
        case 8:
            imageName = @"9";
        break;
        case 9:
            imageName = @"10";
        break;
        case 10:
            imageName = @"11";
        break;
        case 11:
            imageName = @"12";
        break;
        case 12:
            imageName = @"13";
        break;
        case 13:
            imageName = @"14";
        break;
        case 14:
            imageName = @"15";
        break;
        case 17:
            imageName = @"18";
            break;
       // case 17:
         //   imageName = @"18";
        //break;
    }
    
    return imageName;
}

-(NSMutableArray*)sectionArray:(NSMutableArray*)serviceSection {
    NSMutableArray *namesArray = [[NSMutableArray alloc] init];
    [namesArray addObject:@"Inicio"];
    [namesArray addObject:@"Fondo de ahorro"];
    [namesArray addObject:@"Comprobante de pago"];
    [namesArray addObject:@"Cartas Laborales"];
    [namesArray addObject:@"Beneficios"];
    [namesArray addObject:@"Visionarios"];
    [namesArray addObject:@"Comunicados"];
    [namesArray addObject:@"Gastos de viaje"];
    [namesArray addObject:@"Solicitud de vacaciones"];
    [namesArray addObject:@"Universidad Coppel"];
    [namesArray addObject:@"Mi Gafete"];
    
    [namesArray addObject:@"Videos"];
    [namesArray addObject:@"COVID-19 GC"];
    [namesArray addObject:@"Lectura de QR"];
    [namesArray addObject:@"Clima Organizacional"];
    [namesArray addObject:@"CoCrea"];
    [namesArray addObject:@"Oportunidades Internas"];
    [namesArray addObject:@"Ine"];
    [namesArray addObject:@"Mi Gafete"];
    
    NSMutableSet *setOne = [NSMutableSet setWithArray: namesArray];
    NSMutableSet *setTwo = [NSMutableSet setWithArray: serviceSection];

    [setOne minusSet: setTwo];

    NSArray *arrayOneResult = [setOne allObjects];
    
    for (int i=0; i<arrayOneResult.count; i++) {
        [namesArray removeObject:arrayOneResult[i]];
    }
    
    return namesArray;
}

-(BOOL)checkSectionValidation:(NSString*)nameSection {
    RealmFacade *rlm = [RealmFacade sharedInstance];
    NSArray *getSections = [rlm getUserSections];
    
    if (getSections.count > 0) {
        NSMutableArray *namesArray = [[NSMutableArray alloc] init];
        for (int i=0; i<getSections.count; i++) {
            SectionsVO *sectionJson = getSections[i];
            [namesArray addObject:sectionJson.seccion_nombre];
        }
        
        if (![namesArray containsObject:nameSection]) {
            return TRUE;
        }
    } else {
        if ([SimplePersistance GetUserInfo].EsFilial == 1) {
            return TRUE;
        }
    }
    
    return NO;
}

@end
