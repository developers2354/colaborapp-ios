//
//  SectionItems.h
//  KokoTemplate
//
//  Created by Sergio on 07/01/22.
//  Copyright © 2022 Kokonut. All rights reserved.
//

#import <Realm/Realm.h>
#import "SubSectionsItems.h"

RLM_ARRAY_TYPE(SubSectionsItems)

@interface SectionItems : RLMObject

@property (nonatomic, strong) NSString *seccion;
@property (nonatomic, strong) NSString *seccion_nombre;
@property (nonatomic, assign) int idu_seccion;
@property (nonatomic) RLMArray<SubSectionsItems *><SubSectionsItems>*subseccion;


@end
