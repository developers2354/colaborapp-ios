//
//  SimplePersistance.h
//  KokoTemplate
//
//  Created by Christian on 17/11/17.
//  Copyright © 2017 Kokonut. All rights reserved.
//

#import <Foundation/Foundation.h>
#import "LegalsVO.h"
#import "UserVO.h"
#import "ProfileVO.h"

@interface SimplePersistance : NSObject

+(void) setColaborador:(ProfileVO*)profileNewVO;
+(void) setBeneficiosDesdeMenu:(Boolean)bdm;
+(void) resetColaborador;
+(void) setToken:(NSString*)token;
+(void) setTokenFirebase:(NSString*)token;
+(NSString*) getTokenFirebase;
+(void) saveTopics:(NSString*)topic tipo:(int)tipo;


+(UserVO*) GetUserInfo;
+(void)saveTokenUser:(NSString*)token;
+(NSString*)getTokenUser;
+(void)deleteToken;
+(NSString*)getTokenType;
+(NSString*)getRefreshToken;
+(void)deleteRefreshToken;
+(UserVO*) GetAppConfig;

+(void) SaveLegals:(NSMutableArray *)legalArray;
+(NSMutableArray*) GetLegals;

@end
