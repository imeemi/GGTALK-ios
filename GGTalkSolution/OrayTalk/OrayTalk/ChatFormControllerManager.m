//
//  ViewControllerUtilities.m
//  OrayTalk
//
//  Created by Lawrence Zhang on 10/12/2017.
//  Copyright © 2017 Ping Zhang. All rights reserved.
//

#import "ChatFormControllerManager.h"
#import "ContactsListViewController.h"
//#import "OrayTalk-Swift.h"
#import "MediaCommunicationChatViewController.h"
#import "AddFriendRequestListViewController.h"
#import "AddGroupRequestListViewController.h"
#import "OrayTalkLoginUtility.h"
#import "OrayTalk-Swift.h"
@implementation ChatFormControllerManager
-(void)initWitchResourceCenter:(ResourceCenter *)resource navigationController:(id<IChatForm>)navigation
{
    _resourceCenter = resource;
    _navigationController = (UINavigationController*)navigation;
    _chatFormControllerManager = [[ObjectManager alloc]init];
    _navigationController.delegate = self;
}

- (nullable id <UIViewControllerAnimatedTransitioning>)navigationController:(UINavigationController *)navigationController
                                            animationControllerForOperation:(UINavigationControllerOperation)operation
                                                         fromViewController:(UIViewController *)fromVC
                                                           toViewController:(UIViewController *)toVC {
    if(operation == UINavigationControllerOperationPop && [fromVC conformsToProtocol:@protocol(IChatForm)])
    {
        NSObject<IChatForm>* controller = (NSObject<IChatForm>*)fromVC;
        if(controller) {
            if ([controller conformsToProtocol:@protocol(IFriendChatForm)]) {
                [_chatFormControllerManager remove:controller.unitId];
                return nil;
            }
               
            if ([controller conformsToProtocol:@protocol(IGroupChatForm)]) {
                [_chatFormControllerManager remove:controller.unitId];
            }
            
        }
    }
    
    return nil;
}

-(void)popupThenFocusOnFormWithUnitID:(NSString *)unitID
{
    
        [OrayTalkLoginUtility executeToUpdateUI:^{
            UIViewController* chatViewController = (UIViewController*)[self getViewControllerByUnitID:unitID creationFlag:YES];
            if (chatViewController) {
                [self->_navigationController popViewControllerAnimated:NO];
                [self->_navigationController pushViewController:chatViewController animated:YES];
               // [self->_chatFormControllerManager addObject:(id<IChatForm>)chatViewController byKey:unitID];
            }
        }];
}

-(void)focusOnFormWithUnitID:(NSString *)unitID
{
    
    [OrayTalkLoginUtility executeToUpdateUI:^{
        UIViewController* chatViewController = (UIViewController*)[self getViewControllerByUnitID:unitID creationFlag:YES];
        if (chatViewController) {
            [_navigationController pushViewController:chatViewController animated:YES];
            //[_chatFormControllerManager addObject:(id<IChatForm>)chatViewController byKey:unitID];
        }
    }];

}

-(void)onNewMessageToUnit:(NSString *)unitID
{
    
}

-(id<IChatForm>)getExistedControllerByUnitID:(NSString *)unitID
{
    return [_chatFormControllerManager get:unitID];
}

-(NSArray<id<IChatForm>>*)getAllViewControllers
{
    return [_chatFormControllerManager getAll];
}

-(id<IChatForm>)createFriendChatViewControllerByUserID:(NSString*)userID
{    
    return  [[FriendChatViewController alloc]initWithResourceCenter:_resourceCenter friendId:userID notify:_resourceCenter.recentListViewControllerNotify];
}

-(id<IChatForm>)createGroupChatViewControllerByGroupID:(NSString*)groupID
{
    
    return [[GroupChatViewController alloc]initWithResourceCenter:_resourceCenter groupId:groupID notify:_resourceCenter.recentListViewControllerNotify];
}

-(id<IChatForm>)createOrgChatViewControllerByOrgID:(NSString*)orgID
{
    return nil;
}
-(id<IChatForm>)getViewControllerByUnitID:(NSString *)unitID creationFlag:(BOOL)creation
{
    if([_chatFormControllerManager contains:unitID])
        return [_chatFormControllerManager get:unitID];
    
    id<IChatForm> controller;
    if(creation)
    {
        id<IOrayTalkUnit> unit = [_resourceCenter.clientGlobalCache getUnitExistedByID:unitID];
        
        if(unit.unitType == OrayTalkUnitTypeUser)
        {
            controller = [self createFriendChatViewControllerByUserID:unitID];
            
        }
        else if(unit.unitType == OrayTalkUnitTypeGroup)
        {
            controller = [self createGroupChatViewControllerByGroupID:unitID];
        }
        else
        {
            controller = [self createOrgChatViewControllerByOrgID:unitID];
        }
        [_chatFormControllerManager addObject:controller byKey:unitID];
    }
    return controller;
}

-(NSObject<IFriendChatForm>*)getMediaCommunicateChatViewController:(NSString*)unitID createInd:(BOOL)createInd
{
    if(createInd && (mediaCommunicateViewController == nil || ![mediaCommunicateViewController.unitId isEqualToString:unitID]))
    {
        mediaCommunicateViewController = [[MediaCommunicationChatViewController alloc]initWithTargetUnit:unitID];
    }
    
    return mediaCommunicateViewController;
}

-(void)dismissMediaCommunicateChatViewController:(NSString *)unitId {
    if(mediaCommunicateViewController == nil || ![mediaCommunicateViewController.unitId isEqualToString: unitId]) {
        return;
    }
    
    [OrayTalkLoginUtility executeToUpdateUI:^{
        [(UIViewController*)mediaCommunicateViewController dismissViewControllerAnimated:YES completion:^{
            [mediaCommunicateViewController.ownerVC.view makeToast:@"请求用户已经离线" duration:3 position:CSToastPositionCenter];
            mediaCommunicateViewController = nil;
        }];
    }];
}

- (NSObject<IGroupChatForm>*)getMediaCommunicateGroupChatViewController:(NSString *)mediaGroupId chatHostId:(NSString *)chatHostId attendees:(NSArray<NSString *> *)attendees createGroupMediaVCInd:(BOOL)createGroupMediaVCInd{
    
    //如果controller为nil， 那么表明没有group video chat
    if (mediaCommunicateGroupChatViewController == nil && createGroupMediaVCInd) {
        //没有，那么就创建它
        mediaCommunicateGroupChatViewController = [[GroupMediaCommunicationViewController alloc]initWithMediaGroupId:mediaGroupId chatHostId:chatHostId attendees:attendees];
        return mediaCommunicateGroupChatViewController;
    }
    //如果不为空，那么就检查media group id和当前的controller的unitId是不是想等的， 如果相等，那么就直接返回
    else if ([mediaCommunicateGroupChatViewController.unitId isEqualToString:mediaGroupId]){
        return mediaCommunicateGroupChatViewController;
    }
    
    //如果不为空，并且media group id不相等， 那么表明有gruop video chat存在， 那么返回nil
    return nil;
}
- (void)clearMediaCommunicateGroupChatViewController:(NSString *)mediaGroupId {
    if (mediaCommunicateGroupChatViewController != nil && [mediaCommunicateGroupChatViewController.unitId isEqualToString:mediaGroupId]) {
        mediaCommunicateGroupChatViewController = nil;
    }
}

-(void)clearMediaCommunicateChatViewController:(NSString *)unitId
{
    if (unitId == nil) {
        mediaCommunicateViewController = nil;
        return;
    }
    
    if(![((MediaCommunicationChatViewController*)mediaCommunicateViewController).targetUnitID isEqualToString:unitId]) return;
    
    mediaCommunicateViewController = nil;
}


-(NSString*)getUserNameByID:(NSString *)userID
{
    id<IOrayTalkUnit> unit = [_resourceCenter.clientGlobalCache getUnitByID:userID];
    
    if (!unit) return @"";
    
    return unit.name;
}

-(AddFriendRequestListViewController*)getAddFriendRequestListViewController {
    for(UIViewController* item in _navigationController.viewControllers) {
        if ([item isKindOfClass:[AddFriendRequestListViewController class]]) {
            return (AddFriendRequestListViewController*)item;
        }
    }
    return nil;
}

-(UserInformationViewController*)getUserInformationViewControllerByUserId:(NSString*)userId {
    
    
    
    for(UIViewController * item in _navigationController.viewControllers) {
        if ([item isKindOfClass:[UserInformationViewController class]] && [((UserInformationViewController*)item).selectedUser.ID isEqualToString:userId]) {
            return (UserInformationViewController*)item;
        }
    }
    
    return nil;
}

-(AddGroupRequestListViewController*)getAddGroupRequestListViewController {
    for(UIViewController* item in _navigationController.viewControllers) {
        if ([item isKindOfClass:[AddGroupRequestListViewController class]]) {
            return (AddGroupRequestListViewController*)item;
        }
    }
    return nil;
}
-(UIViewController*)getChatRecordViewControllerByUnitID:(NSString *)unitID
{
    id<IOrayTalkUnit> unit = [_resourceCenter.clientGlobalCache getUnitByID:unitID];
    if(!unit) return nil;
    /*
    ChatRecordForm form = null;
    if (unit.IsUser)
    {
        TUser friend = this.resourceCenter.ClientGlobalCache.GetUser(unitID);
        form = new ChatRecordForm(this.resourceCenter, this.resourceCenter.ClientGlobalCache.CurrentUser.GetIDName(), friend.GetIDName(), TalkClientInitializer.EmotionDictionary);
    }
    else
    {
        TGroup group = this.resourceCenter.ClientGlobalCache.GetGroup(unitID);
        form = new ChatRecordForm(this.resourceCenter, unit.GetIDName(), this.resourceCenter.ClientGlobalCache.CurrentUser.GetIDName(), this, TalkClientInitializer.EmotionDictionary);
        form.Show();
    }*/
    return nil;
}
@end
