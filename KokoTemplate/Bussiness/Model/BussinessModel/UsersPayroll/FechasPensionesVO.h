//
//  FechasPensionesVO.h
//  KokoTemplate
//
//  Created by Christian Fernandez on 09/08/18.
//  Copyright © 2018 Kokonut. All rights reserved.
//

#import <Foundation/Foundation.h>

@interface FechasPensionesVO : BaseWSResponseVO

@property(nonatomic, strong) NSString *baseretencion;
@property(nonatomic, strong) NSNumber *porcentaje;
@property(nonatomic, strong) NSString *retencionpension;

@end
