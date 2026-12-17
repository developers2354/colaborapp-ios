//
//  BeneficiosCuponModalViewController.h
//  KokoTemplate
//
//  Created by Sergio on 10/25/18.
//  Copyright © 2018 Kokonut. All rights reserved.
//

#import <UIKit/UIKit.h>

@protocol BenefitsCupponDelegate <NSObject>
@optional
-(void)expireSession;
@end

NS_ASSUME_NONNULL_BEGIN

@interface BeneficiosCuponModalViewController : UIViewController <UIScrollViewDelegate, UITextViewDelegate>

@property (nonatomic, weak) NSString *idEmpresa;
@property (nonatomic, weak) NSString *keyService;
@property (nonatomic, weak) NSString *cityString;
@property (nonatomic, weak) NSString *stateString;
@property(nonatomic,weak)id <BenefitsCupponDelegate>delegate;

@end

NS_ASSUME_NONNULL_END
