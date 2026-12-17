//
//  SubSectionsItems.h
//  KokoTemplate
//
//  Created by Sergio on 07/01/22.
//  Copyright © 2022 Kokonut. All rights reserved.
//

#import <Realm/Realm.h>

@interface SubSectionsItems : RLMObject

@property (nonatomic, strong) NSString *subseccion_nombre;
@property (nonatomic, strong) NSString *cve_subseccion;
@property (nonatomic, assign) int idu_subseccion;

@end
