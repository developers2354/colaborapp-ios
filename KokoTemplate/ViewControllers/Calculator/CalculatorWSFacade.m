//
//  CalculatorWSFacade.m
//  KokoTemplate
//
//  Created by Sergio on 05/07/23.
//  Copyright © 2023 Kokonut. All rights reserved.
//

#import "CalculatorWSFacade.h"
#import "Colaborador.h"
#import "ConfiguracionEndPointsStatic.h"
@implementation CalculatorWSFacade

+ (void)calculatorService:(NSString *)idUser option:(int)option successBlock:(ResponseBlock)onSuccess errorBlock:(ResponseBlock)onError {
    
    NSString *urlFirebase = [NSString stringWithFormat:@"%@%@", URL_MAIN, ENDPOINT_CALCULATOR];
    NSURL *url = [NSURL URLWithString:[NSString stringWithFormat:@"%@",urlFirebase]];
    
    
    NSMutableURLRequest *request = [NSMutableURLRequest requestWithURL:url];
    [request setHTTPMethod:@"POST"];
    NSString *accept = @"application/json";
    [request addValue:accept forHTTPHeaderField:@"Content-Type"];
    
    NSMutableDictionary *RequestDict = [[NSMutableDictionary alloc] init];
    [RequestDict setObject:idUser forKey:@"num_empleado"];
    [RequestDict setObject:[NSNumber numberWithInt:1] forKey:@"opcion"];
    
    if([NSJSONSerialization isValidJSONObject:RequestDict]){
        // Convert the JSON object to NSData
        NSData * httpBodyData = [NSJSONSerialization dataWithJSONObject:RequestDict options:0 error:nil];
        // set the http body
        [request setHTTPBody:httpBodyData];
    }
    
    [WSCaller executeServiceWithRequest:request successBlock:onSuccess errorBlock:onError];
    
}

+ (void)weeksCalculation:(long)nssValue seniority:(NSString*)date successBlock:(ResponseBlock)onSuccess errorBlock:(ResponseBlock)onError {
    
    NSString *urlFirebase = [NSString stringWithFormat:@"%@%@", URL_MAIN, ENDPOINT_CALCULATOR_WEEKS];
    NSURL *url = [NSURL URLWithString:[NSString stringWithFormat:@"%@",urlFirebase]];
    
    
    NSMutableURLRequest *request = [NSMutableURLRequest requestWithURL:url];
    [request setHTTPMethod:@"POST"];
    NSString *accept = @"application/json";
    [request addValue:accept forHTTPHeaderField:@"Content-Type"];
    
    NSMutableDictionary *RequestDict = [[NSMutableDictionary alloc] init];
    [RequestDict setObject:[NSNumber numberWithLong:nssValue] forKey:@"nss"];
    [RequestDict setObject:date forKey:@"antiguedad"];
    
    if([NSJSONSerialization isValidJSONObject:RequestDict]){
        // Convert the JSON object to NSData
        NSData * httpBodyData = [NSJSONSerialization dataWithJSONObject:RequestDict options:0 error:nil];
        // set the http body
        [request setHTTPBody:httpBodyData];
    }
    
    [WSCaller executeServiceWithRequest:request successBlock:onSuccess errorBlock:onError];
    
}

+ (void)stepService:(NSString *)idUser name:(NSString*)name step:(int)step successBlock:(ResponseBlock)onSuccess errorBlock:(ResponseBlock)onError {
    
    NSString *urlFirebase = [NSString stringWithFormat:@"%@%@", URL_MAIN, ENDPOINT_CALCULATOR_STEP];
    NSURL *url = [NSURL URLWithString:[NSString stringWithFormat:@"%@",urlFirebase]];
    
    
    NSMutableURLRequest *request = [NSMutableURLRequest requestWithURL:url];
    [request setHTTPMethod:@"POST"];
    NSString *accept = @"application/json";
    [request addValue:accept forHTTPHeaderField:@"Content-Type"];
    
    NSMutableDictionary *RequestDict = [[NSMutableDictionary alloc] init];
    [RequestDict setObject:idUser forKey:@"numEmpleado"];
    [RequestDict setObject:name forKey:@"nomEmpleado"];
    [RequestDict setObject:[NSNumber numberWithInt:step] forKey:@"paso"];
    
    if([NSJSONSerialization isValidJSONObject:RequestDict]){
        // Convert the JSON object to NSData
        NSData * httpBodyData = [NSJSONSerialization dataWithJSONObject:RequestDict options:0 error:nil];
        // set the http body
        [request setHTTPBody:httpBodyData];
    }
    
    [WSCaller executeServiceWithRequest:request successBlock:onSuccess errorBlock:onError];
    
}

+ (void)ratingCalculatorService:(NSString *)idUser like:(NSString*)like changes:(NSString*)changes rate:(int)rate successBlock:(ResponseBlock)onSuccess errorBlock:(ResponseBlock)onError {
    
    NSString *urlFirebase = [NSString stringWithFormat:@"%@%@", URL_MAIN, ENDPOINT_CALCULATOR_RATING];
    NSURL *url = [NSURL URLWithString:[NSString stringWithFormat:@"%@",urlFirebase]];
    
    
    NSMutableURLRequest *request = [NSMutableURLRequest requestWithURL:url];
    [request setHTTPMethod:@"POST"];
    NSString *accept = @"application/json";
    [request addValue:accept forHTTPHeaderField:@"Content-Type"];
    
    NSMutableDictionary *RequestDict = [[NSMutableDictionary alloc] init];
    [RequestDict setObject:idUser forKey:@"numEmpleado"];
    [RequestDict setObject:like forKey:@"queTeGusto"];
    [RequestDict setObject:changes forKey:@"queCambiarias"];
    [RequestDict setObject:[NSNumber numberWithInt:rate] forKey:@"calificacion"];
    
    if([NSJSONSerialization isValidJSONObject:RequestDict]){
        // Convert the JSON object to NSData
        NSData * httpBodyData = [NSJSONSerialization dataWithJSONObject:RequestDict options:0 error:nil];
        // set the http body
        [request setHTTPBody:httpBodyData];
    }
    
    [WSCaller executeServiceWithRequest:request successBlock:onSuccess errorBlock:onError];
    
}

+ (void)finalCalculationService:(NSString *)baseSalary birth:(NSString *)birth antiquity:(NSString *)antiquity savings:(NSString *)savings ordinary:(NSString *)ordinary voluntary:(NSString *)voluntary aer:(NSString *)aer aer60:(NSString *)aer60 months:(NSString *)months age:(int)age isDirector:(int)isDirector percentageSaving:(int)percentageSaving infonavitSaving:(NSString *)infonavitSaving monthSalary:(NSString *)monthSalary weeks:(NSString *)weeks aforeSaving:(NSString *)aforeSaving aforeVoluntary:(NSString *)aforeVoluntary successBlock:(ResponseBlock)onSuccess errorBlock:(ResponseBlock)onError {
    
    NSString *urlFirebase = [NSString stringWithFormat:@"%@%@", URL_MAIN, ENDPOINT_CALCULATOR_ESTIMATE];
    NSURL *url= [NSURL URLWithString:[NSString stringWithFormat:@"%@",urlFirebase]];
   
    Colaborador *colaborador = [Colaborador sharedInstance];
    
    NSMutableURLRequest *request = [NSMutableURLRequest requestWithURL:url];
    [request setHTTPMethod:@"POST"];
    NSString *accept = @"application/json";
    [request addValue:accept forHTTPHeaderField:@"Content-Type"];
    
    NSMutableDictionary *RequestDict = [[NSMutableDictionary alloc] init];
    
    if (!([baseSalary isEqualToString:@""] || baseSalary == nil)) {
        baseSalary = [baseSalary stringByReplacingOccurrencesOfString:@"," withString:@""];
        double base = [baseSalary doubleValue];
        [RequestDict setObject:[NSNumber numberWithDouble:base] forKey:@"salarioBase"];
    }
    
    if (!([birth isEqualToString:@""] || birth == nil)) {
        NSArray *date = [birth componentsSeparatedByString:@"/"];
        NSString *newDate = [NSString stringWithFormat:@"%@-%@-%@", date[2], date[1], date[0]];
        newDate = [newDate stringByReplacingOccurrencesOfString:@"/" withString:@""];
        [RequestDict setObject:newDate forKey:@"fechaNacimiento"];
    }
    
    if (!([antiquity isEqualToString:@""] || antiquity == nil)) {
        NSArray *date = [antiquity componentsSeparatedByString:@"/"];
        NSString *newDate = [NSString stringWithFormat:@"%@-%@-%@", date[2], date[1], date[0]];
        newDate = [newDate stringByReplacingOccurrencesOfString:@"/" withString:@""];
        [RequestDict setObject:newDate forKey:@"fechaIngresoCoppel"];
    }
    
    if (!([savings isEqualToString:@""] || savings == nil)) {
        savings = [savings stringByReplacingOccurrencesOfString:@"," withString:@""];
        double savingLong = [savings doubleValue];
        [RequestDict setObject:[NSNumber numberWithDouble:savingLong] forKey:@"saldoFondoAhorro"];
    }
    
    if (!([ordinary isEqualToString:@""] || ordinary == nil)) {
        ordinary = [ordinary stringByReplacingOccurrencesOfString:@"," withString:@""];
        double ordinaryLong = [ordinary doubleValue];
        [RequestDict setObject:[NSNumber numberWithDouble:ordinaryLong] forKey:@"saldoAportacionesOrdinarias"];
    }
    
    if (!([voluntary isEqualToString:@""] || voluntary == nil)) {
        voluntary = [voluntary stringByReplacingOccurrencesOfString:@"," withString:@""];
        double voluntaryLong = [voluntary doubleValue];
        [RequestDict setObject:[NSNumber numberWithDouble:voluntaryLong] forKey:@"saldoAportacionesVoluntarias"];
    }
    
    if (!([aer isEqualToString:@""] || aer == nil)) {
        aer = [aer stringByReplacingOccurrencesOfString:@"," withString:@""];
        double aerLong = [aer doubleValue];
        [RequestDict setObject:[NSNumber numberWithDouble:aerLong] forKey:@"saldoInicialAER1"];
    }
    
    if (!([aer60 isEqualToString:@""] || aer60 == nil)) {
        aer60 = [aer60 stringByReplacingOccurrencesOfString:@"," withString:@""];
        double aer60Long = [aer60 doubleValue];
        [RequestDict setObject:[NSNumber numberWithDouble:aer60Long] forKey:@"saldoInicialAER2"];
    }
    
    if (!([months isEqualToString:@""] || months == nil)) {
        months = [months stringByReplacingOccurrencesOfString:@"," withString:@""];
        double monthsLong = [months doubleValue];
        [RequestDict setObject:[NSNumber numberWithDouble:monthsLong] forKey:@"montoInicialMesesAcumulados"];
    }
    
    [RequestDict setObject:[NSNumber numberWithInt:age] forKey:@"edadRetiro"];
    [RequestDict setObject:[NSNumber numberWithInt:isDirector] forKey:@"esDirectivo"];
    [RequestDict setObject:[NSNumber numberWithInt:percentageSaving] forKey:@"prcAportacionVoluntaria"];
    
    if (!([infonavitSaving isEqualToString:@""] || infonavitSaving == nil)) {
        infonavitSaving = [infonavitSaving stringByReplacingOccurrencesOfString:@"," withString:@""];
        double infonavitLong = [infonavitSaving doubleValue];
        [RequestDict setObject:[NSNumber numberWithDouble:infonavitLong] forKey:@"subcuentaVivienda"];
    }
    
    [RequestDict setObject:[NSString stringWithFormat:@"%@", colaborador.Nss] forKey:@"nss"];
    weeks = [weeks stringByReplacingOccurrencesOfString:@"," withString:@""];
    [RequestDict setObject:[NSNumber numberWithInt:[weeks intValue]] forKey:@"semanasCotizadas"];
    
    if (!([monthSalary isEqualToString:@""] || monthSalary == nil)) {
        monthSalary = [monthSalary stringByReplacingOccurrencesOfString:@"," withString:@""];
        double monthLong = [monthSalary doubleValue];
        [RequestDict setObject:[NSNumber numberWithDouble:monthLong] forKey:@"salarioBaseCotizacion"];
    }
    
    if (!([aforeSaving isEqualToString:@""] || aforeSaving == nil)) {
        aforeSaving = [aforeSaving stringByReplacingOccurrencesOfString:@"," withString:@""];
        double aforeSavingLong = [aforeSaving doubleValue];
        [RequestDict setObject:[NSNumber numberWithDouble:aforeSavingLong] forKey:@"saldoAcumuladoAfore"];
    }
    
    if (!([aforeVoluntary isEqualToString:@""] || aforeVoluntary == nil)) {
        aforeVoluntary = [aforeVoluntary stringByReplacingOccurrencesOfString:@"," withString:@""];
        double aforeVoluntaryLong = [aforeVoluntary doubleValue];
        [RequestDict setObject:[NSNumber numberWithDouble:aforeVoluntaryLong] forKey:@"saldoAhorroVoluntarioAfore"];
    }
    
    if([NSJSONSerialization isValidJSONObject:RequestDict]){
        // Convert the JSON object to NSData
        NSData * httpBodyData = [NSJSONSerialization dataWithJSONObject:RequestDict options:0 error:nil];
        // set the http body
        [request setHTTPBody:httpBodyData];
    }
    
    [WSCaller executeServiceWithRequest:request successBlock:onSuccess errorBlock:onError];
    
}


@end
