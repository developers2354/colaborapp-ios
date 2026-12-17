//
//  LetterSendViewControllerWSFacade.m
//  KokoTemplate
//
//  Created by Sergio on 8/2/18.
//  Copyright © 2018 Kokonut. All rights reserved.
//

#import "LetterSendViewControllerWSFacade.h"
#import "ConfiguracionEndPointsStatic.h"
#import "FirebaseRC.h"

@implementation LetterSendViewControllerWSFacade

//CODIGO PARA LLAMAR AL SERVICIO DE CARTAS LABORALES PREVIO

+(void)letterPreview:(NSString *)number letterType:(NSString *)type options:(NSMutableDictionary*)options  optionsSon:(NSMutableArray*)sonName optionsEat:(NSMutableDictionary*)eatTime optionsWorkTime:(NSMutableDictionary*)workTime optionsSection:(NSMutableDictionary*)section optionsHolidays:(NSMutableDictionary*)holidays successBlock:(ResponseBlock)onSuccess errorBlock:(ResponseBlock)onError {
    
    NSString *apiVersion = [FirebaseRC apiVersionForModule:@"clb-cartas"];
        NSString *urlFirebase = @"";
        
        urlFirebase = [NSString stringWithFormat:@"%@%@", URL_MAINV2, ENDPOINT_PREVIEW];
    NSURL *url = [NSURL URLWithString:[NSString stringWithFormat:@"%@",urlFirebase]];
    
    
    NSMutableURLRequest *request = [NSMutableURLRequest requestWithURL:url];
    [request setHTTPMethod:@"POST"];
    NSString *accept = @"application/json";
    [request addValue:accept forHTTPHeaderField:@"Content-Type"];
    
    [request addValue:apiVersion forHTTPHeaderField:@"X-Coppel-Version"];
    
    NSMutableDictionary *RequestDict = [[NSMutableDictionary alloc] init];
//    [RequestDict setObject:options forKey:@"datos"];
    [RequestDict setObject:number forKey:@"num_empleado"];
    [RequestDict setObject:[NSNumber numberWithInteger:[type intValue]] forKey:@"tipo_carta"];
    
    [options removeObjectForKey:@"datoshorario"];
    [options removeObjectForKey:@"horario_Laboral"];
    [options removeObjectForKey:@"horario_Seccion"];
    [options removeObjectForKey:@"periodo_vacacional"];
    
    if (sonName.count != 0) {
        [options setObject:sonName forKey:@"Nombre_hijos"];
    }
    
    if (eatTime.count != 0 && eatTime != nil) {
        [options setObject:eatTime forKey:@"datoshorario"];
    }
    
    if (workTime.count != 0 && workTime != nil) {
        [options setObject:workTime forKey:@"horario_Laboral"];
    }
    
    if (section.count != 0 && section != nil) {
        [options setObject:section forKey:@"horario_Seccion"];
    }
    
    if (holidays.count != 0 && holidays != nil) {
        [options setObject:holidays forKey:@"periodo_vacacional"];
    }
    
    [RequestDict setObject:options forKey:@"datos"];
    
    if([NSJSONSerialization isValidJSONObject:RequestDict]) {
        // Convert the JSON object to NSData
        NSData * httpBodyData = [NSJSONSerialization dataWithJSONObject:RequestDict options:0 error:nil];
        // set the http body
        [request setHTTPBody:httpBodyData];
    }
    
    [WSCaller executeServiceWithRequest:request successBlock:onSuccess errorBlock:onError];
}

//CODIGO PARA LLAMAR AL SERVICIO DE SOLICITUD DE CARTA LABORAL

+ (void)letterSend:(NSString *)number letterType:(NSString *)type optionType:(NSString *)send mail:(NSString *)mail options:(NSMutableDictionary*)options  optionsSon:(NSMutableArray*)sonName optionsEat:(NSMutableDictionary*)eatTime optionsWorkTime:(NSMutableDictionary*)workTime optionsSection:(NSMutableDictionary*)section optionsHolidays:(NSMutableDictionary*)holidays successBlock:(ResponseBlock)onSuccess errorBlock:(ResponseBlock)onError {
    
    NSString *apiVersion = [FirebaseRC apiVersionForModule:@"clb-cartas"];
        NSString *urlFirebase = @"";
        
        urlFirebase = [NSString stringWithFormat:@"%@%@", URL_MAINV2, ENDPOINT_CARTASGENERAR];
    NSURL *url = [NSURL URLWithString:[NSString stringWithFormat:@"%@",urlFirebase]];
    
    
    NSMutableURLRequest *request = [NSMutableURLRequest requestWithURL:url];
    [request setHTTPMethod:@"POST"];
    NSString *accept = @"application/json";
    [request addValue:accept forHTTPHeaderField:@"Content-Type"];
    [request addValue:apiVersion forHTTPHeaderField:@"X-Coppel-Version"];

    NSMutableDictionary *RequestDict = [[NSMutableDictionary alloc] init];
    
    [RequestDict setObject:mail forKey:@"correo"];
    [RequestDict setObject:number  forKey:@"num_empleado"];
    [RequestDict setObject:[NSNumber numberWithInteger:[type intValue]] forKey:@"tipo_carta"];
    [RequestDict setObject:[NSNumber numberWithInteger:[send intValue]] forKey:@"opcionEnvio"];
    
    [options removeObjectForKey:@"datoshorario"];
    [options removeObjectForKey:@"horario_Laboral"];
    [options removeObjectForKey:@"horario_Seccion"];
    [options removeObjectForKey:@"periodo_vacacional"];
    
    if (sonName.count != 0) {
        [options setObject:sonName forKey:@"Nombre_hijos"];
    }
    
    if (eatTime.count != 0 && eatTime != nil) {
        [options setObject:eatTime forKey:@"datoshorario"];
    }
    
    if (workTime.count != 0 && workTime != nil) {
        [options setObject:workTime forKey:@"horario_Laboral"];
    }
    
    if (section.count != 0 && section != nil) {
        [options setObject:section forKey:@"horario_Seccion"];
    }
    
    if (holidays.count != 0 && holidays != nil) {
        [options setObject:holidays forKey:@"periodo_vacacional"];
    }

    [RequestDict setObject:options forKey:@"datos"];
    
    if([NSJSONSerialization isValidJSONObject:RequestDict]) {
        // Convert the JSON object to NSData
        NSData * httpBodyData = [NSJSONSerialization dataWithJSONObject:RequestDict options:0 error:nil];
        // set the http body
        [request setHTTPBody:httpBodyData];
    }
    
    [WSCaller executeServiceWithRequest:request successBlock:onSuccess errorBlock:onError];
}

@end
