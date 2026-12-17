//
//  WithdrawViewController.h
//  KokoTemplate
//
//  Created by Sergio on 3/7/19.
//  Copyright © 2019 Kokonut. All rights reserved.
//

#import <UIKit/UIKit.h>


NS_ASSUME_NONNULL_BEGIN

@interface WithdrawViewController : UIViewController <UITextFieldDelegate, DeskChatViewControllerDelegate >

@property (weak, nonatomic) IBOutlet UILabel *lblTimer;

- (IBAction)btnCancelarOtp:(id)sender;

@property (nonatomic, strong) NSString *margenString;
@property (nonatomic, strong) NSString *ahorroString;

@end

NS_ASSUME_NONNULL_END
