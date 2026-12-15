//
//  Event2ChatListBridge.m
//  OrayTalk
//
//  Created by Lawrence Zhang on 01/12/2017.
//  Copyright © 2017 Ping Zhang. All rights reserved.
//

#import "Event2ListViewBridge.h"
#import "OrayTalkLoginUtility.h"
#import "OrayTalk-Swift.h"
#import "UserDetailViewController.h"
#import "MediaCommunicationChatViewController.h"

#import "ContactsListViewController.h"
#import "GroupListViewController.h"
#import "AddFriendRequestListViewController.h"
#import "AddGroupRequestListViewController.h"
#import "UserInformationViewController.h"
#import <Toast/Toast.h>
#import "RecentChatListViewController.h"
#import "OrayTalkLoginUtility.h"
#import "OrayTalk-Swift.h"
///Test for remove
@interface Event2ListViewBridge()<RecentListBoxDelegate, OrayTalkTableViewBaseComponentDelegate, UserDetailViewDelegate>
{
    NSLock* _toastLabelLock;
    UILabel* _toastLabel;
}
@end
@implementation Event2ListViewBridge
@synthesize groupInfoViewController = _groupInfoViewController;
@synthesize recentListBox = _recentListBox;

-(void)initUsingResource:(ResourceCenter *)center friendUI:(UnitListBox *)friendListBox groupUI:(GroupListBox *)groupListBox recentUI:(RecentListBox *)recentListBox orgUI:(OrgView *)org listViewNotify:(RecentListViewControllerNotify *)notify  tabBarController:(UITabBarController *)tabBarController
{
    _toastLabelLock = [NSLock new];
    _resourceCenter = center;
    _friendListBox = friendListBox;
    _groupLisBox = groupListBox;
    _recentListBox = recentListBox;
    _orgView = org;
    
    _friendListBox.componentDelegate = self;
    _orgView.componentDelegate = self;
    _groupLisBox.componentDelegate = self;
    _lastWordsComputer = [[DefaultLastWordsComputer<IOrayTalkUser, IOrayTalkGroup, IOrayTalkOrgItem> alloc]initByResourceCenter:_resourceCenter];
    if(![_resourceCenter.clientGlobalCache.baseGlobalCacheDelegates containsObject:self])
        [_resourceCenter.clientGlobalCache.baseGlobalCacheDelegates addObject:self];
    
    
    if(![_resourceCenter.clientOutter.delegates containsObject:self]) {
        NSMutableArray* result = [[NSMutableArray alloc]initWithArray:_resourceCenter.clientOutter.delegates];
        [result addObject:self];
        _resourceCenter.clientOutter.delegates = result;
    }
    
    _resourceCenter.clientGlobalCache.organizationManager.delegate = self;
    _notify = notify;
    _tabBarController = tabBarController;
    notify.delegate = self;
    recentListBox.recentListBoxDelegate = self;
    _toastLabel = [[UILabel alloc]init];
    _toastLabel.text = @"正在重新连接服务器...";
    _toastLabel.textColor = UIColor.whiteColor;
    _toastLabel.backgroundColor = [UIColor colorWithRed:0.0 green:0.0 blue:0.0 alpha:0.5];
    _toastLabel.font = [UIFont systemFontOfSize:10];
    _toastLabel.textAlignment = NSTextAlignmentCenter;

}

-(void)setToastLabelWithTitle:(NSString*) message {
    [OrayTalkLoginUtility executeToUpdateUI:^{
        [_toastLabelLock lock];
        if(![self->_tabBarController.navigationController.view.subviews containsObject:_toastLabel]) {
            [self->_tabBarController.navigationController.view addSubview:_toastLabel];
        }
        
        _toastLabel.text = message;
        [_toastLabel mas_remakeConstraints:^(MASConstraintMaker* maker) {
            maker.left.right.mas_equalTo(self->_tabBarController.navigationController.view);
            maker.top.mas_equalTo(self->_tabBarController.navigationController.navigationBar.mas_bottom);
            maker.height.mas_equalTo(20);
        }];
        [_toastLabelLock unlock];
    }];
}

-(void)removeToastLabel{
    [OrayTalkLoginUtility executeToUpdateUI:^{
        [_toastLabelLock lock];
        [_toastLabel removeFromSuperview];
        [_toastLabelLock unlock];
    }];
}
-(void)relogonCompletedWithResponse:(LogonResponse *)response{
    if(response.logonResult == Succeed) {
        
        dispatch_async(dispatch_get_global_queue(DISPATCH_QUEUE_PRIORITY_HIGH, 0), ^{
            [_resourceCenter.clientOutter changeMyStatus:OrayTalkUserStatusOnline];
            //请求离线消息
            [OrayTalkLoginUtility.sharedInstance.resourceCenter.clientOutter requestOfflineMessage];
            //请求离线文件
            //正式通知好友，自己上线


            //保存登录信息
            LogonUsersList* logonList = UserLocalPersistence.logonUserList;
            
            
            if(logonList)
            {
                id<IOrayTalkUser> currentUser = OrayTalkLoginUtility.sharedInstance.resourceCenter.clientGlobalCache.currentUser;
                [logonList updateLogonUser:currentUser.ID name:currentUser.name header:[GlobalResourceManager getHeadImageByUnit:currentUser]];
            }
            
            [OrayTalkLoginUtility.sharedInstance.clientClobalCache startRefreshFriendInfo:^{}];
            
        });
        [OrayTalkLoginUtility executeToUpdateUI:^{
            [_toastLabelLock lock];
            if(![self->_tabBarController.navigationController.view.subviews containsObject:_toastLabel]) {
                [self->_tabBarController.navigationController.view addSubview:_toastLabel];
            }
            
            _toastLabel.text = @"重登陆成功";
            [_toastLabel mas_remakeConstraints:^(MASConstraintMaker* maker) {
                maker.left.right.mas_equalTo(self->_tabBarController.navigationController.view);
                maker.top.mas_equalTo(self->_tabBarController.navigationController.navigationBar.mas_bottom);
                maker.height.mas_equalTo(20);
            }];
            
            dispatch_async(dispatch_get_global_queue(0, 0), ^{
                [NSThread sleepForTimeInterval:2];
                [OrayTalkLoginUtility executeToUpdateUI:^{
                    [UIView transitionWithView:_toastLabel
                                            duration:2
                                           options:UIViewAnimationOptionTransitionCrossDissolve
                                        animations:^{
                                            [_toastLabelLock lock];
                                            [_toastLabel removeFromSuperview];
                                            [_toastLabelLock unlock];
                                        }
                                        completion:NULL];
                }];
            });
            
            
            [_toastLabelLock unlock];
        }];
    }
}
-(void)setAllUsersStatusWhenNetworkUnavailable {
    [OrayTalkLoginUtility.sharedInstance.clientClobalCache changeUserStatusByID:_resourceCenter.currentUserID toStatus:OrayTalkUserStatusOffline];
    [OrayTalkLoginUtility.sharedInstance.clientClobalCache setAllUserOffline];
}
-(void)socketDisconnected {
    [self setToastLabelWithTitle:@"网络连接断开"];
    [self setAllUsersStatusWhenNetworkUnavailable];
    
}
-(void)connectionInterrupted{
    [self setToastLabelWithTitle:@"网络连接中断"];
    [self setAllUsersStatusWhenNetworkUnavailable];
}
-(void)networkUnavailability {
    [self setToastLabelWithTitle:@"网络当前不可用"];
    [self setAllUsersStatusWhenNetworkUnavailable];
}

-(void)beingPushedOut {
    
    [OrayTalkLoginUtility executeToUpdateUI:^{
        UIViewController* vc = self->_tabBarController.navigationController.viewControllers[self->_tabBarController.navigationController.viewControllers.count - 1];
        [OrayTalkLoginUtility.sharedInstance.clientClobalCache setAllUserOffline];
        [vc.view makeToast:@"当前设备已经被其他设备挤下线" duration:3 position:CSToastPositionCenter title:@"信息" image:nil style:nil completion:^(BOOL didTap){
            if(OrayTalkLoginUtility.sharedInstance.eventChatListBridge && OrayTalkLoginUtility.sharedInstance.eventChatListBridge.recentListBox)
                                                       [OrayTalkLoginUtility.sharedInstance.clientClobalCache saveUserLocalCache];
            LogonUsersList* logonUsers = UserLocalPersistence.logonUserList;
            //LogonUsersList* loginUsers = [UserLocalPersistence loadLogonUserList];
            [logonUsers setAllNotAutoLogon];
            [OrayTalkLoginUtility.sharedInstance closeConnectionForOMCS];
            
            //[OrayTalkUtilities.socketEngine close];
            
            //need to fix defect

            UINavigationController* navigationController = [OrayTalkLoginUtility.sharedInstance getNavigationViewController];
            [navigationController setNavigationBarHidden:YES];
            UIApplication.sharedApplication.keyWindow.rootViewController = navigationController;
        }];
        
        
    }];
}


-(void)connectionRebuildStart{
    [self setToastLabelWithTitle:@"正在重新连接服务器..."];
}


-(void)unhandleMessagePickedOutWithUserID:(NSString *)userID unitType:(OrayTalkUnitType)unitType
{
    [OrayTalkLoginUtility executeToUpdateUI:^{
        NSUInteger count = OrayTalkLoginUtility.sharedInstance.clientClobalCache.originUserLocalPersistence.recentMessagesCount;
        [((RecentChatListViewController*)self->_tabBarController.viewControllers[TabItemsOrdersRECENT_CHAT_TAB_INDEX]) setTotalMessageBadge:count];
    }];
}
-(void)lastwordChangedWithSpeaker:(id<IOrayTalkUser>)speaker audience:(id<IOrayTalkUnit>)audience withLastWords:(LastWordsRecord*)lastWordsRecord
{
    [self lastWordsChangedWithSpeaker:speaker audience:audience lastWordsChanged:lastWordsRecord];
    //[self lastWordsChanged]
    //[self lastWordsChangedByUnit:user lastWordsChanged:lastWordsRecord];
}

-(void)ban4UserInGroup:(NSString *)groupId operator:(NSString *)operatorId banTime:(double)minutes comment:(NSString*)comment
{
    if(_recentListBox)
    {
        id<IOrayTalkGroup> group = [_resourceCenter.clientGlobalCache  getGroupByID:groupId];
        id<IOrayTalkUser> operator = [_resourceCenter.clientGlobalCache getUserByID:operatorId];
        dispatch_async(dispatch_get_global_queue(0, 0), ^{
            [_recentListBox addRecentUnit:group index:0 lastWords:[NSString stringWithFormat:@"我被%@禁言%.0f分钟", operator.name, minutes] chatTime:[NSDate date] unreadCount:0];
        });
        
    }
}
-(void)removeBan4UserInGroup:(NSString *)groupId
{
    if(_recentListBox)
    {
        id<IOrayTalkGroup> group = [_resourceCenter.clientGlobalCache  getGroupByID:groupId];
    
        dispatch_async(dispatch_get_global_queue(0, 0), ^{
            [_recentListBox addRecentUnit:group index:0 lastWords:@"我被解除禁言" chatTime:[NSDate date] unreadCount:0];
        });
        
    }

}

-(void)groupBan4AllUsersInGroup:(NSString *)groupId comment:(NSString *)comment
{
    if(_recentListBox)
    {
        id<IOrayTalkGroup> group = [_resourceCenter.clientGlobalCache  getGroupByID:groupId];
        dispatch_async(dispatch_get_global_queue(0, 0), ^{
            [_recentListBox addRecentUnit:group index:0 lastWords:@"全体被禁言" chatTime:[NSDate date] unreadCount:0];
        });
        
    }
}

-(void)removeBan4AllUsersInGroup:(NSString *)groupId
{
    if(_recentListBox)
    {
        id<IOrayTalkGroup> group = [_resourceCenter.clientGlobalCache  getGroupByID:groupId];
        dispatch_async(dispatch_get_global_queue(0, 0), ^{
            [_recentListBox addRecentUnit:group index:0 lastWords:@"全体被解除禁言" chatTime:[NSDate date] unreadCount:0];
        });
        
    }
}
-(void)tabBarController:(UITabBarController *)tabBarController didSelectViewController:(UIViewController *)viewController
{
    /*
    if(tabBarController.selectedIndex == MY_FRIENDS_TAB_INDEX)
    {
        [_notify clearFriendAdded];
        _tabBarController.tabBar.selectedItem.badgeValue = nil;
    }*/
}

-(void)friendRemoved:(NSString *)friendUserID
{
    if(_friendListBox)
        [_friendListBox removeUnit:friendUserID];
    
    //if(_recentListBox)
        //[_recentListBox removeUnitById:friendUserID];
}
-(void)sendMessageButtonTouched:(id<IOrayTalkUnit>)unitInfo
{
    [_resourceCenter.chatViewController popupThenFocusOnFormWithUnitID:unitInfo.ID];
    if(unitInfo.lastWordsRecord == nil)
    {
        dispatch_sync(dispatch_get_global_queue(0, 0), ^{
            [_recentListBox addRecentUnit:unitInfo index:0 lastWords:@"" chatTime:[NSDate date] unreadCount:0];
        });
    }
    
    if(unitInfo.isUser)
        [_notify pickoutFriendMessageByUserID:unitInfo.ID];
    else
        [_notify pickoutGroupMessageByGroupID:unitInfo.ID];
}
-(void)rowOfUnitTouchedWithItemForRecentBoxList:(id<IOrayTalkUnit>)unit unread:(NSUInteger)unreadOfUnit
{
    [_resourceCenter.chatViewController focusOnFormWithUnitID:unit.ID];
    
    if(unit.isUser)
    {
        
    }
       // [_notify pickoutFriendMessageByUserID:unit.ID];
    else
    {
       // [_notify pickoutGroupMessageByGroupID:unit.ID];
    }
}


-(void)unhandleFriendAddNotify:(NSString*)friendId addedFriend:(id<IOrayTalkUser>)user totalUnread:(NSUInteger)unread;
{
    
    if(user)
    {
        if(_friendListBox)
        {
            [_friendListBox addUnit:user];
        }
            
    }
}

-(void)mediaCommunicateReceived:(NSString *)sourceUserID mediaType:(OrayTalkCommunicateMediaType)mediaType communicateType:(OrayTalkCommunicateType)communicateType tag:(NSString *)tag handleOnDeviceType:(ClientTypeEnum)ctype
{
    
    if(mediaType == OrayTalkCommunicateMediaTypeRemoteControl || mediaType == OrayTalkCommunicateMediaTypeRemoteDisk || !tag ||  ![tag hasPrefix:@"*"]) {
        return;
    }

    //tag value: *10000_0511_10003637597506521281123:10003,10002
//               *10000_4116_100051625418781000_100054789480519595722224:10002,10005
    
    [OrayTalkLoginUtility executeToUpdateUI:^{
        UINavigationController* navigationController = (UINavigationController*)UIApplication.sharedApplication.keyWindow.rootViewController;
        if (navigationController.presentedViewController != nil && navigationController.presentedViewController.class == [GroupMediaCommunicationViewController class]) {
            [((GroupMediaCommunicationViewController*)navigationController.presentedViewController) handleMediaCommunicateGroupChatWithSourceUserId:sourceUserID meidaType:mediaType commType:communicateType withTag:tag handleOnDeviceType:ctype isEcho:YES];
            return;
        }
        
        id<IGroupChatForm> mediaController = nil;
        NSString* mediaGroupChatId = nil;
        NSArray<NSString*>* attendees = nil;
        if (communicateType == OrayTalkCommunicateTypeRequest) {
            
            NSArray<NSString*>* tagSeperated = [tag componentsSeparatedByString:@":"];
            mediaGroupChatId = tagSeperated[0];
            attendees = [tagSeperated[1] componentsSeparatedByString:@","];
        }
        else {
            mediaGroupChatId = tag;
        }
        
        mediaController = [OrayTalkLoginUtility.sharedInstance.resourceCenter.chatViewController getMediaCommunicateGroupChatViewController:mediaGroupChatId chatHostId:sourceUserID attendees:attendees createGroupMediaVCInd:communicateType == OrayTalkCommunicateTypeRequest];
        if (mediaController != nil) {
            ((UIViewController*)mediaController).modalPresentationStyle = UIModalPresentationFullScreen;
            mediaController.ownerVC = navigationController.viewControllers.lastObject;
            if ([navigationController.topViewController isKindOfClass:UITabBarController.class]) {
                [((UITabBarController*)navigationController.topViewController).selectedViewController presentViewController:(UIViewController*)mediaController animated:YES completion:nil];
            }
            else {
                [navigationController.viewControllers.lastObject presentViewController:(UIViewController*)mediaController animated:YES completion:nil];
            }
            [mediaController handleMediaCommunicateGroupChatWithSourceUserId:sourceUserID meidaType:mediaType commType:communicateType withTag:tag handleOnDeviceType:ctype isEcho:YES];
        }
        
    }];
    
}
-(void)unhandleGroupAddNotify:(NSString *)requesterId group:(NSString *)groupId totalUnread:(NSUInteger)unread
{
    [OrayTalkLoginUtility executeToUpdateUI:^{
        [((GroupListViewController*)self->_tabBarController.viewControllers[TabItemsOrdersMY_GROUP_TAB_INDEX]) setNewGroupNotifyCount:unread];
    }];
}
-(void)unhandleAddFriendRequestOccuredWithId:(NSString *)requesterId unreadCount:(NSUInteger)count
{
    [OrayTalkLoginUtility executeToUpdateUI:^{
        if(count > 0)
        {
            [((ContactsListViewController*)self->_tabBarController.viewControllers[TabItemsOrdersMY_FRIENDS_TAB_INDEX]) setNewFriendNotifyCount:count];
        }
    }];
}

-(void)addGroupRequestPageResponseWithList:(NSArray<AddGroupRequest *> *)requestList total:(NSUInteger)totalCount
{
    [OrayTalkLoginUtility executeToUpdateUI:^{
        UINavigationController* naviController = self->_tabBarController.navigationController;
        AddGroupRequestListViewController* groupVC = (AddGroupRequestListViewController*)naviController.viewControllers[naviController.viewControllers.count - 1];
        if(groupVC)
        {
            [groupVC listAddGroupRequest:requestList total:totalCount];
        }
    }];
}

-(void)addFriendRequestPageResponsedWithList:(NSArray<AddFriendRequest *> *)requestList total:(NSUInteger)totalCount
{
    [OrayTalkLoginUtility executeToUpdateUI:^{
        UINavigationController* naviController = self->_tabBarController.navigationController;
        
        AddFriendRequestListViewController* friendVC = (AddFriendRequestListViewController*)naviController.viewControllers[naviController.viewControllers.count - 1];
        
        if(friendVC)
        {
            [friendVC listAddFriendRequest:requestList total:totalCount];
        }
    }];
}

-(void)setLastWordsRecordToUnitBySpeakUserId:(id<IOrayTalkUser>)speakerUser toAudience:(id<IOrayTalkUnit>)audience chatContent:(ChatBoxContent*)content chatType:(ChatMessageType)chatType unitType:(OrayTalkUnitType)unitType {
    
    if (unitType == OrayTalkUnitTypeUser) {
        LastWordsRecord *lastWordsRecord = [[LastWordsRecord alloc]initWithSpeaker:speakerUser.ID withAudience:audience.ID unitType:unitType withChat:[content serialize] chatType:content.chatboxContentType];
        speakerUser.lastWordsRecord = lastWordsRecord;
    }
    else if (unitType == OrayTalkUnitTypeGroup || unitType == OrayTalkUnitTypeOrg) {
        LastWordsRecord* lastWordsRecord = [[LastWordsRecord alloc]initWithSpeaker:speakerUser.ID withAudience:audience.ID unitType:unitType  withChat:[content serialize] chatType:content.chatboxContentType];
        audience.lastWordsRecord = lastWordsRecord;
    }
}
-(void)unhandleMessageOccuredWithUnit:(id<IOrayTalkUnit>)unit speaker:(id<IOrayTalkUser>)spk chatRecordMsg:(ChatBoxContent *)record unreadCount:(NSUInteger)count
{
    dispatch_async(dispatch_get_global_queue(0, 0), ^(){
        [self->_recentListBox setLastWordsToUnit:unit lastWords:[self->_lastWordsComputer getLastWordRealTimeByUnit:spk audience:unit record:record] unreadCount:(uint)count chatTime:[record getMessageChatTime]];
    });
    
    [OrayTalkLoginUtility executeToUpdateUI:^{
        NSUInteger count = OrayTalkLoginUtility.sharedInstance.clientClobalCache.originUserLocalPersistence.recentMessagesCount;
        [((RecentChatListViewController*)self->_tabBarController.viewControllers[TabItemsOrdersRECENT_CHAT_TAB_INDEX]) setTotalMessageBadge:count];
    }];
    
}



-(void)orgItemChanged:(__kindof NSObject<IOrayTalkOrgItem> *)item
{
    if(_orgView)
    {
        [_orgView changeOrgNameById:item.ID name:item.name];
    }
}
-(void)orgItemDeleted:(NSString *)itemName
{
    if(_orgView)
    {
        [_orgView removeOrgById:itemName];
    }
}

-(void)orgItemAdded:(__kindof NSObject<IOrayTalkOrgItem> *)item
{
    if (_orgView)
    {
        [_orgView addOrg:item];
    }
}
-(void)lastWordsChangedWithSpeaker:(id<IOrayTalkUser>)spkeaer  audience:(id<IOrayTalkUnit>)audience  lastWordsChanged:(LastWordsRecord*)lastWords
{
    if (_recentListBox)
    {
        if(_lastWordsComputer)
        {
            NSString* lastWordsString = [_lastWordsComputer getLastWordsWithSpeaker:spkeaer audience:audience withLastWords:lastWords];
            
            [_recentListBox setLastWordsToUnit:audience lastWords:lastWordsString unreadCount:0 chatTime:
             lastWords.chatContent == nil ? NSDate.date : [lastWords.chatContent getMessageChatTime]];
             
        }
    }
}
-(void)myBaseInfoChanged
{
    if(_friendListBox)
        [_friendListBox unitInfoChanged:_resourceCenter.clientGlobalCache.currentUser];
    
    if(_orgView)
    {
        [_orgView updateUser:_resourceCenter.clientGlobalCache.currentUser];
    }
}

-(void)myStatusChanged
{
    if(_friendListBox)
        [_friendListBox userStatusChanged:_resourceCenter.clientGlobalCache.currentUser];
    
    if(_orgView)
    {
        [_orgView userStatusChangedWithId:_resourceCenter.currentUserID status:_resourceCenter.clientGlobalCache.currentUser.userStatus];
        //this.orgView.UserStatusChanged(this.resourceCenter.ClientGlobalCache.CurrentUser.ID, this.resourceCenter.ClientGlobalCache.CurrentUser.UserStatus);
    }
    
}

-(void)unitCommentNameChanged:(id<IOrayTalkUnit>)unit
{
    if(unit.unitType == OrayTalkUnitTypeOrg) return;
    
    if(unit.unitType == OrayTalkUnitTypeGroup)
    {
        //[_groupLisBox groupCommentNameChanged:(id<IOrayTalkGroup>)unit];
        return;
    }
    
    if(_friendListBox)
        [_friendListBox unitCommentNameChanged:unit];
    
    if(_recentListBox)
    {
       [_recentListBox unitCommentNameChanged:unit];
    }
    
    if(_orgView)
    {
        [_orgView unitCommentNameChanged:unit];
    }
    
}
-(void)userStatusChanged:(id<IOrayTalkUser>)user
{
    if(_friendListBox)
    {
        [_friendListBox userStatusChanged:user];
    }
    
    if(_recentListBox)
    {
        [_recentListBox userStatusChanged:user];
    }
    
    if(_orgView)
    {
        [_orgView userStatusChangedWithId:user.ID status:user.userStatus];
    }
    
    if (user.userStatus == OrayTalkUserStatusOffline) {
        NSLog(@"User Status: %d, userId: %@", user.userStatus, user.ID);
        [_resourceCenter.chatViewController dismissMediaCommunicateChatViewController:user.ID];
    }
}

-(OrayTalkAddFriendResult)addFriendTouched:(id<IOrayTalkUnit>)friendUnit
{
    if([OrayTalkLoginUtility.sharedInstance.resourceCenter.currentUserID isEqualToString:friendUnit.ID]) return NO;
    
    @try
    {
        BOOL isFriend = [[_resourceCenter.clientGlobalCache.currentUser getAllFriendList] containsObject:friendUnit.ID];
        
        if (!isFriend) {
            BOOL isBlackList = [_resourceCenter.clientOutter isInHisBlackListFromUser:friendUnit.ID];
            
            if(isBlackList) return OrayTalkAddFriendResultInBlackList;
            
            BOOL notExist = [_resourceCenter.clientGlobalCache prepairUnit:friendUnit];
            
            OrayTalkAddFriendResult res = [_resourceCenter.clientOutter addFriend:friendUnit.ID withCatlog:FunctionOptions.defaultFriendCatalog];
            if(res != OrayTalkAddFriendResultSucceed)
            {
                if(notExist)
                {
                    [_resourceCenter.clientGlobalCache cancelPrepairUnit:friendUnit];
                }
                return OrayTalkAddFriendResultNotExist;
                
            }
            
            return OrayTalkAddFriendResultSucceed;
        }
    }
    @catch(NSException *ex)
    {
        return OrayTalkAddFriendResultFailed;
    }
}


-(void)userDeleted:(id<IOrayTalkUser>)user
{
    if(_friendListBox)
        [_friendListBox removeUnit:user.ID];
   
    if(_recentListBox)
        [_recentListBox removeUnitById:user.ID];
    
    if(_orgView)
    {
       // this.orgView.RemoveUser(user.ID);
    }
    
}

-(void)groupChanged:(id<IOrayTalkGroup>)group withChangeType:(OrayTalkGroupChangedType)type byOperator:(NSString *)operatorID targetUser:(NSString *)targetUserID
{
    if(_groupLisBox)
    {
        if(type == OrayTalkGroupChangedTypeMyselfBePulledIntoGroup)
        {
            dispatch_async(dispatch_get_global_queue(0, 0), ^{
                [_groupLisBox addGroup:group];
            });
            
        }
        else if(type == OrayTalkGroupChangedTypeMyselfBeRemovedFromGroup || type == OrayTalkGroupChangedTypeGroupDeleted)
        {
            dispatch_async(dispatch_get_global_queue(0, 0), ^{
                [_groupLisBox removeGroupById:group.ID];
            });
            
        }
        else if(type == OrayTalkGroupChangedTypeInfoChanged || type == OrayTalkGroupChangedTypeOtherBePulledIntoGroup || type == OrayTalkGroupChangedTypeOtherBeRemovedFromGroup || type == OrayTalkGroupChangedTypeSomeoneDeleted || type == OrayTalkGroupChangedTypeSomeoneJoin || type == OrayTalkGroupChangedTypeSomeoneQuit)
        {
            dispatch_async(dispatch_get_global_queue(0, 0), ^{
                [_groupLisBox onGroupChanged:group];
            });
        }
        else{}
    }
    if(_recentListBox)
    {
        id<IOrayTalkUser> operator = [_resourceCenter.clientGlobalCache getUserByID:operatorID];
        if(type == OrayTalkGroupChangedTypeMyselfBePulledIntoGroup)
        {
            dispatch_async(dispatch_get_global_queue(0, 0), ^{
                [_recentListBox addRecentUnit:group index:0 lastWords:[NSString stringWithFormat:@"我被%@拉入了%@群", operator.name, group.name] chatTime:[NSDate date] unreadCount:0];
            });

        }
        else if(type == OrayTalkGroupChangedTypeMyselfBeRemovedFromGroup || type == OrayTalkGroupChangedTypeGroupDeleted)
        {
            dispatch_async(dispatch_get_global_queue(0, 0), ^{
                [_recentListBox removeUnitById:group.ID];
            });
            
        }
        else if(type == OrayTalkGroupChangedTypeInfoChanged || type == OrayTalkGroupChangedTypeOtherBePulledIntoGroup || type == OrayTalkGroupChangedTypeOtherBeRemovedFromGroup || type == OrayTalkGroupChangedTypeSomeoneDeleted || type == OrayTalkGroupChangedTypeSomeoneJoin || type == OrayTalkGroupChangedTypeSomeoneQuit)
        {
            dispatch_async(dispatch_get_global_queue(0, 0), ^{[_recentListBox unitInfoChanged:group];});
        }
    }
}

-(void)friendAdded:(id<IOrayTalkUser>)sourceUser
{
    if (_friendListBox)
    {
        [_friendListBox addUnit:sourceUser];
    }
}

-(void)addFriendSucceed:(id<IOrayTalkUser>)sourceUser
{
    if(_friendListBox)
       [_friendListBox addUnit:sourceUser];
    
    /*
    if(_orgView)
       [_orgView addUser:sourceUser];*/
}



-(void)userBaseInfoChanged:(id<IOrayTalkUser>)user
{
    if(_friendListBox)
    {
        dispatch_async(dispatch_get_global_queue(0, 0), ^{
            [_friendListBox unitInfoChanged:user];
        });
    }
    
    if(_recentListBox)
    {
        dispatch_async(dispatch_get_global_queue(0, 0), ^{
            [_recentListBox unitInfoChanged:user];
        });
    }
    
    if(_orgView)
    {
        dispatch_async(dispatch_get_global_queue(0, 0), ^{
            [_orgView updateUser:user];
        });
        
    }
    
}
-(void)userRegistered:(id<IOrayTalkUser>)user
{
    if(_orgView)
    {
        [_orgView addUser:user];
    }
}


-(BOOL)removeUnitTouched:(id<IOrayTalkUnit>)unitInfo
{
    if(OrayTalkLoginUtility.sharedInstance.clientClobalCache.currentUser.userStatus == OrayTalkUserStatusOffline) return NO;
    
    if([unitInfo.ID isEqualToString:OrayTalkLoginUtility.sharedInstance.clientClobalCache.currentUser.ID]) return NO;
    
    @try
    {
        [OrayTalkLoginUtility.sharedInstance.resourceCenter.clientOutter removeFriend:unitInfo.ID];
        
      //  if(_friendListBox) [_friendListBox removeUnit:unitInfo.ID];
        
      //  if(_recentListBox) [_recentListBox removeUnitByID:unitInfo.ID];
        
        
        return YES;
    }
    @catch(NSException* ex)
    {
        return NO;
    }
}

-(void)cellTouched:(id)item isHeaderImage:(BOOL)headerFlag sender:(id)sender
{
    if([sender isKindOfClass:[UnitListBox class]])
    {
        if(headerFlag)
        {
            ChatListSubItem* subItem = item;
            id<IOrayTalkUser> user = (id<IOrayTalkUser>)subItem.tag;
            [OrayTalkLoginUtility executeToUpdateUI:^{
                UserInformationViewController* userVC = [[UserInformationViewController alloc]init];
                userVC.selectedUser = user;
                userVC.lastPageIsChatPage = NO;
                userVC.parentTitleTextDic = [NSDictionary dictionaryWithObjectsAndKeys:UIColor.whiteColor,NSForegroundColorAttributeName,nil];
                [self->_tabBarController.navigationController pushViewController:userVC animated:YES];
            }];
        }
        else
        {
            ChatListSubItem* subItem = item;
            id<IOrayTalkUser> user = (id<IOrayTalkUser>)subItem.tag;
            [self sendMessageButtonTouched:user];
            /*
            ChatListSubItem* subItem = item;
            id<IOrayTalkUser> user = (id<IOrayTalkUser>)subItem.tag;
           
            
                UserDetailViewController* userInfoView = [[UserDetailViewController alloc]init];
                [userInfoView setValue:user forKey:@"unitInfo"];
                [userInfoView setValue:[NSNumber numberWithBool:NO] forKey:@"readonlyFlag"];
                userInfoView.delegate = self;
                [_tabBarController.navigationController pushViewController:userInfoView animated:YES];
            });*/
        }
    }
    if([sender isKindOfClass:[OrgView class]]){
        RATreeModel* model = (RATreeModel*)item;
        
        id<IOrayTalkUnit> unit = (id<IOrayTalkUnit>)model.nodeItem;
        if(unit.isUser)
        {
            id<IOrayTalkUser> user = model.nodeItem;
            [self sendMessageButtonTouched:user];
                /*
                UserDetailViewController* userInfoView = [[UserDetailViewController alloc]init];
                userInfoView.delegate = self;
                [userInfoView setValue:unit forKey:@"unitInfo"];
                [userInfoView setValue:[NSNumber numberWithBool:YES] forKey:@"readonlyFlag"];
                [self->_tabBarController.navigationController pushViewController:userInfoView animated:YES];*/
            
        }
        else
        {
            
        }
    }
    
    if([sender isKindOfClass:[GroupListBox class]])
    {
        if([item isKindOfClass:[ChatListSubItem class]])
        {
            ChatListSubItem *listItem = (ChatListSubItem *)item;
            OrayTalkGroupEntity* group = (OrayTalkGroupEntity*)listItem.tag;
            
            [self sendMessageButtonTouched:group];
            
            
        }
    }
    
}

-(void)echoMessageReceivedFromClientType:(ClientTypeEnum)cType sourceUserId:(NSString *)sourceUserId meidaType:(OrayTalkCommunicateMediaType)mediaType communicateType:(OrayTalkCommunicateType)communicateType tag:(NSString *)tag
{
    
    
}
@end
