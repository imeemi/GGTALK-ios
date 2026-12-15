//
//  OrayTalkUITabBarController.m
//  OrayTalk
//
//  Created by Ping Zhang on 05/06/2017.
//  Copyright © 2017 Ping Zhang. All rights reserved.
//

#import "OrayTalkUITabBarController.h"
#import "OrayTalkLoginUtility.h"
#import <Masonry/Masonry.h>


@interface OrayTalkUITabBarController()<BaseGlobalCacheDelegate>
{
    //UserCacheDelegate *cacheDelegate;
    BOOL firstLoad;
}
@end
@implementation OrayTalkUITabBarController
@synthesize recentChatListViewController;
@synthesize organizationViewController;
@synthesize contactsListViewController;
@synthesize groupListViewController;
-(void)viewWillAppear:(BOOL)animated
{
    [super viewWillAppear:animated];
    
    if(!firstLoad)
    {
        OrayTalkLoginUtility.sharedInstance.resourceCenter.clientGlobalCache.currentUser.userStatus = OrayTalkUserStatusOnline;
        if(![OrayTalkLoginUtility.sharedInstance.resourceCenter.clientGlobalCache.baseGlobalCacheDelegates containsObject:self])
            [OrayTalkLoginUtility.sharedInstance.resourceCenter.clientGlobalCache.baseGlobalCacheDelegates addObject:self];
        
        [OrayTalkLoginUtility.sharedInstance.resourceCenter.clientGlobalCache startRefreshFriendInfo:^{
            [OrayTalkLoginUtility executeToUpdateUI:^{
                [OrayTalkLoginUtility.sharedInstance.clientClobalCache saveUserLocalCache];
                [self batchLoadCompleted];
                for(UIViewController *viewController in self.viewControllers)
                    [viewController loadViewIfNeeded];
                firstLoad = YES;
                NSUInteger count = OrayTalkLoginUtility.sharedInstance.clientClobalCache.originUserLocalPersistence.recentMessagesCount;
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
    [OrayTalkLoginUtility.sharedInstance.resourceCenter.clientOutter requestOfflineMessage];
    //请求离线文件
    //正式通知好友，自己上线
    [OrayTalkLoginUtility.sharedInstance.resourceCenter.clientOutter changeMyStatus:OrayTalkLoginUtility.sharedInstance.resourceCenter.clientGlobalCache.currentUser.userStatus];
    
    //保存登录信息
    LogonUsersList* logonList = UserLocalPersistence.logonUserList;
    //LogonUsersList* loginList = [UserLocalPersistence loadLogonUserList];
    
    if(logonList)
    {
        id<IOrayTalkUser> currentUser = OrayTalkLoginUtility.sharedInstance.resourceCenter.clientGlobalCache.currentUser;
        [logonList updateLogonUser:currentUser.ID name:currentUser.name header:[GlobalResourceManager getHeadImageByUnit:currentUser]];
    }
    
    
    [NSThread sleepForTimeInterval:1];
}
@end
