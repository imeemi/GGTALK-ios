//
//  Event2ChatListBridge.h

//
//  Created by Lawrence Zhang on 01/12/2017.
//  Copyright © 2017 Ping Zhang. All rights reserved.
//

#import <Foundation/Foundation.h>
#import "DefaultLastWordsComputer.h"
#import "GroupInfoViewController.h"
#import <ESFrameworkBoots_M/ESFrameworkBoots_M-Swift.h>
#import <GGTalkGUI/GGTalkGUI-Swift.h>
@interface Event2ListViewBridge<__covariant TUser : NSObject<IOrayUser>*, __covariant TGroup : NSObject<IOrayGroup>*, __covariant TOrg : NSObject<IOrayOrgItem>*> : NSObject<IClientOutterDelegate, BaseGlobalCacheDelegate,  ListViewNotifyDelegate, UITabBarControllerDelegate>
{
    UnitListBox* _friendListBox;
    GroupListBox* _groupLisBox;
    RecentListBox* _recentListBox;
    
    ResourceCenter<TUser, TGroup, TOrg>* _resourceCenter;
    GroupInfoViewController* _groupInfoViewController;
    id<ILastWordsComputer> _lastWordsComputer;
    RecentListViewControllerNotify* _notify;
    UITabBarController* _tabBarController;
}
-(void)initUsingResource:(ResourceCenter<TUser, TGroup, TOrg>*)center friendUI:(UnitListBox*)friendListBox groupUI:(GroupListBox*)groupListBox recentUI:(RecentListBox*)recentListBox listViewNotify:(RecentListViewControllerNotify*)notify  tabBarController:(UITabBarController*)tabBarController;
@property(nonatomic, strong)GroupInfoViewController* groupInfoViewController;
@property(nonatomic, strong, readonly)RecentListBox* recentListBox;
@end
