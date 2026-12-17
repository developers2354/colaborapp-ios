//
//  TopicsHandler.m
//  KokoTemplate
//
//  Created by Desarrollo Personal Mac_2 on 08/10/24.
//  Copyright © 2024 Kokonut. All rights reserved.
//

#import "TopicsHandler.h"
@implementation TopicsHandler

+(void)validarTopicos{
    
   // if(user.Puesto != nil && ![user.Puesto isEqualToString:@"<null>"])
    NSUserDefaults *defaults = [NSUserDefaults standardUserDefaults];
    Colaborador *colaborador = [Colaborador sharedInstance];
    
    NSString *topicCentro = [defaults stringForKey:@"userTopicCentro"];
    NSString *topicCiudad = [defaults stringForKey:@"userTopicCiudad"];
    NSString *topicRegion = [defaults stringForKey:@"userTopicRegion"];
    NSString *topicSeccion = [defaults stringForKey:@"userTopicSeccion"];
    
    NSString* tcentro = [NSString stringWithFormat:@"centro-%d", colaborador.Centro];
    NSString* tciudad = [NSString stringWithFormat:@"ciudad-%d", colaborador.ciudad] ;
    NSString* tregion = [NSString stringWithFormat:@"region-%d", colaborador.region];
    NSString* tseccion = [NSString stringWithFormat:@"seccion-%d", colaborador.seccion];
    
    
    if(topicCentro != nil && ![topicCentro isEqualToString:@"<null>"]){
            if(![topicCentro isEqualToString:tcentro]){
                [self unsuscribeTopic:tcentro];
                [self suscribeTopic:tcentro tipo:1];
            }
        }else{
            [self suscribeTopic:tcentro tipo:1];
            
        }
        if(topicCiudad != nil && ![topicCiudad isEqualToString:@"<null>"]){
            if(![topicCiudad isEqualToString:tciudad]){
                [self unsuscribeTopic:tciudad];
                [self suscribeTopic:tciudad tipo:2];
            }
        }else{
            [self suscribeTopic:tciudad tipo:2];
        }
        if(topicRegion != nil && ![topicRegion isEqualToString:@"<null>"]){
            if(![topicRegion isEqualToString:tregion]){
                [self unsuscribeTopic:tregion];
                [self suscribeTopic:tregion tipo:3];
            }
        }else{
            [self suscribeTopic:tregion tipo:3];
        }
        if(topicSeccion != nil && ![topicSeccion isEqualToString:@"<null>"]){
            if(![topicSeccion isEqualToString:tseccion]){
                [self unsuscribeTopic:tseccion];
                [self suscribeTopic:tseccion tipo:4];
            }
    }else{
        [self suscribeTopic:tseccion tipo:4];
    }

}
+(void)suscribeTopic:(NSString*)topic tipo:(int)tipo{
    [[FIRMessaging messaging] subscribeToTopic:topic  completion:^(NSError * _Nullable error) {
        if (error != nil) {
            NSLog(@"Error al registrar : %@",topic);
        } else {
            NSLog(@"Device registrado : %@",topic);
            [SimplePersistance saveTopics:topic tipo:tipo];
        }
    }];
}

+(void)unsuscribeTopic:(NSString*)topic{
    [[FIRMessaging messaging] unsubscribeFromTopic:topic  completion:^(NSError * _Nullable error) {
        if (error != nil) {
            NSLog(@"Error al desuscribir");
        } else {
            NSLog(@"Device desuscrito");
        }
    }];
}
@end
