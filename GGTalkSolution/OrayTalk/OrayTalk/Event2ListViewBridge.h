//
//  Event2ChatListBridge.h
//  OrayTalk
//
//  Created by Lawrence Zhang on 01/12/2017.
//  Copyright © 2017 Ping Zhang. All rights reserved.
//

#import <Foundation/Foundation.h>
#import "DefaultLastWordsComputer.h"
#import "GroupInfoViewController.h"
#import <ESFrameworkBoots_M/ESFrameworkBoots_M-Swift.h>
#import <OrayTalkGUI/OrayTalkGUI-Swift.h>
@interface Event2ListViewBridge<__covariant TUser : NSObject<IOrayTalkUser>*, __covariant TGroup : NSObject<IOrayTalkGroup>*, __covariant TOrg : NSObject<IOrayTalkOrgItem>*> : NSObject<IClientOutterDelegate, BaseGlobalCacheDelegate, OrganizationManagerDelegate, ListViewNotifyDelegate, UITabBarControllerDelegate>
{
    UnitListBox* _friendListBox;
    GroupListBox* _groupLisBox;
    RecentListBox* _recentListBox;
    OrgView* _orgView;
    ResourceCenter<TUser, TGroup, TOrg>* _resourceCenter;
    GroupInfoViewController* _groupInfoViewController;
    id<ILastWordsComputer> _lastWordsComputer;
    RecentListViewControllerNotify* _notify;
    UITabBarController* _tabBarController;
}
-(void)initUsingResource:(ResourceCenter<TUser, TGroup, TOrg>*)center friendUI:(UnitListBox*)friendListBox groupUI:(GroupListBox*)groupListBox recentUI:(RecentListBox*)recentListBox orgUI:(OrgView*)org listViewNotify:(RecentListViewControllerNotify*)notify  tabBarController:(UITabBarController*)tabBarController;
@property(nonatomic, strong)GroupInfoViewController* groupInfoViewController;
@property(nonatomic, strong, readonly)RecentListBox* recentListBox;
@end
