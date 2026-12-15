//
//  AppDelegate.m

//
//  Created by Ping Zhang on 09/02/2017.
//  Copyright © 2017 Ping Zhang. All rights reserved.
//

#import "AppDelegate.h"
#import "MBProgressHUD.h"
#import "RootViewController.h"
#import "Event2ListViewBridge.h"
#import "GGTalkUITabBarController.h"
#import "Event2ChatFormBridge.h"
#import "GGTalkLoginUtility.h"
#import <OMCSFramework/OMCSFramework.h>
#import "LeftMenuViewController.h"
#import "GGTalkLoginUtility.h"
#import <XGPush.h>
#import <Toast/Toast.h>
#import "MediaCommunicationChatViewController.h"
@interface AppDelegate()<XGPushDelegate>
{
    
   
}
@end

@implementation AppDelegate

- (BOOL)application:(UIApplication *)application willFinishLaunchingWithOptions:(NSDictionary<UIApplicationLaunchOptionsKey,id> *)launchOptions {
    
    return YES;
}

-(void)xgPushDidReceiveNotificationResponse:(id)response withCompletionHandler:(void (^)(void))completionHandler {
    UNNotificationRequest* notificationRequest = ((UNNotificationResponse*)response).notification.request;
    NSString* notificationString = (NSString*)[notificationRequest.content.userInfo objectForKey:@"custom"];
    if (notificationString) {
        NSString* fullUrl = [NSString stringWithFormat:@"http://test.com?%@", notificationString];
        NSURLComponents* components = [[NSURLComponents alloc]initWithString:fullUrl];
        NSArray<NSURLQueryItem *>* items = components.queryItems;
        NSString* speakerId = [items filteredArrayUsingPredicate:[NSPredicate predicateWithFormat:@"name == %@", @"MediaSpeakerID"]].firstObject.value;
        CommunicateType communicateType = [items filteredArrayUsingPredicate:[NSPredicate predicateWithFormat:@"name == %@", @"CommunicateType"]].firstObject.value.intValue;
        CommunicateMediaType mediaType = [items filteredArrayUsingPredicate:[NSPredicate predicateWithFormat:@"name == %@", @"CommunicateMediaType"]].firstObject.value.intValue;
        NSString* tag = [items filteredArrayUsingPredicate:[NSPredicate predicateWithFormat:@"name == %@", @"Tag"]].firstObject.value;
        ClientTypeEnum destClientType = [items filteredArrayUsingPredicate:[NSPredicate predicateWithFormat:@"name == %@", @"DestClientType"]].firstObject.value.intValue;
        ClientTypeEnum sourceClientType = [items filteredArrayUsingPredicate:[NSPredicate predicateWithFormat:@"name == %@", @"SourceClientType"]].firstObject.value.intValue;
        
        if (GGTalkLoginUtility.sharedInstance.clientClobalCache.currentUser.userStatus == OrayUserStatusOffline) {
            
            [self.window.rootViewController.view makeToast:@"暂未登陆，正在登录" duration:3 position:CSToastPositionCenter];
            dispatch_async(dispatch_get_global_queue(0, 0), ^{
                int num = 0;
                while (GGTalkLoginUtility.sharedInstance.clientClobalCache.currentUser.userStatus == OrayUserStatusOffline && num < 3) {
                    NSLog(@"user status: %d", GGTalkLoginUtility.sharedInstance.clientClobalCache.currentUser.userStatus);
                    num++;
                    [NSThread sleepForTimeInterval:1];
                }
                if(GGTalkLoginUtility.sharedInstance.clientClobalCache.currentUser.userStatus != OrayUserStatusOffline) {
                    [GGTalkLoginUtility executeToUpdateUI:^{
                        [self launchMediaRequestViewControllerWithSpeakId:speakerId communicateType:communicateType mediaType:mediaType tag:tag destClientType:destClientType sourceClientType:sourceClientType];
                    }];
                }
            });
        }
        else {
            [GGTalkLoginUtility executeToUpdateUI:^{
                [self launchMediaRequestViewControllerWithSpeakId:speakerId communicateType:communicateType mediaType:mediaType tag:tag destClientType:destClientType sourceClientType:sourceClientType];
            }];

        }
    }
}

-(void)launchMediaRequestViewControllerWithSpeakId:(NSString*) speakerId communicateType:(CommunicateType)communicateType mediaType:(CommunicateMediaType)mediaType tag:(NSString*)tag destClientType:(ClientTypeEnum) destClientType sourceClientType:(ClientTypeEnum)sourceClientType {
    if (mediaType == CommunicateMediaTypeGroupVideo) {
        if(mediaType == CommunicateMediaTypeRemoteControl || mediaType == CommunicateMediaTypeRemoteDisk || !tag ||  ![tag hasPrefix:@"*"]) {
            return;
        }
        id<IGroupChatForm> mediaController = nil;
        NSString* mediaGroupChatId = nil;
        NSArray<NSString*>* attendees = nil;
            
        NSArray<NSString*>* tagSeperated = [tag componentsSeparatedByString:@":"];
        mediaGroupChatId = tagSeperated[0];
        attendees = [tagSeperated[1] componentsSeparatedByString:@","];
    
        mediaController = [GGTalkLoginUtility.sharedInstance.resourceCenter.chatViewController getMediaCommunicateGroupChatViewController:mediaGroupChatId chatHostId:speakerId attendees:attendees createGroupMediaVCInd:true];
        ((UIViewController*)mediaController).modalPresentationStyle = UIModalPresentationFullScreen;
        mediaController.ownerVC = self.window.rootViewController;
        [self.window.rootViewController presentViewController:(UIViewController*)mediaController animated:YES completion:nil];
        [mediaController handleMediaCommunicateGroupChatWithSourceUserId:speakerId meidaType:mediaType commType:communicateType withTag:tag handleOnDeviceType:sourceClientType isEcho:YES];
    }
    else if(mediaType == CommunicateMediaTypeAudio || mediaType == CommunicateMediaTypeVideo) {
        id<IFriendChatForm> controller = [GGTalkLoginUtility.sharedInstance.resourceCenter.chatViewController getMediaCommunicateChatViewController:speakerId createInd:YES];
        ((UIViewController*)controller).modalPresentationStyle = UIModalPresentationFullScreen;
        controller.ownerVC = self.window.rootViewController;
        [self.window.rootViewController presentViewController:(UIViewController*)controller animated:YES completion:nil];
        //[self presentViewController:(UIViewController*)controller animated:YES completion:nil];
        [controller handleMediaCommunicate:mediaType commType:communicateType withTag:tag handleOnDeviceType:sourceClientType isEcho:NO];
    }
}
    
    

-(void)xgPushDidReceiveRemoteNotification:(id)notification withCompletionHandler:(void (^)(NSUInteger))completionHandler {
    
}
//-(void)xgPushDidUpsertAccountsByDict:(NSDictionary *)accountsDict error:(NSError *)error {
//    if (error == nil) {
//        NSLog(@"register account successfully");
//
//        [[XGPush defaultManager] setBadge:0];
//
//    }
//    else {
//        NSLog(@"register account failed");
//    }
//}
-(void)xgPushDidRegisteredDeviceToken:(NSString *)deviceToken xgToken:(NSString *)xgToken error:(NSError *)error {
    NSLog(@"register device successfully with push notification, deviceToken:%@ , xgToken: %@", deviceToken, xgToken);
    
    GGTalkLoginUtility.sharedInstance.deviceToken = deviceToken;
    GGTalkLoginUtility.sharedInstance.xgToken = xgToken;
}

-(void)xgPushDidFailToRegisterDeviceTokenWithError:(NSError *)error {
    GGTalkLoginUtility.sharedInstance.deviceToken = @"";
    GGTalkLoginUtility.sharedInstance.xgToken = @"";
}


- (BOOL)application:(UIApplication *)application didFinishLaunchingWithOptions:(NSDictionary *)launchOptions {
    // Override point for customization after application launch.
    
    
    [XGPush.defaultManager startXGWithAccessID:1600019581 accessKey:@"I091DFFR6R0S" delegate:self];
    if ([XGPush defaultManager].xgApplicationBadgeNumber > 0) {
            [XGPush defaultManager].xgApplicationBadgeNumber = 0;
    }
    
    

    [DBManagedContainer initializeForData];
    
    [UIActivityIndicatorView appearanceWhenContainedInInstancesOfClasses:@[[MBProgressHUD class]]].color = UIColor.whiteColor;
   
    
    if (@available(iOS 15.0, *)) {
        UINavigationBarAppearance* appearance = [[UINavigationBarAppearance alloc]init];
        [appearance configureWithOpaqueBackground];
        appearance.backgroundColor = RGBCOLOR(0, 181, 251);
        appearance.shadowColor = nil;
        UINavigationBar.appearance.standardAppearance = appearance;
        UINavigationBar.appearance.scrollEdgeAppearance = appearance;
        appearance.titleTextAttributes = @{
            NSFontAttributeName: [UIFont systemFontOfSize:18],
            NSForegroundColorAttributeName: UIColor.whiteColor
            };
    }
    else {
        UINavigationBar.appearance.barTintColor = RGBCOLOR(0, 181, 251);
    }
    
    
    UINavigationBar.appearance.backIndicatorImage = [[UIImage imageNamed:@"return_btn"] imageWithRenderingMode:UIImageRenderingModeAlwaysOriginal];
    UINavigationBar.appearance.backIndicatorTransitionMaskImage = [[UIImage imageNamed:@"return_btn"]imageWithRenderingMode:UIImageRenderingModeAlwaysOriginal];
    UINavigationBar.appearance.topItem.title = @"";
    
    
    [ResourceCenter orayUIAppearance:YES];
    
    self.window = [[UIWindow alloc]initWithFrame:UIScreen.mainScreen.bounds];
    self.window.backgroundColor = UIColor.whiteColor;
    [self.window makeKeyAndVisible];
    
    
    //UserLocalPersistence* persistence = [[UserLocalPersistence alloc]init];
    LogonUsersList* logonUsersList = GGTalkLoginUtility.sharedInstance.logonUserList;
    //LogonUsersList *logonUserList = [UserLocalPersistence loadLogonUserList];
    if(logonUsersList)
    {
        LogonUserInfo* autoLoginUser = [logonUsersList getAutoLogonUser];
        //如果存在自动登录的用户， 那么就取出来， 并且进行自动登录
        if(autoLoginUser)
        {
            MBProgressHUD *processingView = [[MBProgressHUD alloc]initWithView:self.window];
            processingView.removeFromSuperViewOnHide = YES;
            processingView.bezelView.style = MBProgressHUDBackgroundStyleBlur;
            processingView.bezelView.alpha = 0.1f;
            processingView.bezelView.color = UIColor.blackColor;
            processingView.mode = MBProgressHUDModeIndeterminate;
            processingView.label.text = @"";
            processingView.detailsLabel.text = @"";
            [processingView showAnimated:YES];

            [GGTalkLoginUtility.sharedInstance loginToServer:autoLoginUser.userId password:autoLoginUser.password serverAddr:autoLoginUser.serverAddress withRootWindow:self.window withSavedUserList:logonUsersList loginResultCallback:^(BOOL success, NSString* error){
                //如果登录失败
                if(!success)
                {
                    UINavigationController* mainNavigationViewController = [GGTalkLoginUtility.sharedInstance getNavigationViewController];
                    [mainNavigationViewController setNavigationBarHidden:YES];
                    NSDictionary *attributes=[NSDictionary dictionaryWithObjectsAndKeys:[UIColor whiteColor],NSForegroundColorAttributeName,nil];
                    
                    mainNavigationViewController.navigationBar.titleTextAttributes = attributes;
                    self.window.rootViewController = mainNavigationViewController;
                    [((GGTalkBaseViewController*)mainNavigationViewController.viewControllers.lastObject) showDetailedMsg:error title:@"登录失败"];
                }
            }];
        }
        //如果没有自动登录的用户， 那么就显示登录框
        else
        {
            UINavigationController* mainNavigationViewController = [GGTalkLoginUtility.sharedInstance getNavigationViewController];
            [mainNavigationViewController setNavigationBarHidden:YES];
            NSDictionary *attributes=[NSDictionary dictionaryWithObjectsAndKeys:[UIColor whiteColor],NSForegroundColorAttributeName,nil];
            
            mainNavigationViewController.navigationBar.titleTextAttributes = attributes;
            self.window.rootViewController = mainNavigationViewController;
        }
    }
    else
    {
        UINavigationController* mainNavigationViewController = [GGTalkLoginUtility.sharedInstance getNavigationViewController];
        [mainNavigationViewController setNavigationBarHidden:YES];
        NSDictionary *attributes=[NSDictionary dictionaryWithObjectsAndKeys:[UIColor whiteColor],NSForegroundColorAttributeName,nil];
        
        mainNavigationViewController.navigationBar.titleTextAttributes = attributes;
        self.window.rootViewController = mainNavigationViewController;
    }
    NSSetUncaughtExceptionHandler(&UncaughtExceptionHandlerForGGTalk);
   
    return YES;
}
void UncaughtExceptionHandlerForGGTalk(NSException *exception) {
    NSArray *arr = [exception callStackSymbols];
    NSString *reason = [exception reason];
    NSString *name = [exception name];
    NSLog(@"%@\n%@\n%@",arr, reason, name);
}



- (void)applicationWillResignActive:(UIApplication *)application {
    
    NSError *error;
    
   // [DBManagedObject.container.viewContext save:&error];
    
    if(error) NSLog(@"error is %@", error.description);
    
    //need to fix defect
    if(GGTalkLoginUtility.sharedInstance.eventChatListBridge && GGTalkLoginUtility.sharedInstance.eventChatListBridge.recentListBox)
        [GGTalkLoginUtility.sharedInstance.clientClobalCache saveUserLocalCache];
   
    
    // Sent when the application is about to move from active to inactive state. This can occur for certain types of temporary interruptions (such as an incoming phone call or SMS message) or when the user quits the application and it begins the transition to the background state.
    // Use this method to pause ongoing tasks, disable timers, and invalidate graphics rendering callbacks. Games should use this method to pause the game.
}


- (void)applicationDidEnterBackground:(UIApplication *)application {
    // Use this method to release shared resources, save user data, invalidate timers, and store enough application state information to restore your application to its current state in case it is terminated later.
    // If your application supports background execution, this method is called instead of applicationWillTerminate: when the user quits.
}


- (void)applicationWillEnterForeground:(UIApplication *)application {
    // Called as part of the transition from the background to the active state; here you can undo many of the changes made on entering the background.
}


- (void)applicationDidBecomeActive:(UIApplication *)application {
    // Restart any tasks that were paused (or not yet started) while the application was inactive. If the application was previously in the background, optionally refresh the user interface.
}

-(void)applicationDidReceiveMemoryWarning:(UIApplication *)application
{
    NSError *error;
    
    //[DBManagedObject.container.viewContext save:&error];
    
    if(error) NSLog(@"error is %@", error.description);
    
    //need to fix defect
    if(GGTalkLoginUtility.sharedInstance.eventChatListBridge && GGTalkLoginUtility.sharedInstance.eventChatListBridge.recentListBox)
           [GGTalkLoginUtility.sharedInstance.clientClobalCache saveUserLocalCache];
    
}

- (void)applicationWillTerminate:(UIApplication *)application {
    // Called when the application is about to terminate. Save data if appropriate. See also applicationDidEnterBackground:.
    // Saves changes in the application's managed object context before the application terminates.
    
    NSError *error;
    
    //[DBManagedObject.container.viewContext save:&error];
    
    [DBManagedContainer cleanUpCoreData];
    if(error) NSLog(@"error is %@", error.description);
    
    //need to fix defect
    if(GGTalkLoginUtility.sharedInstance.eventChatListBridge && GGTalkLoginUtility.sharedInstance.eventChatListBridge.recentListBox)
           [GGTalkLoginUtility.sharedInstance.clientClobalCache saveUserLocalCache];
   
}


#pragma mark - Core Data stack

/*
@synthesize persistentContainer = _persistentContainer;

*/

#pragma mark - Core Data Saving support


@end
