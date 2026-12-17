//
//  AskPermissionsViewController.m
//  KokoTemplate
//
//  Created by Christian on 02/01/18.
//  Copyright © 2018 Kokonut. All rights reserved.
//

#import "AskPermissionsViewController.h"

@interface AskPermissionsViewController ()

@end

@implementation AskPermissionsViewController

@synthesize type = _type;
@synthesize completitionSuccess = _completitionSuccess;
@synthesize completitionError = _completitionError;

- (void)viewDidLoad {
    [super viewDidLoad];
    _completitionError = nil;
    _completitionSuccess = nil;
    // Do any additional setup after loading the view from its nib.
}

-(void)viewWillAppear:(BOOL)animated{
    [super viewWillAppear:animated];
    switch (_type) {
        case PermissionTypeCamera:
            // Ask Camera Permissions
            [self grantPermissionsForCamera];
            break;
        case PermissionTypeGps:
            [self grantPermissionsForGPS];
            break;
        case PermissionTypeLibrary:
            [self grantPermissionsForCamera];
            break;
        default:
            break;
    }
}

-(void)grantPermissionsForLibrary
{
    [PHPhotoLibrary requestAuthorization:^(PHAuthorizationStatus status) {
        //[AskPermissionsViewController showPermissioNSLogic:PermissionTypeLibrary];
        if (status != PHAuthorizationStatusAuthorized)
            [self dismissViewControllerAnimated:YES completion:nil];
    }];
}

-(void)grantPermissionsForCamera
{
    NSString *mediaType = AVMediaTypeVideo;
    [AVCaptureDevice requestAccessForMediaType:mediaType completionHandler:^(BOOL granted) {
        dispatch_async(dispatch_get_main_queue(), ^(void) {
        if(granted){
            //if(_completitionSuccess) _completitionSuccess();
            [self dismissViewControllerAnimated:YES completion:nil];
            if(_Success != nil)
                _Success();
        } else {
            [self dismissViewControllerAnimated:YES completion:nil];
            [self showPermissioNSLogic:PermissionTypeCamera];
            if(_Error != nil)
                _Error();
        }
        });
    }];
}

-(void)grantPermissionsForGPS
{
   if ([CLLocationManager authorizationStatus] == kCLAuthorizationStatusDenied)
    {
        [self dismissViewControllerAnimated:YES completion:nil];
        [self showPermissioNSLogic:PermissionTypeGps];
        
    }
    else if ([CLLocationManager authorizationStatus] == kCLAuthorizationStatusAuthorizedWhenInUse)
    {
        self.locationManager.delegate = self;
        [self.locationManager requestWhenInUseAuthorization];
    }else{
        self.locationManager.delegate = self;
        [self.locationManager requestWhenInUseAuthorization];
    }
}

-(void)locationManager:(CLLocationManager *)manager didChangeAuthorizationStatus:(CLAuthorizationStatus)status {
    if (status == kCLAuthorizationStatusDenied) {
        [self dismissViewControllerAnimated:YES completion:nil];
        if(_Error != nil)
            _Error();
    }
    else if (status == kCLAuthorizationStatusAuthorizedWhenInUse) {
        [self dismissViewControllerAnimated:YES completion:nil];
        if(_Success != nil)
            _Success();
    }else{
        [self dismissViewControllerAnimated:YES completion:nil];
        [self showPermissioNSLogic:PermissionTypeGps];
        if(_Error != nil)
            _Error();
    }
}

-(void)showPermissioNSLogic:(PermissionType)permissionType
{
    AlertViewController *alert = [[AlertViewController alloc] initWithNibName:@"AlertViewController" bundle:[NSBundle mainBundle]];
    //LanguageSinglenton *languageSinglenton = [[LanguageSinglenton alloc] init];
    alert.askPermissions = YES;
    [alert setOkButton:^{
        if(permissionType == PermissionTypeGps)
            if(_Error != nil)
                _Error();
        [[UIApplication sharedApplication] openURL:[NSURL URLWithString:UIApplicationOpenSettingsURLString] options:@{} completionHandler:nil];
    }];
    
    alert.modalPresentationStyle = UIModalPresentationFullScreen;
    alert.modalPresentationStyle = UIModalPresentationCustom;
    [self presentViewController:alert animated:YES completion:nil];
}


- (void)didReceiveMemoryWarning {
    [super didReceiveMemoryWarning];
    // Dispose of any resources that can be recreated.
}

+(BOOL) haveCameraPermission{
    NSString *mediaType = AVMediaTypeVideo;
    AVAuthorizationStatus authStatus = [AVCaptureDevice authorizationStatusForMediaType:mediaType];
    
    if(authStatus == AVAuthorizationStatusAuthorized)
    {
        return YES;
    } else if(authStatus == AVAuthorizationStatusDenied)
    {   
        return NO;
    } else if(authStatus == AVAuthorizationStatusRestricted)
    {
        return NO;
    } else if(authStatus == AVAuthorizationStatusNotDetermined)
    {
        return NO;
    } else {
        return NO;
    }
}

+(BOOL) haveGaleryPermission{
    PHAuthorizationStatus status = [PHPhotoLibrary authorizationStatus];
    if(status == PHAuthorizationStatusNotDetermined)
    {
        return NO;
    } else if (status == PHAuthorizationStatusAuthorized)
    {
        return YES;
    } else if (status == PHAuthorizationStatusRestricted)
    {
        return NO;
    } else if (status == PHAuthorizationStatusDenied) {
        return NO;
    }else{
        return NO;
    }
}

+(BOOL) haveGPSPermission{
    //return !([CLLocationManager authorizationStatus]==kCLAuthorizationStatusDenied);
    if ([CLLocationManager authorizationStatus] == kCLAuthorizationStatusDenied)
    {
        return NO;
    }
    else if ([CLLocationManager authorizationStatus] == kCLAuthorizationStatusAuthorizedWhenInUse)
    {
        return YES;
    }else
        return NO;
}

@end
