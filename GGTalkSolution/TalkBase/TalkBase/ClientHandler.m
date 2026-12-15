//
//  ClientHandler.m
//
//  Created by Ping Zhang on 23/05/2017.
//  Copyright © 2017 Ping Zhang. All rights reserved.
//

#import "ClientHandler.h"
#import "ResourceCenter.h"
#import <ESFramework_M/ESFramework_M.h>
#import <TalkBase/TalkBase-Swift.h>
#import <OMCSFramework/OMCSFramework.h>
@interface ClientHandler()<RapidPassiveEngineDelegate, ContactsOutterDelegate, FileOutterDelegate, FileTransferingDelegate, BasicOutterDelegate>

@end

@implementation ClientHandler
@synthesize silenceOnFriendAdded;
-(id)init
{
    if(self = [super init])
    {
        silenceOnFriendAdded = NO;
    }
    return self;
}
-(id)initUsingCenter:(ResourceCenter *)center withListNofity:(RecentListViewControllerNotify *)notify
{
    if(self = [super init])
    {
        _resourceCenter = center;
        _brige4ClientOutter = (id<IBridge4Client>)center.clientOutter;
        
        if (![_resourceCenter.rapidPassiveEngine.basicOutter.basicOutterDelegates containsObject:self]) {
            [_resourceCenter.rapidPassiveEngine.basicOutter.basicOutterDelegates addObject:self];
        }
        
        if(![_resourceCenter.rapidPassiveEngine.rapidEngineDelegates containsObject:self])
        {
            [_resourceCenter.rapidPassiveEngine.rapidEngineDelegates addObject:self];
        }
        if(![_resourceCenter.rapidPassiveEngine.contactsOutter.contactsOutterDelegates containsObject:self])
        {
            [_resourceCenter.rapidPassiveEngine.contactsOutter.contactsOutterDelegates addObject:self];
        }
        if(![_resourceCenter.rapidPassiveEngine.fileOutter.fileOutterDelegates containsObject:self])
        {
            [_resourceCenter.rapidPassiveEngine.fileOutter.fileOutterDelegates addObject:self];
        }
        
        if(![_resourceCenter.rapidPassiveEngine.fileOutter.fileReceivingDelegates containsObject:self])
        {
            [_resourceCenter.rapidPassiveEngine.fileOutter.fileReceivingDelegates addObject:self];
        }
        
        if(![_resourceCenter.rapidPassiveEngine.fileOutter.fileSendingDelegates containsObject:self])
        {
            [_resourceCenter.rapidPassiveEngine.fileOutter.fileSendingDelegates addObject:self];
        }
        _recentListViewControllerNotify = notify;
    }
    return self;
}


-(void)fileTransStarted:(TransferingProject *)project
{
    //如果发送者id是自己， 表明是发送文件
    if([project.senderID isEqualToString:[NSString stringWithFormat:@"%d#%@", _resourceCenter.rapidPassiveEngine.currentClientType, _resourceCenter.clientGlobalCache.currentUser.ID]])
    {
        NSString* accepterId = nil;
        ClientTypeEnum accepterClientType = Others;
        NSString* offlineFileAccepterId = [Comment4OfflineFile parseUserIdByComment:project.comment withOutClientType:&accepterClientType];
        BOOL onflineFileFlag = offlineFileAccepterId != nil;
        
        if(onflineFileFlag)
        {
            accepterId = offlineFileAccepterId;
            if(![accepterId isEqualToString:_resourceCenter.currentUserID] || accepterClientType == _resourceCenter.rapidPassiveEngine.currentClientType)
            {
                return;
            }
        }
        else
        {
            accepterId = project.accepterID;
        }
        if([_recentListViewControllerNotify.notifySupporter needShowChat4User:accepterId])
        {
            [_brige4ClientOutter onSendingFileTransferStarting:_resourceCenter.currentUserID audienceId:accepterId project:project];
        }
        else
        {
            [_recentListViewControllerNotify updateFileRequestWithSenderId:_resourceCenter.currentUserID audienceId:accepterId project:project status:FileTransferStatusStartingSend withType:ActiveCancel];
        }
        
    }
    else
    {
        NSString* senderId = nil;
        ClientTypeEnum senderClientType = Others;
        NSString* offlineFileSenderId = [Comment4OfflineFile parseUserIdByComment:project.comment withOutClientType:&senderClientType];
        BOOL offlineFlieFlag = offlineFileSenderId != nil;
        
        if(offlineFlieFlag)
        {
            senderId = offlineFileSenderId;
            if([senderId isEqualToString:_resourceCenter.currentUserID] && senderClientType == _resourceCenter.rapidPassiveEngine.currentClientType)
            {
                return;
            }
        }
        
        if(!senderId) senderId = project.senderID;
        
        if([_recentListViewControllerNotify.notifySupporter needShowChat4User:senderId])
        {
            [_brige4ClientOutter onAcceptFileTransferStarting:senderId audienceId:_resourceCenter.currentUserID project:project];
        }
        else
        {
            [_recentListViewControllerNotify updateFileRequestWithSenderId:senderId audienceId:senderId project:project status:FileTransferStatusStartingAccept withType:ActiveCancel];
        }
    }
}
-(void)fileTransCompleted:(TransferingProject *)project
{
    //如果发送者id是自己， 表明是发送文件
    if([project.senderID isEqualToString:[NSString stringWithFormat:@"%d#%@", _resourceCenter.rapidPassiveEngine.currentClientType,_resourceCenter.clientGlobalCache.currentUser.ID]])
    {
        NSString* accepterId = nil;
        ClientTypeEnum accepterClientType = Others;
        NSString* offlineFileAccepterId = [Comment4OfflineFile parseUserIdByComment:project.comment withOutClientType:&accepterClientType];
        BOOL onflineFileFlag = offlineFileAccepterId != nil;
        
        if(onflineFileFlag)
        {
            accepterId = offlineFileAccepterId;
            if(![accepterId isEqualToString:_resourceCenter.currentUserID] || accepterClientType == _resourceCenter.rapidPassiveEngine.currentClientType)
            {
                return;
            }
        }
        else
        {
            accepterId = project.accepterID;
        }
        if([_recentListViewControllerNotify.notifySupporter needShowChat4User:accepterId])
        {
            [_brige4ClientOutter onSendFileTransferCompleted:accepterId audienceId:_resourceCenter.currentUserID project:project];
        }
        else
        {
            [_recentListViewControllerNotify updateFileRequestWithSenderId:_resourceCenter.currentUserID audienceId:accepterId project:project status:FileTransferStatusCompletedSend withType:ActiveCancel];
        }
    }
    else
    {
        NSString* senderId = nil;
        ClientTypeEnum senderClientType = Others;
        NSString* offlineFileSenderId = [Comment4OfflineFile parseUserIdByComment:project.comment withOutClientType:&senderClientType];
        BOOL offlineFlieFlag = offlineFileSenderId != nil;
        
        if(offlineFlieFlag)
        {
            senderId = offlineFileSenderId;
            if([senderId isEqualToString:_resourceCenter.currentUserID] && senderClientType == _resourceCenter.rapidPassiveEngine.currentClientType)
            {
                return;
            }
        }
        
        if(!senderId) senderId = project.senderID;
        
        if([_recentListViewControllerNotify.notifySupporter needShowChat4User:senderId])
        {
            [_brige4ClientOutter onAcceptFileTransferCompleted:senderId audienceId:senderId project:project];
        }
        else
        {
            [_recentListViewControllerNotify updateFileRequestWithSenderId:senderId audienceId:senderId project:project status:FileTransferStatusCompletedAccept withType:ActiveCancel];
        }
    }
}

-(void)fileTransDisruptted:(TransferingProject *)project withType:(FileTransDisrupttedType)disrupttedType
{
    if([project.senderID isEqualToString:[NSString stringWithFormat:@"%d#%@", _resourceCenter.rapidPassiveEngine.currentClientType,_resourceCenter.clientGlobalCache.currentUser.ID]])
    {
        NSString* accepterId = nil;
        ClientTypeEnum accepterClientType = Others;
        NSString* offlineFileAccepterId = [Comment4OfflineFile parseUserIdByComment:project.comment withOutClientType:&accepterClientType];
        BOOL onflineFileFlag = offlineFileAccepterId != nil;
        
        if(onflineFileFlag)
        {
            accepterId = offlineFileAccepterId;
            if(![accepterId isEqualToString:_resourceCenter.currentUserID] || accepterClientType == _resourceCenter.rapidPassiveEngine.currentClientType)
            {
                return;
            }
        }
        else
        {
            accepterId = project.accepterID;
        }
        if([_recentListViewControllerNotify.notifySupporter needShowChat4User:accepterId])
        {
            [_brige4ClientOutter onFileDistrupptedOnSendToUser:accepterId audienceId:accepterId project:project distrupptedType:disrupttedType];
        }
        else
        {
            [_recentListViewControllerNotify updateFileRequestWithSenderId:accepterId audienceId:accepterId project:project status:FileTransferStatusFailedSend withType:disrupttedType];
        }
    }
    else
    {
        NSString* senderId = nil;
        ClientTypeEnum senderClientType = Others;
        NSString* offlineFileSenderId = [Comment4OfflineFile parseUserIdByComment:project.comment withOutClientType:&senderClientType];
        BOOL offlineFlieFlag = offlineFileSenderId != nil;
        
        if(offlineFlieFlag)
        {
            senderId = offlineFileSenderId;
            if([senderId isEqualToString:_resourceCenter.currentUserID] && senderClientType == _resourceCenter.rapidPassiveEngine.currentClientType)
            {
                return;
            }
        }
        
        if(!senderId) senderId = project.senderID;
        
        if([_recentListViewControllerNotify.notifySupporter needShowChat4User:senderId])
        {
            [_brige4ClientOutter onFileDistrupptedOnAcceptFromUser:senderId audienceId:senderId project:project distrupptedType:disrupttedType];
        }
        else
        {
           [_recentListViewControllerNotify updateFileRequestWithSenderId:senderId audienceId:senderId project:project status:FileTransferStatusFailedAccept withType:disrupttedType];
        }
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
    FileModelEntity* entity = [FileModelEntity new];
    entity.projectId = projectID;
    entity.fileSize = totalSize;
    entity.fileName = fileName;
    entity.recumedProjectItem = resumedItem;
    entity.fileTransferStatus = FileTransferStatusNotStartingAccept;
    FileChatBoxContent* fileBoxContext = [FileChatBoxContent new];
    fileBoxContext.fileInfo = entity;
    [fileBoxContext setOfflineMessageFlag:offlineFlieFlag];
    [fileBoxContext setMessageChatTime:NSDate.date];

    if([_recentListViewControllerNotify.notifySupporter needShowChat4User:senderID])
    {
        [_brige4ClientOutter onSendingFileRequestReceivedFromUser:senderID clientType:senderType fileContent:fileBoxContext echoFlag:[senderID isEqualToString:_resourceCenter.currentUserID]];
    }
    else
    {
        [_recentListViewControllerNotify pushFileRequestRecieveMessageByUser:senderID infoType:_resourceCenter.talkBaseInfoTypes.fileSendingRequest clientType:senderType echoFlag:[senderID isEqualToString:_resourceCenter.currentUserID] fileInfoData:fileBoxContext];
    }
}

-(void)echoMessageReceivedFromClientType:(ClientTypeEnum)cType sourceUser:(NSString *)sourceUserId informationType:(int)infoType content:(NSData *)msg tag:(NSString *)tag
{

    if(infoType == _resourceCenter.talkBaseInfoTypes.mediaCommunication)
    {
        MediaCommunicateContract* sample = [[MediaCommunicateContract alloc]init];
        MediaCommunicateContract* contract = (MediaCommunicateContract*)[sample deserializeFromNSData:msg];
        [_brige4ClientOutter onEchoMessageReceivedFromClientType:cType sourceUser:sourceUserId meidaType:contract.communicateMediaType communicateType:contract.communicateType tag:tag];
        return;
    }
    if(infoType == _resourceCenter.talkBaseInfoTypes.chat) {
        TextChatBoxContent* sample = [TextChatBoxContent new];
        TextChatBoxContent* chat = (TextChatBoxContent*)[sample deserializeFromNSData:msg];
        [chat setOfflineMessageFlag:NO];
        [chat setMessageChatTime:NSDate.date];
        sourceUserId = tag;
        if([_recentListViewControllerNotify.notifySupporter needShowChat4User: sourceUserId])
        {
            [_brige4ClientOutter onChatMessageEchoReceivedFromClientType:cType sourceUserId:sourceUserId content:chat];
        }
        else
        {
            [_recentListViewControllerNotify pushFriendMessageByUser:sourceUserId infoType:infoType clientType:cType echoFlag:YES content:chat];
        }
        return;
    }
}

#pragma mark 接受其他设备发送到通知
-(void)messageReceivedFromUser:(NSString *)sourceUserID fromClientType:(ClientTypeEnum)cType informationType:(int)infoType content:(NSData *)msg tag:(NSString *)tag
{
    
    if(infoType == _resourceCenter.talkBaseInfoTypes.ban4UserInGroup)
    {
        GroupBan4UserContract* sample = [GroupBan4UserContract new];
        GroupBan4UserContract* contract = (GroupBan4UserContract*)[sample deserializeFromNSData:msg];
        [_brige4ClientOutter onGroupBan4UserReceivedWithOperator:contract.operatorId group:contract.groupId banTime:contract.minutes comment:contract.comment];
    }
    else if(infoType == _resourceCenter.talkBaseInfoTypes.userStateChanged)
      {
          _resourceCenter.userFunctionState =(UserFunctionState)[tag intValue];

      }
    else if(infoType == _resourceCenter.talkBaseInfoTypes.removeBanUserInGroup)
    {
        RemoveGroupBan4UserContract* sample = [RemoveGroupBan4UserContract new];
        RemoveGroupBan4UserContract* contract = (RemoveGroupBan4UserContract*)[sample deserializeFromNSData:msg];
        [_brige4ClientOutter onRemoveGroupBan4UserInGroupReceived:contract.groupId];
    }
    else if(infoType == _resourceCenter.talkBaseInfoTypes.requestAddFriend)
    {
        RequestAddFriendContract* sample = [RequestAddFriendContract new];
        RequestAddFriendContract* contract = (RequestAddFriendContract*)[sample deserializeFromNSData:msg];
        [_recentListViewControllerNotify pushFriendAddMessageByRequesterId:contract.requesterId comment:contract.comment clientType:cType];
    }
    if(infoType == _resourceCenter.talkBaseInfoTypes.requestAddGroup)
    {
        RequestAddGroupContract* sample = [RequestAddGroupContract new];
        RequestAddGroupContract* contract = (RequestAddGroupContract*)[sample deserializeFromNSData:msg];
        [_recentListViewControllerNotify pushGroupAddMessageByRequesterId:contract.requesterId comment:contract.comment group:contract.groupId clientType:cType];
    }
    else if(infoType == _resourceCenter.talkBaseInfoTypes.handleAddFriendRequest)
    {
        HandleAddFriendRequestContract* sample = [HandleAddFriendRequestContract new];
        HandleAddFriendRequestContract* contract = (HandleAddFriendRequestContract*)[sample deserializeFromNSData:msg];
        
        if (contract.isAgreed) {
            //[_recentListViewControllerNotify pushHandleAddFriendRequestMessageByRequesterId:contract.requesterId accepterId:contract.accepterId requestCatalog:contract.requesterCatalogName acceptCatalog:contract.accepterCatalogName acceptFlag:contract.isAgreed clientType:cType];
            
        }
        
    }
    else if(infoType == _resourceCenter.talkBaseInfoTypes.handleAddGroupRequest)
    {
        HandleAddGroupRequestContract* sample = [HandleAddGroupRequestContract new];
        HandleAddGroupRequestContract* contract = (HandleAddGroupRequestContract*)[sample deserializeFromNSData:msg];
        
        [_recentListViewControllerNotify pushHandleAddGroupRequestMessageByRequesterId:contract.requesterId group:contract.groupId agreeFlag:contract.isAgreed clientType:cType];
    }
    else if(infoType == _resourceCenter.talkBaseInfoTypes.getAddRequestPage)
    {
        AddFriendRequestPage* sample = [AddFriendRequestPage new];
        AddFriendRequestPage* contract = (AddFriendRequestPage*)[sample deserializeFromNSData:msg];
        [_recentListViewControllerNotify getAddFriendPageList:contract.addFriendRequestList total:contract.totalEntityCount];
    }
    else if(infoType == _resourceCenter.talkBaseInfoTypes.getAddGroupPage)
    {
        AddGroupRequestPage* sample = [AddGroupRequestPage new];
        AddGroupRequestPage* contract = (AddGroupRequestPage*)[sample deserializeFromNSData:msg];
        [_recentListViewControllerNotify getAddGroupPageList:contract.addGroupRequestList total:contract.totalEntityCount];
    }
    else if(infoType == _resourceCenter.talkBaseInfoTypes.audioMessage)
    {
        if(![_resourceCenter.clientGlobalCache.currentUser isFriend:sourceUserID]) return;
        AudioMessage* sample = [AudioMessage new];
        AudioMessage *contract = (AudioMessage*)[sample deserializeFromNSData:msg];
        AudioChatBoxContent* audioChatBoxContent = [AudioChatBoxContent new];
        audioChatBoxContent.audioMessage = contract;
        [audioChatBoxContent setOfflineMessageFlag: NO];
        [audioChatBoxContent setMessageChatTime:(contract.creationTime == nil ? [NSDate new] : contract.creationTime)];
        //[audioChatBoxContent setMessageChatTime:(contract.creationTime == nil ? NSDate() : contract.creationTime)];
        
        //这里用来判断是否有相关的chatform显示， 如果有显示， 那么就使用clientoutter直接显示，不需要push到queue里面
        if([_recentListViewControllerNotify.notifySupporter needShowChat4User:sourceUserID])
        {
            [_brige4ClientOutter onRecieveAudioMessageFromUser:sourceUserID clientType:cType auidoContent:audioChatBoxContent echoFlag:NO];
            
        }
        else
        {
            [_recentListViewControllerNotify pushAudioMessageRecieveMessageByUser:sourceUserID infoType:infoType clientType:cType echoFlag:NO audioData:audioChatBoxContent];
        }
    }
    else if(infoType == _resourceCenter.talkBaseInfoTypes.chat)
    {
        //如果是普通聊天
        if([_resourceCenter.currentUserID isEqualToString:tag])
        {
            return;
        }
        //if(![_resourceCenter.clientGlobalCache.currentUser isFriend:tag]) return;
        sourceUserID = tag;
        TextChatBoxContent* sample = [TextChatBoxContent new];
        TextChatBoxContent* textChat = (TextChatBoxContent*)[sample deserializeFromNSData:msg];
        [textChat setOfflineMessageFlag:NO];
        [textChat setMessageChatTime:NSDate.date];
        //如果当前活动View在对话聊天， 那么找到对应的用户窗口
        if([_recentListViewControllerNotify.notifySupporter needShowChat4User:sourceUserID])
        {
            //在聊天窗口下
            //1. append消息到聊天穿阿嚏
            //2. 更新lastWord消息到对应用户并且保存
            [_brige4ClientOutter onChatMessageReceivedBy:sourceUserID chatContext:textChat];
        }
        else
        {
            //在非聊天窗口下或者找不到对应用户的窗口
            //1. 首先把消息放入到消息队列中，方便取出
            //2. 更新lastword消息到对应的用户并且保存
            //在取出消息时，即用户pickout消息时，将消息从队列中取出来，并且清空对应队列即可
            [_recentListViewControllerNotify pushFriendMessageByUser:sourceUserID infoType:infoType clientType:cType echoFlag:NO content:textChat];
        }
    }
    else if(infoType == _resourceCenter.talkBaseInfoTypes.orgChat)
    {
        //现在暂时没有orgChat， 暂时不处理
        NSArray<NSString*>* ary = [tag componentsSeparatedByString:@","];
        NSString* speaker = ary[0];
        NSString* orgID = ary[1];
        TextChatBoxContent* sample = [TextChatBoxContent new];
        TextChatBoxContent* textChat = (TextChatBoxContent*)[sample deserializeFromNSData:msg];
        [textChat setOfflineMessageFlag:NO];
        [textChat setMessageChatTime:NSDate.date];
       // [textChat setOccurTime:[NSDate new]];
        if(_recentListViewControllerNotify != nil)
        {
            [_recentListViewControllerNotify pushOrgMessageByBroadcasterID:speaker inOrg:orgID broadcastType:infoType content:textChat];
        }
        else
        {
            [_brige4ClientOutter onOrgChatMessageReceivedBy:speaker inOrg:orgID content:textChat];
        }
    }
    else if(infoType == _resourceCenter.talkBaseInfoTypes.userHeadImageChanged)
    {
        ChangeHeadImageContract *sample = [[ChangeHeadImageContract alloc]init];
        ChangeHeadImageContract* contract = (ChangeHeadImageContract*)[sample deserializeFromNSData:msg];
        [_resourceCenter.clientGlobalCache updateHeadImageForUser:contract.userId index:contract.headImageIndex imageData:contract.headImage version:contract.userLatestVersion];
    }
    else if(infoType == _resourceCenter.talkBaseInfoTypes.userBusinessInfoChanged)
    {
        UserBusinessInfoChangedNotifyContract* sample = [[UserBusinessInfoChangedNotifyContract alloc]init];
        UserBusinessInfoChangedNotifyContract* contract = (UserBusinessInfoChangedNotifyContract*)[sample deserializeFromNSData:msg];
        [_resourceCenter.clientGlobalCache updateUserBusinessInfoByID:contract.userId info:contract.businessInfo version:contract.latestVersion];
    }
    else if(infoType == _resourceCenter.talkBaseInfoTypes.systemMessage)
    {
        SystemMessageContract* sample = [[SystemMessageContract alloc]init];
        SystemMessageContract* contract = (SystemMessageContract*)[sample deserializeFromNSData:msg];
        [_brige4ClientOutter onSystemMessageReceivedBy:contract.sourceUserId inUnit:contract.receiverUnitId msgType:contract.systemMessageType content:contract.content msgMode:contract.useOfflineMessageMode onTime:nil];
    }
    else if(infoType == _resourceCenter.talkBaseInfoTypes.systemMessageInOrg)
    {
        SystemMessageInOrgContract* sample = [[SystemMessageInOrgContract alloc]init];
        SystemMessageInOrgContract* contract = (SystemMessageInOrgContract*)[sample deserializeFromNSData:msg];
        [_brige4ClientOutter onSystemMessageInOrgReceivedBy:contract.sourceUserId inOrg:contract.receiverOrgId msgType:contract.systemMessageType content:contract.content msgMode:contract.useOfflineMessageMode onTime:nil];
    }
    else if(infoType == _resourceCenter.talkBaseInfoTypes.mediaCommunication)
    {
        MediaCommunicateContract* sample = [[MediaCommunicateContract alloc]init];
        MediaCommunicateContract* contract = (MediaCommunicateContract*)[sample deserializeFromNSData:msg];
        
        if  (contract.destClientType != AllDevice && contract.destClientType != IOS) {
            return;
        }
        
        
        NSString* userIdConverted = sourceUserID == nil || [sourceUserID isEqualToString:@"_0"] ? tag : sourceUserID;
        
        if ([MultimediaManager.multimediaManager deviceIsWorkingForDeviceType:Microphone] && contract.communicateType == CommunicateTypeRequest) {
            [_resourceCenter.clientOutter sendMediaCommunicateToUser:userIdConverted mediaType:contract.communicateMediaType communicateType:CommunicateTypeBusy tag:@"" clientType:IOS];
            return;
        }
        NSLog(@"get reply from dest, contract tag: %@", contract.tag);
        [_brige4ClientOutter onMediaCommunicateReceivedBy:userIdConverted meidaType:contract.communicateMediaType communicateType:contract.communicateType tag:contract.tag handleOnDeviceType:cType];

    }
    else if(infoType == _resourceCenter.talkBaseInfoTypes.friendAddedNotify)
    {
        GGTalkUserEntity *sample = [[GGTalkUserEntity alloc]init];
        id<IOrayUser> owner = (id<IOrayUser>)[sample deserializeFromNSData:msg];
        [_resourceCenter.clientGlobalCache.currentUser addFriendWithFriendId:owner.ID to:FunctionOptions.defaultFriendCatalog];
        if(!self.silenceOnFriendAdded)
        {
            if(_recentListViewControllerNotify)
            {
                [_recentListViewControllerNotify notifyFriendAdded:sourceUserID addedUser:owner];
            }
           
        }
    }
    else if(infoType == _resourceCenter.talkBaseInfoTypes.snapchatRead)
    {
//        if([_resourceCenter.currentUserID isEqualToString:tag])
//        {
//            return;
//        }
        if(![_resourceCenter.clientGlobalCache.currentUser isFriend:sourceUserID]) return;

        SnapChatReadBoxContent* sample = [[SnapChatReadBoxContent alloc]init];
        SnapChatReadBoxContent* contract = (SnapChatReadBoxContent*)[sample deserializeFromNSData:msg];
        [contract setOfflineMessageFlag:NO];
        [contract setMessageChatTime:NSDate.date];
        
        [_resourceCenter.localChatRecordPersister deleteSnapChatMessageById:contract.messageId];
        id<IOrayUnit> destUnit = [_resourceCenter.clientGlobalCache getUnitByID:sourceUserID];
        if (destUnit.lastWordsRecord != nil && destUnit.lastWordsRecord.chatContent != nil &&
            destUnit.lastWordsRecord.chatContent != nil && destUnit.lastWordsRecord.chatContent.chatboxContentType == ChatMessageTypeSnap &&
            [((SnapChatMessageBoxContent*)destUnit.lastWordsRecord.chatContent).id isEqualToString:contract.messageId]) {
            [_resourceCenter.clientOutter setLastWordsRecordToUnitBySpeakUserId:_resourceCenter.clientGlobalCache.currentUser.ID toAudience:sourceUserID chatContent:nil chatType:ChatMessageTypeText unitType:OrayUnitTypeUser triggerRecentUI:YES];
        }
        
       
      
        [_brige4ClientOutter onSnapchatReadBy:sourceUserID content:contract];
        return;
    }
    else if(infoType == _resourceCenter.talkBaseInfoTypes.snapchat)
    {
        if([_resourceCenter.currentUserID isEqualToString:tag])
        {
            return;
        }
        if(![_resourceCenter.clientGlobalCache.currentUser isFriend:tag]) return;
        sourceUserID = tag;
        SnapChatMessageBoxContent* sample = [[SnapChatMessageBoxContent alloc]init];
        SnapChatMessageBoxContent* contract = (SnapChatMessageBoxContent*)[sample deserializeFromNSData:msg];
        [contract setOfflineMessageFlag:NO];
        [contract setMessageChatTime:NSDate.date];
        if([_recentListViewControllerNotify.notifySupporter needShowChat4User:sourceUserID])
        {
             [_brige4ClientOutter onSnapchatBy:sourceUserID content:contract];
        }
        else
        {
            [_recentListViewControllerNotify pushFriendMessageByUser:sourceUserID infoType:infoType clientType:cType echoFlag:YES content:contract];
        }

         return;
    }
    else if(infoType == OperationInformationTypeUserStateChanged)
    {

//        [_brige4ClientOutter onUserStateChanged:state];
    }
}


-(BOOL)canHandleByType:(int)informationType
{
    return [_resourceCenter.talkBaseInfoTypes containsInfoType:informationType];
  
}

#pragma mark 接受其他设备发送到通知
- (void)handleInformationFromSourceUser:(NSString *)sourceUserID clientType:(ClientTypeEnum)cType informationType:(int)type requestInformation:(NSData *)info
{
    if(type == _resourceCenter.talkBaseInfoTypes.recieveOfflineMessage)
    {
        OfflineMessage* sample = [[OfflineMessage alloc]init];
        OfflineMessage* msg = (OfflineMessage*)[sample deserializeFromNSData:info];
        if(msg.informationType == _resourceCenter.talkBaseInfoTypes.chat)
        {
            TextChatBoxContent* chatSample = [TextChatBoxContent new];
            TextChatBoxContent* textChat = (TextChatBoxContent*)[chatSample deserializeFromNSData:msg.information];
            [textChat setInformationType4OfflineMsg:msg.informationType];
            [textChat setMessageChatTime:msg.time];
            [textChat setOfflineMessageFlag:YES];
            //判断当前聊天窗口是不是对应发送者
            if([_recentListViewControllerNotify.notifySupporter needShowChat4User:msg.sourceUserId]) {
                
                [_brige4ClientOutter onChatMessageReceivedBy:msg.sourceUserId chatContext:textChat];
            }
            else {
                [_recentListViewControllerNotify pushFriendMessageByUser:msg.sourceUserId infoType:type clientType:cType echoFlag:NO content:textChat];
            }
            return;
        }
        
        if(msg.informationType == _resourceCenter.talkBaseInfoTypes.groupChat)
        {
            //是本人发布的，那么就不处理
            if ([msg.sourceUserId isEqualToString:_resourceCenter.currentUserID]) return;
           
            TextChatBoxContent* chatSample = [TextChatBoxContent new];
            TextChatBoxContent* textChat = (TextChatBoxContent*)[chatSample deserializeFromNSData:msg.information];
            [textChat setInformationType4OfflineMsg:msg.informationType];
            [textChat setMessageChatTime:msg.time];
            [textChat setOfflineMessageFlag:YES];
            if([_recentListViewControllerNotify.notifySupporter needTwinkle4Group:msg.groupId])
                [_brige4ClientOutter onGroupChatMessageReceivedBy:msg.sourceUserId inGroup:msg.groupId content:textChat];
            else
                [_recentListViewControllerNotify pushGroupMessageByBroadcast:msg.sourceUserId inGroup:msg.groupId broadcastType:type content:textChat];
            return;
        }
        
        if(msg.informationType == _resourceCenter.talkBaseInfoTypes.orgChat)
        {
            TextChatBoxContent* chatSample = [TextChatBoxContent new];
            TextChatBoxContent* textChat = (TextChatBoxContent*)[chatSample deserializeFromNSData:msg.information];
            [textChat setInformationType4OfflineMsg:msg.informationType];
            [textChat setMessageChatTime:msg.time];
            [textChat setOfflineMessageFlag:YES];
            if([_recentListViewControllerNotify.notifySupporter needTwinkle4Org:msg.groupId])
                [_brige4ClientOutter onOrgChatMessageReceivedBy:msg.sourceUserId inOrg:msg.groupId content:textChat];
            else
                [_recentListViewControllerNotify pushOrgMessageByBroadcasterID:msg.sourceUserId inOrg:msg.groupId broadcastType:type content:textChat];
            return;
        }
        
        if(msg.informationType == _resourceCenter.talkBaseInfoTypes.systemMessage)
        {
            SystemMessageContract* sample = [[SystemMessageContract alloc]init];
            SystemMessageContract* contract = (SystemMessageContract*)[sample deserializeFromNSData:msg.information];
            [_brige4ClientOutter onSystemMessageReceivedBy:contract.sourceUserId inUnit:contract.receiverUnitId msgType:contract.systemMessageType content:contract.content msgMode:contract.useOfflineMessageMode onTime:msg.time];
            return;
        }
        
        if(msg.informationType == _resourceCenter.talkBaseInfoTypes.systemMessageInOrg)
        {
            SystemMessageInOrgContract* sample = [[SystemMessageInOrgContract alloc]init];
            SystemMessageInOrgContract* contract = (SystemMessageInOrgContract*)[sample deserializeFromNSData:info];//?这里用info来反序列化?
            [_brige4ClientOutter onSystemMessageInOrgReceivedBy:contract.sourceUserId inOrg:contract.receiverOrgId msgType:contract.systemMessageType content:contract.content msgMode:contract.useOfflineMessageMode onTime:nil];
            return;
        }
        
    }
    
    if(type == _resourceCenter.talkBaseInfoTypes.offlineFileResultNotify)
    {
        OfflineFileResultNotifyContract *sample = [[OfflineFileResultNotifyContract alloc]init];
        OfflineFileResultNotifyContract* contract = (OfflineFileResultNotifyContract*)[sample deserializeFromNSData:info];
        
        
        return;
    }
    
    if(type == _resourceCenter.talkBaseInfoTypes.someoneRegisteredNotify)
    {
        GGTalkUserEntity* sample = [[GGTalkUserEntity alloc]init];
        id<IOrayUser> user = (id<IOrayUser>)[sample deserializeFromNSData:info];
        [_resourceCenter.clientGlobalCache onSomeoneRegistered:user];
        return;
    }
    
    if(type == _resourceCenter.talkBaseInfoTypes.someoneDeletedNotify)
    {
        OperateContract* sample = [[OperateContract alloc]init];
        OperateContract* contract = (OperateContract*)[sample deserializeFromNSData:info];
        [_resourceCenter.clientGlobalCache onUserDeletedWithUserID:contract.targetUserId byOperator:contract.operatorUserId];
        return;
    }
    
    if(type == _resourceCenter.talkBaseInfoTypes.inputingNotify)
    {
        [_brige4ClientOutter onInptingNotifyReceivedBy:sourceUserID];
        return;
    }
    
    if(type == _resourceCenter.talkBaseInfoTypes.friendRemoveNotify)
    {
        NSString* friendId = [[NSString alloc]initWithData:info encoding:NSUTF8StringEncoding];
        [_resourceCenter.clientGlobalCache onRemoveFriend:friendId];
        
        return;
    }
    
    if(type == _resourceCenter.talkBaseInfoTypes.userBusinessInfoChanged)
    {
        ChangeUserBaseInfoContract* sample = [[ChangeUserBaseInfoContract alloc]init];
        ChangeUserBaseInfoContract* contract = (ChangeUserBaseInfoContract*)[sample deserializeFromNSData:info];
        
        [_resourceCenter.clientGlobalCache updateUserBaseInfoByID:contract.userId name:contract.name signature:contract.signature orgID:contract.orgId version:contract.userLatestVersion];
        return;
    }
    
    if(type == _resourceCenter.talkBaseInfoTypes.userStatusChanged)
    {
        UserStatusChangedContract* sample = [[UserStatusChangedContract alloc]init];
        UserStatusChangedContract* contract = (UserStatusChangedContract*)[sample deserializeFromNSData:info];
        [_resourceCenter.clientGlobalCache changeUserStatusByID:contract.userId toStatus:contract.newedStatus];
        return;
    }
    
    if(type == _resourceCenter.talkBaseInfoTypes.vibration)
    {
        [_brige4ClientOutter onVibrationReceivedBy:sourceUserID];
        return;
    }
    
    if(type == _resourceCenter.talkBaseInfoTypes.addOrgItem)
    {
        GGTalkOrganization* orgSample = [[GGTalkOrganization alloc]init];
        NSString<IOrayOrgItem>* item = (NSString<IOrayOrgItem>*)[orgSample deserializeFromNSData:info];
        [_resourceCenter.clientGlobalCache.organizationManager addOrgItem:item];
        return;
    }
    
    if(type == _resourceCenter.talkBaseInfoTypes.updateOrgItem)
    {
        GGTalkOrganization* orgSample = [[GGTalkOrganization alloc]init];
        NSObject<IOrayOrgItem>* item = (NSObject<IOrayOrgItem>*)[orgSample deserializeFromNSData:info];
        [_resourceCenter.clientGlobalCache.organizationManager updateOrgItem:item];
        return;
    }
    
    if(type == _resourceCenter.talkBaseInfoTypes.deleteOrgItem)
    {
        NSString* itemID = [[NSString alloc]initWithData:info encoding:NSUTF8StringEncoding];
        
        [_resourceCenter.clientGlobalCache.organizationManager deleteOrgItem:itemID];
        return;
    }
    
    if(type == _resourceCenter.talkBaseInfoTypes.baseInfoChanged)
    {
        ChangeUserBaseInfoContract* sample = [[ChangeUserBaseInfoContract alloc]init];
        ChangeUserBaseInfoContract* contract = (ChangeUserBaseInfoContract*)[sample deserializeFromNSData:info];
        [_resourceCenter.clientGlobalCache updateUserBaseInfoByID:contract.userId name:contract.name
                                                        signature:contract.signature orgID:contract.orgId version:contract.userLatestVersion];
        return;
    }
    
    //这里接收视屏语音请求，包括单对单和群视频请求
    if(type == _resourceCenter.talkBaseInfoTypes.mediaCommunication)
    {
        MediaCommunicateContract* sample = [[MediaCommunicateContract alloc]init];
        MediaCommunicateContract* contract = (MediaCommunicateContract*)[sample deserializeFromNSData:info];
        
        
        if(contract.communicateType == CommunicateTypeTerminate)
        {
            if(_recentListViewControllerNotify)
            {
                NSString* messageForMedia = nil;
                
                if(contract.communicateMediaType == CommunicateMediaTypeAudio)
                {
                    messageForMedia = @"已经挂断语音通话";
                }
                else if(contract.communicateMediaType == CommunicateMediaTypeVideo)
                {
                    messageForMedia = @"已经挂断视频通话";
                }
                TextChatBoxContent* chatBoxContent = [[TextChatBoxContent alloc]init];
                
                chatBoxContent.text = messageForMedia;
                chatBoxContent.nonTextItemDictionary = nil;
                [chatBoxContent setOfflineMessageFlag:NO];
                [chatBoxContent setMessageChatTime:NSDate.date];
                [_recentListViewControllerNotify pushFriendMessageByUser:sourceUserID infoType:_resourceCenter.talkBaseInfoTypes.chat clientType:cType echoFlag:NO content:chatBoxContent];
            }
            return;
        }
        else if(contract.communicateType == CommunicateTypeBusy)
        {
            NSString* messageForMedia = nil;
            
            messageForMedia = @"对方正在通话中";
            
            TextChatBoxContent* chatBoxContent = [[TextChatBoxContent alloc]init];
            
            chatBoxContent.text = messageForMedia;
            chatBoxContent.nonTextItemDictionary = nil;
            [chatBoxContent setOfflineMessageFlag:NO];
            [chatBoxContent setMessageChatTime:NSDate.date];
            [_recentListViewControllerNotify pushFriendMessageByUser:sourceUserID infoType:_resourceCenter.talkBaseInfoTypes.chat clientType:cType echoFlag:NO content:chatBoxContent];
            return;
        }
        [_brige4ClientOutter onMediaCommunicateReceivedBy:sourceUserID meidaType:contract.communicateMediaType communicateType:contract.communicateType tag:contract.tag handleOnDeviceType:cType];
        
        return;
    }
}

- (NSData *)handleQueryFromSourceUser:(NSString *)sourceUserID clientType:(ClientTypeEnum)cType informationType:(int)type requestInformation:(NSData *)info {
    return nil;
}

-(void)broadcastReceivedFromUser:(NSString *)broadcasterID fromClientType:(ClientTypeEnum)cType withGroupID:(NSString *)groupID broadcastType:(NSInteger)broadcastType broadcastContent:(NSData *)content withTag:(NSString *)tag
{
    if(broadcastType == _resourceCenter.talkBaseInfoTypes.removeGroupBan)
    {
        [_brige4ClientOutter onRemoveGroupBanReceived:groupID];
        return;
    }
    if(broadcastType == _resourceCenter.talkBaseInfoTypes.groupChat)
    {
        //是本人发布的，那么就不处理
        
        if ([broadcasterID isEqualToString:_resourceCenter.currentUserID]) return;
        TextChatBoxContent* sample = [TextChatBoxContent new];
        TextChatBoxContent* textChat = (TextChatBoxContent*)[sample deserializeFromNSData:content];
        [textChat setOfflineMessageFlag:NO];
        [textChat setMessageChatTime:NSDate.date];
        if([_recentListViewControllerNotify.notifySupporter needTwinkle4Group:groupID])
            [_brige4ClientOutter onGroupChatMessageReceivedBy:broadcasterID inGroup:groupID content:textChat];
        else
        {
            [_recentListViewControllerNotify pushGroupMessageByBroadcast:broadcasterID inGroup:groupID broadcastType:broadcastType content:textChat];
        }
        return;
    }
    
    if(broadcastType == _resourceCenter.talkBaseInfoTypes.groupBan4AllUsers)
    {
        [_brige4ClientOutter onGroupBan4AllUsersReceived:tag inGroup:groupID];
        return;
    }
    
    if(broadcastType == _resourceCenter.talkBaseInfoTypes.someoneJoinGroup)
    {
        NSString* userID = [[NSString alloc]initWithData:content encoding:NSUTF8StringEncoding];
        [_resourceCenter.clientGlobalCache onSomeoneJoinGroup:groupID userID:userID];
        return;
    }
    
    if(broadcastType == _resourceCenter.talkBaseInfoTypes.someoneQuitGroup)
    {
        NSString* userID = [[NSString alloc]initWithData:content encoding:NSUTF8StringEncoding];
        [_resourceCenter.clientGlobalCache onSomeoneQuitGroup:groupID userID:userID];
        return;
    }
    
   
    if(broadcastType == _resourceCenter.talkBaseInfoTypes.groupDeleted)
    {
        NSString* operatorId = [[NSString alloc]initWithData:content encoding:NSUTF8StringEncoding];
        [_resourceCenter.clientGlobalCache removeGroupByID:groupID operator:operatorId];
        return;
    }
    
    if(broadcastType == _resourceCenter.talkBaseInfoTypes.groupInfoChanged)
    {
        ChangeGroupInfoContract* sample = [[ChangeGroupInfoContract alloc]init];
        ChangeGroupInfoContract* contract = (ChangeGroupInfoContract*)[sample deserializeFromNSData:content];
        
        id<IOrayGroup> group = [_resourceCenter.clientGlobalCache getGroupByID:groupID];
        if(group)
        {
            group.announce = contract.announce;
            group.name = contract.groupName;
            [_resourceCenter.clientGlobalCache onGroupInfoChanged:groupID byOperator:contract.operatorId];
        }
        
        return;
    }
    
    if(broadcastType == _resourceCenter.talkBaseInfoTypes.pulledIntoGroupNotify)
    {
        ManageGroupMembersNotifyContract* sample = [[ManageGroupMembersNotifyContract alloc]init];
        ManageGroupMembersNotifyContract* contract = (ManageGroupMembersNotifyContract*)[sample deserializeFromNSData:content];
        if([contract.operatorId isEqualToString:_resourceCenter.currentUserID]) return;
        
        [_resourceCenter.clientGlobalCache onUsersPulledIntoGroup:groupID operatorID:contract.operatorId guestsList:contract.guestList];
        return;
    }
    
    if(broadcastType == _resourceCenter.talkBaseInfoTypes.removedFromGroupNotify)
    {
        ManageGroupMembersNotifyContract* sample = [[ManageGroupMembersNotifyContract alloc]init];
        ManageGroupMembersNotifyContract* contract = (ManageGroupMembersNotifyContract*)[sample deserializeFromNSData:content];
        if([contract.operatorId isEqualToString:_resourceCenter.currentUserID]) return;
        [_resourceCenter.clientGlobalCache onUsersRemovedFromGroup:groupID operatorID:contract.operatorId guestsList:contract.guestList];
        return;
    }
}

-(void)relogonCompletedWithResponse:(LogonResponse *)logonResponse {
    [_brige4ClientOutter onRelogonCompletedWithResponse:logonResponse];
}

-(void)networkUnavailability {
    [_brige4ClientOutter onNetworkUnavailability];
}
-(void)beingPushedOut {
    [_brige4ClientOutter onBeingPushedOut];
}

-(void)socketDisconnected {
    [_brige4ClientOutter onSocketDisconnected];
}

-(void)connectionInterrupted:(NSError *)error {
    [_brige4ClientOutter onConnectionInterrupted];
}

-(void)connectionRebuildStart {
    [_brige4ClientOutter onConnectionRebuildStart];
}
/*
-(void)broadcastReceivedFromUser:(NSString *)broadcasterID withGroupID:(NSString *)groupID broadcastType:(NSInteger)broadcastType broadcastContent:(NSData *)content withTag:(NSString *)tag
{
    
}*/
@end
