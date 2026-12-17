//
//  2FA.m
//  KokoTemplate
//
//  Created by Desarrollo Personal Mac_2 on 11/09/23.
//  Copyright © 2023 Kokonut. All rights reserved.
//

#import "TwoFA.h"

NSTimer *timer;
int currMinute;
int currSeconds;


@implementation TwoFA
- (void)viewDidLoad {
    [super viewDidLoad];

    [_lblFavorView setText:self.msjTelefono];
    //[_mainAlertView setBackgroundColor:[Colors coppelBlueAlertBackground]];
    currMinute=0;
    currSeconds=30;
    [self start];
}
- (IBAction)OnTextChange:(id)sender {
    NSString *otp = self.otpFile.text;
    NSUInteger characterCount = [otp length];
    if (characterCount == 6){
        [self dismissViewControllerAnimated:YES completion:^{
             // Aquí puedes notificar a FirstViewController con los datos
             if (self.completionBlock) {
                 self.completionBlock(otp);
             }
         }];
    }
}

- (IBAction)OnClickCancel:(id)sender {
    [self dismissViewControllerAnimated:YES completion:nil];
    
}

-(void)start
{
    timer=[NSTimer scheduledTimerWithTimeInterval:1 target:self selector:@selector(timerFired) userInfo:nil repeats:YES];

}
-(void)timerFired
{
    if(currSeconds>0)
    {
        currSeconds-=1;
        [_lblSegundos setText:[NSString stringWithFormat:@"%@%02d",@"Segundos: ",currSeconds]];
    }
    else
    {
        [timer invalidate];
        [self dismissViewControllerAnimated:YES completion:nil];
    }
}



// Luego, puedes definir un método para recibir el bloque de finalización
- (void)setCompletionBlock:(void (^)(NSString *data))completionBlock {
    _completionBlock = [completionBlock copy];
}
@end
