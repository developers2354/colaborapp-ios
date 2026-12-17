//
//  TopAlertViewController.m
//  KokoTemplate
//
//  Created by Christian on 19/01/18.
//  Copyright © 2018 Kokonut. All rights reserved.
//

#import "TopAlertViewController.h"





@interface TopAlertViewController (){
    UIViewController *currentController;
    BOOL isOpened;
    MiniAlertState state;
    
}
@property (weak, nonatomic) IBOutlet UILabel *lblTitle;

@end

@implementation TopAlertViewController

- (void)viewDidLoad {
    [super viewDidLoad];
    UITapGestureRecognizer *singleFingerTap =
    [[UITapGestureRecognizer alloc] initWithTarget:self
                                            action:@selector(handleSingleTap:)];
    [self.view addGestureRecognizer:singleFingerTap];
    self.view.frame = CGRectMake(0, 0, self.view.frame.size.width, self.view.frame.size.height+20);
    self.view.alpha = 0.0;
    // Do any additional setup after loading the view from its nib.
}

- (void)didReceiveMemoryWarning {
    [super didReceiveMemoryWarning];
    // Dispose of any resources that can be recreated.
}

-(void)openInView:(UIViewController*)controller{
    
    currentController = controller;

    [currentController.view addSubview:self.view];
    [self configureDefault];
    [UIView animateWithDuration:0.5
                          delay:0.0
                        options: UIViewAnimationOptionCurveEaseOut | UIViewAnimationOptionAllowUserInteraction
                        animations:^(void){
                            self.view.alpha = 1.0;
                         } completion:nil];
}


//The event handling method
- (void)handleSingleTap:(UITapGestureRecognizer *)recognizer
{
    ////NSLog(@"TOUCH!!!!");
}

-(void) setAlertState:(MiniAlertState)newState{
    state = newState;
}

-(void) setAlertTitle:(NSString*)currentTitle{
    [_lblTitle setText:currentTitle];
}

-(void) configureDefault{
    // Color
    
    switch (state) {
        case miniAlertNormal:
            self.view.backgroundColor = [UIColor whiteColor];
            break;
        case miniAlertOk:
        default:
            self.view.backgroundColor = [UIColor greenColor];
            break;
        case miniAlertError:
            self.view.backgroundColor = [UIColor redColor];
            break;
        case miniAlertWarning:
            self.view.backgroundColor = [UIColor yellowColor];
            break;
        
    }
    
    // Width
    CGRect screenRect = [[UIScreen mainScreen] bounds];
    CGFloat screenWidth = screenRect.size.width;
    CGRect frm = self.view.frame;
    frm.size.width = screenWidth;
    self.view.frame = frm;
    
}

-(void) closeFromSuperView{
        [UIView animateWithDuration:0.5 animations:^(void){
            CGRect frame = self.view.frame;
            frame.origin.y = -60;
            frame.size.height = 60;
            self.view.frame = frame;
        } completion:^(BOOL completion){
            [self.view removeFromSuperview];
        }];
    
    
}

@end
