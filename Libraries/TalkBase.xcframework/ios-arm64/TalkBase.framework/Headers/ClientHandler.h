//
//  ClientHandler.h
//  OrayTalk
//
//  Created by Ping Zhang on 23/05/2017.
//  Copyright © 2017 Ping Zhang. All rights reserved.
//

#import <Foundation/Foundation.h>
//#import "OrayTalkCommon.h"
#import <ESFramework_M/ESFramework_M.h>
#import <ESFrameworkBoots_M/ESFrameworkBoots_M-Swift.h>
@class ResourceCenter;
@class RecentListViewControllerNotify;
@protocol IBridge4Client;
@protocol IOrayTalkUser;
@protocol IOrayTalkGroup;
@protocol IOrayTalkOrgItem;
@interface ClientHandler<__covariant TUser : id<IOrayTalkUser>, __covariant TGroup : id<IOrayTalkGroup>, __covariant TOrg : id<IOrayTalkOrgItem>> : NSObject<IIntegratedCustomizeHandler>
{
    ResourceCenter *_resourceCenter;
    //这个ClientOutter是为chatForm来使用的，如果当前已经打开了chatForm，那么直接显示相关数据， 不会push到messageQueue里面， 并且listview也
    //不会显示相关的提示
    id<IBridge4Client> _brige4ClientOutter;
    
    RecentListViewControllerNotify* _recentListViewControllerNotify;
}
-(id)init NS_UNAVAILABLE;
-(id)initUsingCenter:(ResourceCenter*)center withListNofity:(RecentListViewControllerNotify*)notify;
-(BOOL)canHandleByType:(int)informationType;
/// <summary>
/// 当被别人添加为好友时，是否不做任何提醒？（如果为true，ClientGlobalCache的FriendAdded事件仍然被触发，但是不会传递给TwinkleNotifyIcon和ClientOutter）
/// </summary>
@property(nonatomic)BOOL silenceOnFriendAdded;

@end
