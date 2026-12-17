//
//  SectionsVO.h
//  KokoTemplate
//
//  Created by Sergio on 07/01/22.
//  Copyright © 2022 Kokonut. All rights reserved.
//

#import "BaseWSResponseVO.h"
#import "SubSectionVO.h"

@interface SectionsVO : BaseWSResponseVO

@property (nonatomic, strong) NSString *seccion;
@property (nonatomic, strong) NSString *seccion_nombre;
@property (nonatomic, assign) int idu_seccion;
@property (nonatomic) NSMutableArray<SubSectionVO*>*subseccion;

@end
