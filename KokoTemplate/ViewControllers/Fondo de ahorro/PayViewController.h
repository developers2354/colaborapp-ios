//
//  PayViewController.h
//  KokoTemplate
//
//  Created by Sergio on 3/12/19.
//  Copyright © 2019 Kokonut. All rights reserved.
//

#import <UIKit/UIKit.h>

NS_ASSUME_NONNULL_BEGIN

@interface PayViewController : UIViewController <UITextFieldDelegate, WorkTimeOptionsViewControllerDelegate, DeskChatViewControllerDelegate>

@property (nonatomic, strong) NSString *margenCreditoString;
@property (nonatomic, strong) NSString *ahorroString;
@property (nonatomic, strong) NSString *fondoTrabajadorString;
@property (nonatomic, strong) NSString *fondoEmpresaString;
@property (nonatomic, strong) NSString *cuentaString;

@end

NS_ASSUME_NONNULL_END
