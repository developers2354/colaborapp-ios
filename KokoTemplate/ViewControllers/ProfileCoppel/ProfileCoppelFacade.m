//
//  ProfileCoppelFacade.m
//  KokoTemplate
//
//  Created by Sergio on 7/24/18.
//  Copyright © 2018 Kokonut. All rights reserved.
//

#import "ProfileCoppelFacade.h"
#import "ConfiguracionEndPointsStatic.h"
#import "Colaborador.h"
#import "FirebaseRC.h"
#import <FirebaseMessaging/FirebaseMessaging.h>
@implementation ProfileCoppelFacade

+ (void)profileInfoAndLogOut:(NSString *)number mail:(NSString*)mail option:(int)option so_dispositivo:(NSNumber*)so_dispositivo successBlock:(ResponseBlock)onSuccess errorBlock:(ResponseBlock)onError {
    Colaborador *colaborador =  [Colaborador sharedInstance];
    NSLog(@"token de firebase: %@", [Colaborador sharedInstance].tokenFirebase);
    NSString *version = [[[NSBundle mainBundle] infoDictionary] objectForKey:@"CFBundleShortVersionString"];
    NSString *urlFirebase = [NSString stringWithFormat:@"%@%@", URL_MAINV2, ENDPOINT_PROFILE];
    NSURL *url = [NSURL URLWithString:[NSString stringWithFormat:@"%@",urlFirebase]];


    NSMutableURLRequest *request = [NSMutableURLRequest requestWithURL:url];
    [request setHTTPMethod:@"POST"];
    NSString *accept = @"application/json";
    [request addValue:accept forHTTPHeaderField:@"Content-Type"];

    NSString *apiVersion = [FirebaseRC apiVersionForModule:@"clb-perfil"];
    NSMutableDictionary *RequestDict = [[NSMutableDictionary alloc] init];
    [RequestDict setObject:number forKey:@"num_empleado"];
    [RequestDict setObject:mail forKey:@"correo"];
    [RequestDict setObject:version forKey:@"version"];
    [RequestDict setObject:@0 forKey:@"so_dispositivo"];
    [RequestDict setObject:[NSNumber numberWithInt:option] forKey:@"opcion"];
    NSString *firebaseToken =  [NSString stringWithFormat:@"%@", colaborador.tokenFirebase];
    // Si el singleton todavía no tiene el token (carrera async al arranque),
    // usamos el que el SDK de Firebase ya tiene cacheado de forma síncrona.
    if (firebaseToken.length == 0 || [firebaseToken isEqualToString:@"(null)"] || [firebaseToken isEqualToString:@"<null>"]) {
        NSString *cachedToken = [FIRMessaging messaging].FCMToken;
        if (cachedToken.length > 0) {
            firebaseToken = cachedToken;
            [SimplePersistance setTokenFirebase:cachedToken];
        }
    }
    [RequestDict setObject:firebaseToken forKey:@"id_firebase"];
    //NSString *version = [[[NSBundle mainBundle] infoDictionary] objectForKey:@"CFBundleShortVersionString"];
    [RequestDict setObject:version forKey:@"version"];

//    if (so_dispositivo != nil) {
//         [RequestDict setObject:so_dispositivo forKey:@"so_dispositivo"];
//    }

    if([NSJSONSerialization isValidJSONObject:RequestDict]){
        // Convert the JSON object to NSData
        NSData * httpBodyData = [NSJSONSerialization dataWithJSONObject:RequestDict options:0 error:nil];
        // set the http body
        [request setHTTPBody:httpBodyData];
        [request addValue:apiVersion forHTTPHeaderField:@"X-Coppel-Version"];
    }

    [WSCaller executeServiceWithRequest:request successBlock:onSuccess errorBlock:onError];

}

@end
