//
//  ViewController+_FA.h
//  KokoTemplate
//
//  Created by Desarrollo Personal Mac_2 on 11/09/23.
//  Copyright © 2023 Kokonut. All rights reserved.
//

#import <UIKit/UIKit.h>
#import "OTPTextField.h"

@interface TwoFA: UIViewController

@property (nonatomic, copy) void (^completionBlock)(NSString *data);
@property (weak, nonatomic) IBOutlet OTPTextField *otpFile;
@property (weak, nonatomic) IBOutlet UILabel *lblFavorView;

@property (weak, nonatomic) IBOutlet UILabel *lblSegundos;
@property (weak, nonatomic) IBOutlet NSString *msjTelefono;
- (IBAction)OnClickCancel:(id)sender;
- (IBAction)OnTextChange:(id)sender;

@end
