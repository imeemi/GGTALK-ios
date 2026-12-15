//
//UITabBarController.m

//
//  Created by Ping Zhang on 05/06/2017.
//  Copyright © 2017 Ping Zhang. All rights reserved.
//

#import "GGTalkUITabBarController.h"
#import "GGTalkLoginUtility.h"
#import <Masonry/Masonry.h>


@interface GGTalkUITabBarController()<BaseGlobalCacheDelegate>
{
    //UserCacheDelegate *cacheDelegate;
    BOOL firstLoad;
}
@end
@implementation GGTalkUITabBarController
@synthesize recentChatListViewController;
@synthesize contactsListViewController;
@synthesize groupListViewController;
-(void)viewWillAppear:(BOOL)animated
{
    [super viewWillAppear:animated];
    
    if(!firstLoad)
    {
        GGTalkLoginUtility.sharedInstance.resourceCenter.clientGlobalCache.currentUser.userStatus = OrayUserStatusOnline;
        if(![GGTalkLoginUtility.sharedInstance.resourceCenter.clientGlobalCache.baseGlobalCacheDelegates containsObject:self])
            [GGTalkLoginUtility.sharedInstance.resourceCenter.clientGlobalCache.baseGlobalCacheDelegates addObject:self];
        
        [GGTalkLoginUtility.sharedInstance.resourceCenter.clientGlobalCache startRefreshFriendInfo:^{
            [GGTalkLoginUtility executeToUpdateUI:^{
                [GGTalkLoginUtility.sharedInstance.clientClobalCache saveUserLocalCache];
                [self batchLoadCompleted];
                for(UIViewController *viewController in self.viewControllers)
                    [viewController loadViewIfNeeded];
                firstLoad = YES;
                NSUInteger count = GGTalkLoginUtility.sharedInstance.clientClobalCache.originUserLocalPersistence.recentMessagesCount;
                if(count > 0){
                    self.recentChatListViewController.tabBarItem.badgeValue = [NSString stringWithFormat:@"%lu", (unsigned long)count];
                }
            }];
            
        }];
    }
    
    self.navigationController.navigationBar.barTintColor = RGBCOLOR(0, 181, 251);
    
}
-(void)viewDidLoad
{
    
}

-(void)batchLoadCompleted
{
    //请求离线消息
    [GGTalkLoginUtility.sharedInstance.resourceCenter.clientOutter requestOfflineMessage];
    //请求离线文件
    //正式通知好友，自己上线
    [GGTalkLoginUtility.sharedInstance.resourceCenter.clientOutter changeMyStatus:GGTalkLoginUtility.sharedInstance.resourceCenter.clientGlobalCache.currentUser.userStatus];
    
    //保存登录信息
    LogonUsersList* logonList = UserLocalPersistence.logonUserList;
    //LogonUsersList* loginList = [UserLocalPersistence loadLogonUserList];
    
    if(logonList)
    {
        id<IOrayUser> currentUser = GGTalkLoginUtility.sharedInstance.resourceCenter.clientGlobalCache.currentUser;
        [logonList updateLogonUser:currentUser.ID name:currentUser.name header:[GlobalResourceManager getHeadImageByUnit:currentUser]];
    }
    
    
    [NSThread sleepForTimeInterval:1];
}
@end
