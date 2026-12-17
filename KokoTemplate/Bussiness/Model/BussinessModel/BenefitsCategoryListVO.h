//
//  BenefitsCategoryListVO.h
//  KokoTemplate
//
//  Created by Sergio on 10/30/18.
//  Copyright © 2018 Kokonut. All rights reserved.
//

#import "BaseWSResponseVO.h"
#import "BenefitsCupponListVO.h"

NS_ASSUME_NONNULL_BEGIN

@interface BenefitsCategoryListVO : BaseWSResponseVO

@property (nonatomic, assign) int cve;
@property (nonatomic, strong) NSString *descripcion;
@property (nonatomic, strong) NSString *logo;
@property (nonatomic, strong) NSString *nombre;
@property (nonatomic) NSMutableArray<BenefitsCupponListVO*>*servicios;

@end

NS_ASSUME_NONNULL_END
