//
//  SceneDelegate.m
//  KokoTemplate
//
//  Created by JESUS MANUEL CORTEZ NUÑEZ on 27/11/26.
//  Copyright © 2026 Coppel. All rights reserved.
//

#import "SceneDelegate.h"
#import "AppDelegate.h"

@implementation SceneDelegate

- (void)scene:(UIScene *)scene willConnectToSession:(UISceneSession *)session options:(UISceneConnectionOptions *)connectionOptions {
    if (![scene isKindOfClass:[UIWindowScene class]]) {
        return;
    }
    UIWindowScene *windowScene = (UIWindowScene *)scene;
    AppDelegate *appDelegate = (AppDelegate *)UIApplication.sharedApplication.delegate;

    if (appDelegate.window != nil) {
        self.window = appDelegate.window;
        self.window.windowScene = windowScene;
    } else {
        self.window = [[UIWindow alloc] initWithWindowScene:windowScene];
        appDelegate.window = self.window;
    }
    [self.window makeKeyAndVisible];
}

@end
