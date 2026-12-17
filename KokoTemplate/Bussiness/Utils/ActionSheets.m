//
//  ActionSheets.m
//  KokoTemplate
//
//  Created by Sergio on 12/1/17.
//  Copyright © 2017 Kokonut. All rights reserved.
//

#import "ActionSheets.h"

@implementation ActionSheets
@synthesize delegate = _delegate;

-(void)showActionSheet:(UIViewController*)viewController
{
    UIAlertController *actionSheet = [UIAlertController alertControllerWithTitle:@"Selecciona una opción" message:nil preferredStyle:UIAlertControllerStyleActionSheet];
    
    [actionSheet addAction:[UIAlertAction actionWithTitle:@"Cancelar" style:UIAlertActionStyleCancel handler:^(UIAlertAction *action) {
        
        [_delegate optionSelectedFromAction:ActionSheetCancel];
        [actionSheet dismissViewControllerAnimated:YES completion:nil];
    }]];
    
    [actionSheet addAction:[UIAlertAction actionWithTitle:@"Cámara" style:UIAlertActionStyleDefault handler:^(UIAlertAction *action) {
        [_delegate optionSelectedFromAction:ActionSheetTakePicture];
        [actionSheet dismissViewControllerAnimated:YES completion:nil];
    }]];
    
    [actionSheet addAction:[UIAlertAction actionWithTitle:@"Biblioteca" style:UIAlertActionStyleDefault handler:^(UIAlertAction *action) {
        [_delegate optionSelectedFromAction:ActionSheetFromLibrary];
        [actionSheet dismissViewControllerAnimated:YES completion:nil];
    }]];
    
    [viewController presentViewController:actionSheet animated:YES completion:nil];
}

+(void)shareContentWithUrl:(NSString *)urlString andView:(UIViewController *)viewController
{
    //    NSArray* sharedObjects= @[urlString];
    //
    //    UIActivityViewController *activityViewController = [[UIActivityViewController alloc]                                                                initWithActivityItems:sharedObjects applicationActivities:nil];
    //    activityViewController.excludedActivityTypes = nil;
    //    activityViewController.popoverPresentationController.sourceView = viewController.view;
    //    [viewController presentViewController:activityViewController animated:YES completion:nil];
    
    NSURL *URL = [NSURL URLWithString:[NSString stringWithFormat:@"%@", urlString]];
    NSArray *activityItems = [NSArray arrayWithObjects:URL, nil];
    UIActivityViewController *activityViewController = [[UIActivityViewController alloc] initWithActivityItems:activityItems applicationActivities:nil];
    
    [viewController presentViewController:activityViewController animated:YES completion:nil];
    
}

//+(NSString*) formatDateStringWithFormat:(__nullable NSString*) format{
//    
//    if(format == nil)
//        format = @"YYYY-mm-dd";
//    
//        
//}

@end
