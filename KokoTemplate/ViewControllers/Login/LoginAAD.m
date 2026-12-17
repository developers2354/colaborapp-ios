//
//  LoginAAD.m
//  KokoTemplate
//
//  Created by Desarrollo Personal Mac_2 on 28/09/23.
//  Copyright © 2023 Kokonut. All rights reserved.
//
#import <MSAL/MSAL.h>
#import "SampleMSALUtil.h"
#import "LoginAAD.h"
#import "SampleMSALUtil.h"



@interface LoginAAD ()
@property (weak, nonatomic) IBOutlet UIButton *btnLogin;
- (IBAction)onLogin:(id)sender;

@property (strong, nonatomic) IBOutlet UILabel *_nameLabel;
@end

@implementation LoginAAD


- (void)viewDidLoad {
    [super viewDidLoad];
    // Do any additional setup after loading the view.
}
- (void)didReceiveMemoryWarning {
    [super didReceiveMemoryWarning];
    // Dispose of any resources that can be recreated.
}
/*
#pragma mark - Navigation

// In a storyboard-based application, you will often want to do a little preparation before navigation
- (void)prepareForSegue:(UIStoryboardSegue *)segue sender:(id)sender {
    // Get the new view controller using [segue destinationViewController].
    // Pass the selected object to the new view controller.
}
*/

- (IBAction)onLogin:(id)sender {
    //NSLog(@"BTN LOGIN");
   
        
    if ( [[SampleMSALUtil sharedUtil] currentAccount:nil])
    {
        [self getToken];
        __nameLabel.text = [NSString stringWithFormat:@"Welcome, %@", [[SampleMSALUtil sharedUtil] currentAccount:nil].username];
        
    }
    else
    {
        [self callLogin];
    }
 

}
-(void)getToken{

}
-(void)callLogin{
    //NSLog(@"APILOGIN callLogin");
    [[SampleMSALUtil sharedUtil] signInAccountWithParentController:self completion:^(MSALAccount *account, NSString *token, NSError *error)
    {
         if (error)
         {
             // Don't bother showing an error if the user cancels the sign in flow.
             if (!([error.domain isEqualToString:MSALErrorDomain] && error.code == MSALErrorUserCanceled))
             {
                 [self showDialogForError:error];
             }
             
             return;
         }
        //NSLog(@"ADD-TOKEN %@ ",token);
         __nameLabel.text = [NSString stringWithFormat:@"Welcome, %@", [[SampleMSALUtil sharedUtil] currentAccount:nil].username];
    }];
}
    
-(void)showDialogForError:(NSError *)error
    {
        (void)error;
        // Launching this UIAlert can cause problems if it happens right around the same time some other
        // UI is trying to launch, and for now is disabled.
        __block UIAlertController *alert =
        [UIAlertController alertControllerWithTitle:error.localizedDescription
                                            message:error.localizedFailureReason
                                     preferredStyle:UIAlertControllerStyleAlert];
        
        [alert addAction:[UIAlertAction actionWithTitle:@"OK"
                                                  style:UIAlertActionStyleDefault
                                                handler:nil]];
        
        [self presentViewController:alert
                           animated:YES
                         completion:nil];
        
        //NSLog(@"App error: %@", error);
        
}
- (void)getJSON:(NSString *)token
{
    [self getData:token completionHandler:^(NSData *data, NSError *error) {
        if (error)
        {
            //completionBlock(nil, error);
            return;
        }
       
        NSError *localError = nil;
        NSDictionary *json = [NSJSONSerialization JSONObjectWithData:data options:0 error:&localError];
        //NSLog(@"%@",json);
    }];
}

- (void)getData:(NSString *)token completionHandler:(void (^)(NSData *, NSError *))completionBlock
{
    NSMutableURLRequest *urlRequest = [NSMutableURLRequest new];
    NSString *urlString =  @"https://graph.microsoft.com/v1.0/me?$select=employeeId";
    urlRequest.URL = [NSURL URLWithString:urlString];
    urlRequest.HTTPMethod = @"GET";
    urlRequest.allHTTPHeaderFields = @{ @"Authorization" : [NSString stringWithFormat:@"Bearer %@", token] };
    
    NSURLSession *session = [NSURLSession sharedSession];
    
    NSURLSessionDataTask *task =
    [session dataTaskWithRequest:urlRequest
               completionHandler:^(NSData * _Nullable data, NSURLResponse * _Nullable response, NSError * _Nullable error)
     {
         if (error)
         {
             completionBlock(nil, error);
             return;
         }
         
         NSHTTPURLResponse *httpResponse = (NSHTTPURLResponse *)response;
         if (httpResponse.statusCode != 200)
         {
             NSDictionary *json = [NSJSONSerialization JSONObjectWithData:data options:0 error:nil];
             //completionBlock(nil, [NSError errorWithDomain:SampleGraphErrorDomain code:httpResponse.statusCode userInfo:json[@"error"]]);
             return;
         }
         
         completionBlock(data, nil);
     }];
    [task resume];
}
@end
