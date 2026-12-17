//
//  MyMovementsVO.h
//  KokoTemplate
//
//  Created by Sergio on 02/02/22.
//  Copyright © 2022 Kokonut. All rights reserved.
//

#import "BaseWSResponseVO.h"

@interface MyMovementsVO : BaseWSResponseVO

@property (nonatomic, strong) NSString *fecha;
@property (nonatomic, strong) NSString *concepto;
@property (nonatomic, assign) int importe;
@property (nonatomic, assign) double folio;

@end
