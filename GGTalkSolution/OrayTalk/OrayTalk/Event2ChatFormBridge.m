//
//  Event2ChatFormBridge.m
//  OrayTalk
//
//  Created by Lawrence Zhang on 13/12/2017.
//  Copyright © 2017 Ping Zhang. All rights reserved.
//

#import "Event2ChatFormBridge.h"
#import "OrayTalkLoginUtility.h"
#import "MediaCommunicationChatViewController.h"
#import "OrayTalkLoginUtility.h"
#import "UserInformationViewController.h"
@interface Event2ChatFormBridge()
@end

@implementation Event2ChatFormBridge
-(void)initWithResourceCenter:(ResourceCenter *)center
{
    _resourceCenter = center;
    if(![_resourceCenter.clientGlobalCache.baseGlobalCacheDelegates containsObject:self])
        [_resourceCenter.clientGlobalCache.baseGlobalCacheDelegates addObject:self];
    if(![_resourceCenter.rapidPassiveEngine.contactsOutter.contactsOutterDelegates containsObject:self])
        [_resourceCenter.rapidPassiveEngine.contactsOutter.contactsOutterDelegates addObject:self];
    if(![_resourceCenter.rapidPassiveEngine.rapidEngineDelegates containsObject:self])
        [_resourceCenter.rapidPassiveEngine.rapidEngineDelegates addObject:self];
    if(![_resourceCenter.clientOutter.delegates containsObject:self]) {
        NSMutableArray *result = [[NSMutableArray alloc]initWithArray:_resourceCenter.clientOutter.delegates];
        [result addObject:self];
        _resourceCenter.clientOutter.delegates = result;
    }
        
    
    if (![_resourceCenter.rapidPassiveEngine.fileOutter.fileReceivingDelegates containsObject:self])
        [_resourceCenter.rapidPassiveEngine.fileOutter.fileReceivingDelegates addObject:self];
    
    if(![_resourceCenter.rapidPassiveEngine.fileOutter.fileSendingDelegates containsObject:self])
        [_resourceCenter.rapidPassiveEngine.fileOutter.fileSendingDelegates addObject:self];
}


-(void)connectionInterrupted:(NSError *)error
{
    
    
}
-(void)sendingFileRequestReceivedFromUser:(NSString *)userId clientType:(ClientTypeEnum)ctype echoFlag:(BOOL)isEcho fileInfo:(FileChatBoxContent *)fileInfo
{
    id<IFriendChatForm> form = (id<IFriendChatForm>)[_resourceCenter.chatViewController getViewControllerByUnitID:userId creationFlag:YES];
    
    [form handleOnlineFileRequestFromUser:userId senderType:ctype fileChatContent:fileInfo echoFlag:isEcho];
    //[form handleOnlineFileRequest:fileChat.fileInfo.projectId fromUser:userId senderType:ctype fileName:fileChat.fileInfo.fileName fileSize:fileChat.fileInfo.fileSize];
}

-(void)audioMessageRecievedFromUser:(NSString *)userId clientType:(ClientTypeEnum)ctype echoFlag:(BOOL)isEcho audioContent:(AudioChatBoxContent *)data
{
    id<IFriendChatForm> form = (id<IFriendChatForm>)[_resourceCenter.chatViewController getViewControllerByUnitID:userId creationFlag:YES];
 
    [form handleAudioMessageFromUser:userId senderType:ctype audioChatContent:data echoFlag:isEcho];
    //dsdfds
}

-(void)friendChateMessageReceived:(NSString *)sourceUserID withContent:(ChatBoxContent *)content
{
    id<IFriendChatForm> form = (id<IFriendChatForm>)[_resourceCenter.chatViewController getViewControllerByUnitID:sourceUserID creationFlag:YES];
    
    if ([content getOfflineMessageFlag])
    {
       [form handleOfflineChatMessage:content];
        
    }
    else
    {
        [form handleChatMessage:content];
    }
    
    [_resourceCenter.chatViewController onNewMessageToUnit:sourceUserID];
}

-(void)friendSnapChateMessageReceived:(NSString *)sourceUserID withContent:(SnapChatMessageBoxContent *)content
{
    NSObject<IFriendChatForm>* form = (NSObject<IFriendChatForm>*)[_resourceCenter.chatViewController getViewControllerByUnitID:sourceUserID creationFlag:YES];
    
    [form handleSnapchatMessage:content];
    
}

-(void)friendSnapchatRead:(NSString *)sourceUserID withContent:(SnapChatReadBoxContent *)content
{
    id<IFriendChatForm> form = (id<IFriendChatForm>)[_resourceCenter.chatViewController getViewControllerByUnitID:sourceUserID creationFlag:YES];
    
    [form handleSnapchatRead:content];
    
}

-(void)userStateChanged:(OrayTalkUserFunctionState)state;
{
    NSString *currentUserID = OrayTalkLoginUtility.sharedInstance.resourceCenter.currentUserID;
    id<IFriendChatForm> form = (id<IFriendChatForm>)[_resourceCenter.chatViewController getViewControllerByUnitID:currentUserID creationFlag:YES];
    
    [form handleUserStateChanged:state];
    
}

-(void)friendAdded:(NSString *)sourceUserID
{
    id<IFriendChatForm> form = (id<IFriendChatForm>)[_resourceCenter.chatViewController getViewControllerByUnitID:sourceUserID creationFlag:YES];
    [form handleFriendAddedNotify];
}
-(void)groupChatMessageReceived:(NSString *)broadcasterID withGroupID:(NSString *)groupID withContent:(ChatBoxContent *)content
{
    id<IGroupChatForm> form = (id<IGroupChatForm>)[_resourceCenter.chatViewController getViewControllerByUnitID:groupID creationFlag:YES];
    //if([content getOfflineMsgFlag])
    {
      //  [form handleOfflineGroupChatMessage:broadcasterID content:content];
    }
    //else
    {
        [form handleGroupChatMessage:broadcasterID content:content];
    }
    [_resourceCenter.chatViewController onNewMessageToUnit:groupID];
}

-(void)fileSendTransStarted:(TransferingProject*)project
{
    NSString* accepterId = [self getAccepterIdByPrj:project];
    id<IFriendChatForm> form = (id<IFriendChatForm>)[_resourceCenter.chatViewController getViewControllerByUnitID:accepterId creationFlag:NO];
    if (form) {
        [form handleStartSendFileTrans:project];
    }
}
-(void)fileAcceptTransStarted:(TransferingProject *)project
{
    NSString* senderId = [self getSenderIdByPrj: project];
    id<IFriendChatForm> form = (id<IFriendChatForm>)[_resourceCenter.chatViewController getViewControllerByUnitID:senderId creationFlag:NO];
    
    if(form)
    {
        [form handleStartRecieveFileTrans:project];
    }

}

-(NSString*)getAccepterIdByPrj:(TransferingProject*)prj
{
    NSString* accepterId = nil;
    if(!prj.comment || [prj.comment isEqualToString:@""])
    {
        accepterId = prj.accepterID;
    }
    else
    {
        ClientTypeEnum accepterClientType = AllDevice;
        accepterId =  [Comment4OfflineFile parseUserIdByComment:prj.comment withOutClientType:&accepterClientType];
        if(accepterId == nil) accepterId = prj.accepterID;
    }
    return accepterId;
}

-(NSString*)getSenderIdByPrj:(TransferingProject*)prj
{
    NSString* senderId = nil;
    if(!prj.comment || [prj.comment isEqualToString:@""])
    {
        senderId = prj.senderID;
    }
    else
    {
        ClientTypeEnum senderClientType = AllDevice;
        senderId = [Comment4OfflineFile parseUserIdByComment:prj.comment withOutClientType:&senderClientType];
        if(senderId == nil) senderId = prj.senderID;
    }

    return senderId;
}


-(void)fileTransCompleted:(TransferingProject *)project
{
    if([project.senderID isEqualToString:[NSString stringWithFormat:@"%d#%@", _resourceCenter.rapidPassiveEngine.currentClientType,_resourceCenter.clientGlobalCache.currentUser.ID]])
    {
        NSString* acceptId = [self getAccepterIdByPrj:project];
        id<IFriendChatForm> form = (id<IFriendChatForm>)[_resourceCenter.chatViewController getViewControllerByUnitID:acceptId creationFlag:NO];
        if(form)
        {
            [form handleFileSendCompleted:project];
        }
    }
    else
    {
        NSString* senderId = [self getSenderIdByPrj:project];
        id<IFriendChatForm> form = (id<IFriendChatForm>)[_resourceCenter.chatViewController getViewControllerByUnitID:senderId creationFlag:NO];
        
        if(form)
        {
            [form handleFileRecieveCompleted:project];
        }
    }
}

-(void)fileSendTransStartFromProject:(TransferingProject*)project
{
    [self fileSendTransStarted:project];
}
-(void)fileAcceptTransStartFromProject:(TransferingProject *)project
{
    [self fileAcceptTransStarted:project];
}
-(void)fileAcceptTransCompletedFromProject:(TransferingProject *)project
{
    [self fileTransCompleted:project];
}

-(void)fileSendTransCompletedFromProject:(TransferingProject *)project
{
    [self fileTransCompleted:project];
}
-(void)fileTransDistrupptedOnAcceptFromPrj:(TransferingProject *)project type:(FileTransDisrupttedType)type
{
    NSString* senderId = [self getSenderIdByPrj:project];
    id<IFriendChatForm> form = (id<IFriendChatForm>)[_resourceCenter.chatViewController getViewControllerByUnitID:senderId creationFlag:NO];
    
    if(form)
    {
        [form handleOnlineFileRecieveInterrupted:project disrupttedType:type];
    }
}

-(void)fileTransDistrupptedOnSendFromPrj:(TransferingProject *)project type:(FileTransDisrupttedType)type
{
    NSString* accepterId = [self getAccepterIdByPrj:project];
    id<IFriendChatForm> form = (id<IFriendChatForm>)[_resourceCenter.chatViewController getViewControllerByUnitID:accepterId creationFlag:NO];
    if(form)
    {
        [form handleOnlineFileSendInterrupted:project disrupttedType:type];
    }
}
-(void)fileTransDisruptted:(TransferingProject *)project withType:(FileTransDisrupttedType)disrupttedType
{
    NSString* senderId = [self getSenderIdByPrj:project];
    id<IFriendChatForm> form = (id<IFriendChatForm>)[_resourceCenter.chatViewController getViewControllerByUnitID:senderId creationFlag:NO];
    
    if(form)
    {
        [form handleOnlineFileRecieveInterrupted:project disrupttedType:disrupttedType];
    }
}
-(void)fileRequestReceivedWithProjectID:(NSString *)projectID fromUser:(NSString *)senderID senderType:(ClientTypeEnum)senderType fileName:(NSString *)fileName fileSize:(unsigned long long)totalSize resumedProjectItem:(ResumedProjectItem *)resumedItem withComments:(NSString *)comments
{
    ClientTypeEnum senderClientType = Others;
    NSString* offlineFileSenderId = [Comment4OfflineFile parseUserIdByComment:comments withOutClientType:&senderClientType];
    BOOL offlineFlieFlag = offlineFileSenderId != nil;
    
    if(offlineFlieFlag)
    {
        senderID = offlineFileSenderId;
        senderType = senderClientType;
        if([senderID isEqualToString:_resourceCenter.currentUserID] && senderClientType == _resourceCenter.rapidPassiveEngine.currentClientType)
        {
            return;
        }
    }
    

    id<IFriendChatForm> form = (id<IFriendChatForm>)[_resourceCenter.chatViewController getViewControllerByUnitID:senderID creationFlag:NO];
    
    if(form)
    {
         FileModelEntity* entity = [FileModelEntity new];
         entity.projectId = projectID;
         entity.fileSize = totalSize;
         entity.fileName = fileName;
         entity.recumedProjectItem = resumedItem;
         entity.fileTransferStatus = FileTransferStatusNotStartingAccept;
         FileChatBoxContent* fileBoxContext = [FileChatBoxContent new];
         fileBoxContext.fileInfo = entity;
        [form handleOnlineFileRequestFromUser:senderID senderType:senderType fileChatContent:fileBoxContext echoFlag:NO];   
        //[form handleOnlineFileRequest:projectID fromUser:senderID senderType:senderType fileName:fileName fileSize:totalSize];
    }
}

-(void)removeBan4AllUsersInGroup:(NSString *)groupId
{
    id<IGroupChatForm> groupForm = (id<IGroupChatForm>)[_resourceCenter.chatViewController getViewControllerByUnitID:groupId creationFlag:NO];
    
    if(groupForm)
    {
        [groupForm handleRemoveGroupBanAllUsersInGroup];
    }
}
-(void)removeBan4UserInGroup:(NSString*)groupId
{
    id<IGroupChatForm> groupForm = (id<IGroupChatForm>)[_resourceCenter.chatViewController getViewControllerByUnitID:groupId creationFlag:NO];
    
    if(groupForm)
    {
        [groupForm handleRemoveBan4UserInGroup];
    }
}
-(void)groupBan4AllUsersInGroup:(NSString *)groupId comment:(NSString *)comment
{
    id<IGroupChatForm> groupForm = (id<IGroupChatForm>)[_resourceCenter.chatViewController getViewControllerByUnitID:groupId creationFlag:NO];
    if(groupForm)
    {
        [groupForm handleGroupBanAllUsersInGroupWithComment:comment];
    }
}
-(void)ban4UserInGroup:(NSString *)groupId operator:(NSString *)operatorId banTime:(double)minutes comment:(NSString*)comment
{
    id<IGroupChatForm> groupForm = (id<IGroupChatForm>)[_resourceCenter.chatViewController getViewControllerByUnitID:groupId creationFlag:NO];
    if(groupForm)
    {
        [groupForm handleBan4UserInGroupBy:operatorId banTime:minutes comment:comment];
    }
}
-(void)orgChatMessageReceived:(NSString *)broadcasterID withOrg:(NSString *)orgID withContent:(ChatBoxContent *)content withDate:(NSDate *)offlineMsgOccurTime
{
    id<IOrgChatForm> form = (id<IOrgChatForm>)[_resourceCenter.chatViewController getViewControllerByUnitID:orgID creationFlag:YES];
    if(offlineMsgOccurTime)
    {
        [form handleOfflineOrgChatMessage:broadcasterID content:content time:offlineMsgOccurTime];
    }
    else
    {
        [form handleOrgChatMessage:broadcasterID content:content];
    }
    [_resourceCenter.chatViewController onNewMessageToUnit:orgID];
  
}
-(void)vibrationReceived:(NSString *)sourceUserID
{
    id<IFriendChatForm> form = (id<IFriendChatForm>)[_resourceCenter.chatViewController getViewControllerByUnitID:sourceUserID creationFlag:YES];
    if(form)
        [form handleVibration];
}
-(void)offlineFileResultReceived:(NSString *)sourceUserID fileName:(NSString *)fileName acceptIndicator:(BOOL)accept
{
    id<IFriendChatForm> form = (id<IFriendChatForm>)[_resourceCenter.chatViewController getViewControllerByUnitID:sourceUserID creationFlag:YES];
    [form handleOfflineFileResultReceived:fileName accept:accept];
}

-(void)inputingNofifyReceived:(NSString *)sourceUserID
{
    id<IFriendChatForm> form = (id<IFriendChatForm>)[_resourceCenter.chatViewController getExistedControllerByUnitID:sourceUserID];
    if(form)
        [form handleInputingNotify];
}


-(void)contactsOffline:(NSString *)contactID
{
    [_resourceCenter.clientGlobalCache changeUserStatusByID:contactID toStatus:OrayTalkUserStatusOffline];
}

-(void)myBaseInfoChanged
{
    for (NSObject<IChatForm>* chatViewController in [_resourceCenter.chatViewController getAllViewControllers])
    {
        if ([chatViewController respondsToSelector:@selector(myInfoChanged:)]){
            [chatViewController myInfoChanged:_resourceCenter.clientGlobalCache.currentUser];
        }
    }
}

-(void)userStatusChanged:(id<IOrayTalkUser>)user
{
    for(NSObject<IChatForm>* chatViewController in [_resourceCenter.chatViewController getAllViewControllers])
    {
        if ([chatViewController respondsToSelector:@selector(friendStateChangedByID:status:)]) {
            [chatViewController friendStateChangedByID:user.ID status:user.userStatus];
        }
    }
}

-(void)friendRemoved:(NSString *)friendUserID
{
    if ([friendUserID isEqualToString:@""]) return;
    [OrayTalkLoginUtility executeToUpdateUI:^{
        UserInformationViewController* userInfoVC = (UserInformationViewController*)[_resourceCenter.chatViewController getUserInformationViewControllerByUserId:friendUserID];
        
        if (userInfoVC != nil) {
            [userInfoVC removedFromFriendList];
        }
    }];
   
    
    //id<IFriendChatForm> chatForm = (id<IFriendChatForm>)[_resourceCenter.chatViewController getExistedControllerByUnitID:friendUserID];
    //if(chatForm)
       //[chatForm onRemovedFromFriend];
}

-(void)userBaseInfoChanged:(id<IOrayTalkUser>)user
{
    id<IFriendChatForm>  chatForm = (id<IFriendChatForm>)[_resourceCenter.chatViewController getExistedControllerByUnitID:user.ID];
    
    if(chatForm)
       [chatForm friendInfoChanged:user];
    
    for (NSObject<IChatForm>* form in [_resourceCenter.chatViewController getAllViewControllers]) {
        NSObject<IGroupChatForm>* groupChatForm = (NSObject<IGroupChatForm>*)form;
        if(groupChatForm && [groupChatForm respondsToSelector:@selector(friendInfoChanged:)])
        {
            [groupChatForm friendInfoChanged:user];
        }
    }
    
    [OrayTalkLoginUtility executeToUpdateUI:^{
        UserInformationViewController* userInfoVC = (UserInformationViewController*)[_resourceCenter.chatViewController getUserInformationViewControllerByUserId:user.ID];
        
        if (userInfoVC != nil) {
            [userInfoVC handleOnUserBaseInfoChanged:user];
        }
    }];
}

-(void)groupChanged:(id<IOrayTalkGroup>)group withChangeType:(OrayTalkGroupChangedType)type byOperator:(NSString *)operatorID targetUser:(NSString *)targetUserID
{
    if(type == OrayTalkGroupChangedTypeMyselfBePulledIntoGroup)
    {
       // id<IGroupChatForm> form = (id<IGroupChatForm>)[_resourceCenter.chatViewController getViewControllerByUnitID:group.ID creationFlag:YES];
        //[form handleBePulledIntoGroupNotifyByOperator:operatorID];
        return;
    }
    
    id<IGroupChatForm> groupChatForm = (id<IGroupChatForm>)[_resourceCenter.chatViewController getExistedControllerByUnitID:group.ID];
    if(groupChatForm)
        [groupChatForm onGroupChangedToType:type operator:operatorID toUser:targetUserID];
}



-(void)unitCommentNameChanged:(id<IOrayTalkUnit>)unit
{
    if (unit.unitType == OrayTalkUnitTypeOrg)
    {
        return;
    }
    
    if(unit.unitType == OrayTalkUnitTypeGroup)
    {
        id<IGroupChatForm> groupChatForm = (id<IGroupChatForm>)[_resourceCenter.chatViewController getExistedControllerByUnitID:unit.ID];
        if (groupChatForm)
        {
            [groupChatForm unitCommentNameChanged:unit];
        }
        return;
    }
    
    id<IFriendChatForm> chatForm = (id<IFriendChatForm>)[_resourceCenter.chatViewController getExistedControllerByUnitID:unit.ID];
    if (chatForm)
    {
        [chatForm unitCommentNameChanged:unit];
    }
    
    for (NSObject<IChatForm>* form in [_resourceCenter.chatViewController getAllViewControllers]) {
        NSObject<IChatForm>* groupChatForm = (NSObject<IChatForm>*)form;
        if(groupChatForm && [groupChatForm respondsToSelector:@selector(unitCommentNameChanged:)])
        {
            [groupChatForm unitCommentNameChanged:unit];
        }
    }
    
    
}
-(void)echoMessageReceivedFromClientType:(ClientTypeEnum)cType sourceUserId:(NSString *)sourceUserId meidaType:(OrayTalkCommunicateMediaType)mediaType communicateType:(OrayTalkCommunicateType)communicateType tag:(NSString *)tag
{
    id<IFriendChatForm> mediaController = [OrayTalkLoginUtility.sharedInstance.resourceCenter.chatViewController getMediaCommunicateChatViewController:sourceUserId createInd:YES];
    if(mediaController) {
        [mediaController handleMediaCommunicate:mediaType commType:communicateType withTag:tag handleOnDeviceType:cType isEcho:YES];
    }
}
-(void)mediaCommunicateReceived:(NSString *)sourceUserID mediaType:(OrayTalkCommunicateMediaType)mediaType communicateType:(OrayTalkCommunicateType)communicateType tag:(NSString *)tag handleOnDeviceType:(ClientTypeEnum)ctype
{
    //表明是组视频
    if(mediaType == OrayTalkCommunicateMediaTypeRemoteControl || mediaType == OrayTalkCommunicateMediaTypeRemoteDisk || (tag != nil && [tag hasPrefix:@"*"])) {
        return;
    }
            
    [OrayTalkLoginUtility executeToUpdateUI:^{
        UINavigationController* navigationController = (UINavigationController*)UIApplication.sharedApplication.keyWindow.rootViewController;
        if (communicateType == OrayTalkCommunicateTypeAgree && (communicateType == OrayTalkCommunicateMediaTypeAudio || communicateType == OrayTalkCommunicateMediaTypeVideo)) {
            id<IFriendChatForm> mediaController = [OrayTalkLoginUtility.sharedInstance.resourceCenter.chatViewController getMediaCommunicateChatViewController:sourceUserID createInd:NO];
            if (mediaController == nil) {
                [_resourceCenter.clientOutter sendMediaCommunicateToUser:sourceUserID mediaType:mediaType communicateType:OrayTalkCommunicateTypeTerminate tag:nil clientType:ctype];
                return;
            }
        }
        id<IFriendChatForm> mediaController = [OrayTalkLoginUtility.sharedInstance.resourceCenter.chatViewController getMediaCommunicateChatViewController:sourceUserID createInd:YES];
        if(communicateType == OrayTalkCommunicateTypeRequest)
        {
            if (navigationController.presentedViewController != nil && navigationController.presentedViewController.class == [MediaCommunicationChatViewController class]) {
                return;
            }

            ((UIViewController*)mediaController).modalPresentationStyle = UIModalPresentationFullScreen;
            mediaController.ownerVC = navigationController.viewControllers.lastObject;
           
            if ([navigationController.topViewController isKindOfClass:UITabBarController.class]) {
                [((UITabBarController*)navigationController.topViewController).selectedViewController presentViewController:(UIViewController*)mediaController animated:YES completion:nil];
            }
            else {
                [navigationController.viewControllers.lastObject presentViewController:(UIViewController*)mediaController animated:YES completion:nil];
            }
        }
        
        [mediaController handleMediaCommunicate:mediaType commType:communicateType withTag:tag handleOnDeviceType:ctype isEcho:NO];
    }];
    
}
-(void)echoChatMessageReceivedFromClientType:(ClientTypeEnum)cType sourceUserId:(NSString *)sourceUserId content:(ChatBoxContent *)data
{
    id<IFriendChatForm> form = (id<IFriendChatForm>)[_resourceCenter.chatViewController getViewControllerByUnitID:sourceUserId creationFlag:YES];
    
    if(form)
    {
        
        [form handleEchoMessage:data];
    }
    
    [_resourceCenter.chatViewController onNewMessageToUnit:sourceUserId];

}


@end
