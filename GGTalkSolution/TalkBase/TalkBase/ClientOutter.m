//
//  ClientOutter.m
//
//  Created by Ping Zhang on 22/05/2017.
//  Copyright © 2017 Ping Zhang. All rights reserved.
//

#import "ClientOutter.h"
#import <TalkBase/OrganizationManager.h>
#import <ESFramework_M/ESFramework_M.h>

#import <TalkBase/TalkBase-Swift.h>
#import <OMCSFramework/OMCSFramework.h>

@implementation ClientOutter
@synthesize delegates;

-(id)initWithEngine:(RapidPassiveEngine *)engine witchCache:(BaseGlobalCache *)cache recordPersister:(id<IChatRecordPersister>)persister infoType:(TalkBaseInfoTypes *)infoTypes talkHelper:(id<ITalkBaseHelper>)helper
{
    if(self = [super init])
    {
        _rapidEngine = engine;
        _clientGlobalCache = cache;
        _localChatRecordPersister = persister;
        _talkBaseHelper = helper;
        _talkBaseinfoTypes = infoTypes;
        delegates = [[NSMutableArray alloc]init];
    }
    
    return self;
}

-(void)onConnectionRebuildStart {
    if(delegates && self.delegates.count > 0) {
        for(NSObject<IClientOutterDelegate>* del in self.delegates) {
            
            if([del respondsToSelector:@selector(connectionRebuildStart)]) {
                dispatch_async(dispatch_get_global_queue(DISPATCH_QUEUE_PRIORITY_DEFAULT, 0), ^{
                    [del connectionRebuildStart];
                });
            }
        }
    }
}

-(void)onBeingPushedOut{
    if (delegates && self.delegates.count > 0) {
        for(NSObject<IClientOutterDelegate>* del in self.delegates) {
            if ([del respondsToSelector:@selector(beingPushedOut)]) {
                dispatch_async(dispatch_get_global_queue(0, 0), ^{
                    [del beingPushedOut];
                });
            }
        }
    }
}

-(void)onNetworkUnavailability {
    if(delegates && self.delegates.count > 0) {
        for(NSObject<IClientOutterDelegate>* del in self.delegates) {
            if([del respondsToSelector:@selector(networkUnavailability)]) {
                dispatch_async(dispatch_get_global_queue(DISPATCH_QUEUE_PRIORITY_DEFAULT, 0), ^{
                    [del networkUnavailability];
                });
            }
        }
    }
}
-(void)onSocketDisconnected{
    if(delegates && self.delegates.count > 0) {
        for(NSObject<IClientOutterDelegate>* del in self.delegates) {
            if([del respondsToSelector:@selector(socketDisconnected)]) {
                dispatch_async(dispatch_get_global_queue(DISPATCH_QUEUE_PRIORITY_DEFAULT, 0), ^{
                    [del socketDisconnected];
                });
            }
        }
    }
}

-(void)onConnectionInterrupted {
    if(delegates && self.delegates.count > 0) {
        for(NSObject<IClientOutterDelegate>* del in self.delegates) {
            if([del respondsToSelector:@selector(connectionInterrupted)]) {
                dispatch_async(dispatch_get_global_queue(DISPATCH_QUEUE_PRIORITY_DEFAULT, 0), ^{
                    [del connectionInterrupted];
                });
            }
        }
    }
}

-(void)onRelogonCompletedWithResponse:(LogonResponse *)response{
    if(delegates && self.delegates.count > 0) {
        for(NSObject<IClientOutterDelegate>* del in self.delegates) {
            if([del respondsToSelector:@selector(relogonCompletedWithResponse:)]) {
                dispatch_async(dispatch_get_global_queue(DISPATCH_QUEUE_PRIORITY_DEFAULT, 0), ^{
                    [del relogonCompletedWithResponse: response];
                });
            }
        }
    }
}

-(void)onSystemMessageInOrgReceivedBy:(NSString *)sourceUserID inOrg:(NSString *)orgID msgType:(int)sysMsgType content:(NSData *)content msgMode:(BOOL)useOfflineMessageMode onTime:(NSDate *)offlineMsgOccurTime
{
    if(delegates && self.delegates.count > 0)
    {
        for (NSObject<IClientOutterDelegate>* del in self.delegates) {
            if([del respondsToSelector:@selector(systemMessageInOrgReceived:toOrg:msgType:info:offlineMode:withDate:)])
            {
                dispatch_async(dispatch_get_global_queue(DISPATCH_QUEUE_PRIORITY_DEFAULT, 0), ^{
                    [del systemMessageInOrgReceived:sourceUserID toOrg:orgID msgType:sysMsgType info:content offlineMode:useOfflineMessageMode withDate:offlineMsgOccurTime];
                });
            }
        }
    }
}

-(void)onSystemMessageReceivedBy:(NSString *)sourceUserID inUnit:(NSString *)receiverUnitID msgType:(int)sysMsgType content:(NSData *)content msgMode:(BOOL)useOfflineMessageMode onTime:(NSDate *)offlineMsgOccurTime
{
    
    if(delegates && self.delegates.count > 0)
    {
        for (NSObject<IClientOutterDelegate>* del in self.delegates) {
            if([del respondsToSelector:@selector(systemMessageReceived:toReceiver:msgType:info:offlineMode:withDate:)])
            {
                dispatch_async(dispatch_get_global_queue(DISPATCH_QUEUE_PRIORITY_DEFAULT, 0), ^{
                    [del systemMessageReceived:sourceUserID toReceiver:receiverUnitID msgType:sysMsgType info:content offlineMode:useOfflineMessageMode withDate:offlineMsgOccurTime];
                });
            }
        }
    }
   
}

-(void)onInptingNotifyReceivedBy:(NSString *)sourceUserID
{
    if(self.delegates && self.delegates.count > 0)
    {
        for (NSObject<IClientOutterDelegate>* del in self.delegates) {
            if([del respondsToSelector:@selector(inputingNofifyReceived:)])
            {
                dispatch_async(dispatch_get_global_queue(DISPATCH_QUEUE_PRIORITY_DEFAULT, 0), ^{
                    [del inputingNofifyReceived:sourceUserID];
                });
            }
        }
    }
  
}

-(void)removeBanUserInGroup:(NSString *)groupId dest:(NSString *)destUserId
{
    RemoveGroupBan4UserContract *contract = [[RemoveGroupBan4UserContract alloc]initWithUserId:destUserId inGroup:groupId];
    [_rapidEngine sendMessageToUser:nil informationType:_talkBaseinfoTypes.removeBanUserInGroup sendingMsg:[contract serialize] tagFlag:nil toOtherClientOfMine:YES withMsgIndex:nil];
}
-(void)setAllUserBanInGroup:(NSString *)groupId
{
    [_rapidEngine sendMessageToUser:nil informationType:_talkBaseinfoTypes.groupBan4AllUsers sendingMsg:[groupId dataUsingEncoding:NSUTF8StringEncoding] tagFlag:nil toOtherClientOfMine:YES withMsgIndex:nil];
}
-(void)setGroupBan4UserInGroup:(NSString *)groupId dest:(NSString *)destUserId comment:(NSString *)comment banTime:(double)minutes
{
    if(minutes <= 0) return;
    
    GroupBan4UserContract* contract = [[GroupBan4UserContract alloc]initWithGroup:groupId operator:_clientGlobalCache.currentUser.ID toUser:destUserId comment:comment banTime:minutes];
    [_rapidEngine sendMessageToUser:nil informationType:_talkBaseinfoTypes.ban4UserInGroup sendingMsg:[contract serialize] tagFlag:nil toOtherClientOfMine:YES withMsgIndex:nil];
}
-(void)onVibrationReceivedBy:(NSString *)sourceUserID
{
    if(self.delegates && self.delegates.count > 0)
    {
        for (NSObject<IClientOutterDelegate>* del in self.delegates) {
            if([del respondsToSelector:@selector(vibrationReceived:)])
            {
                dispatch_async(dispatch_get_global_queue(DISPATCH_QUEUE_PRIORITY_DEFAULT, 0), ^{
                    [del vibrationReceived:sourceUserID];
                });
            }
        }
    }
    
}

-(void)checkBan4CurrentUserInGroup:(NSString *)groupId
{
    [_rapidEngine sendMessageToUser:nil informationType:_talkBaseinfoTypes.checkBanInGroup4CurrentUser sendingMsg:[groupId dataUsingEncoding:NSUTF8StringEncoding] tagFlag:nil toOtherClientOfMine:NO withMsgIndex:nil];
}
-(void)requestAddGroup:(NSString *)groupId comment:(NSString *)comment
{
    RequestAddGroupContract* contract = [[RequestAddGroupContract alloc]initWithRequester:_clientGlobalCache.currentUser.ID group:groupId comment:comment];
    [_rapidEngine sendMessageToUser:nil informationType:_talkBaseinfoTypes.requestAddGroup sendingMsg:[contract serialize] tagFlag:nil toOtherClientOfMine:YES withMsgIndex:nil];
}
-(void)getAddGroupPage
{
    GetAddGroupPageContract* contract = [[GetAddGroupPageContract alloc]initWithUserId:_clientGlobalCache.currentUser.ID pageIndex:0 pageSize:1000];
    [_rapidEngine sendMessageToUser:nil informationType:_talkBaseinfoTypes.getAddGroupPage sendingMsg:[contract serialize] tagFlag:nil toOtherClientOfMine:NO withMsgIndex:nil];
}
-(void)handleAddGroupRequestFromRequesterId:(NSString *)requesterId group:(NSString *)groupId agreeFlag:(BOOL)agreeFlag
{
    HandleAddGroupRequestContract* contract = [[HandleAddGroupRequestContract alloc]initWithRequesterId:requesterId group:groupId agree:agreeFlag];
    [_rapidEngine sendMessageToUser:nil informationType:_talkBaseinfoTypes.handleAddGroupRequest sendingMsg:[contract serialize] tagFlag:requesterId toOtherClientOfMine:YES withMsgIndex:nil];
    if(agreeFlag)
    {
        id<IOrayGroup> group = [_clientGlobalCache getGroupByID:groupId];
        NSMutableArray<NSString*>* memberIds = [NSMutableArray new];
        [memberIds addObjectsFromArray:group.memberList];
        [group changeMember:memberIds];
    }
}

-(void)handleAddFriendRequestFromRequestId:(NSString *)requestId accepterId:(NSString *)accepterId accepterCatalogName:(NSString *)accepterCatalogName requesterCatalogName:(NSString*)requesterCatalogName agreeFlag:(BOOL)agreeFlag
{
    HandleAddFriendRequestContract* contract = [[HandleAddFriendRequestContract alloc]initFromRequestId:requestId withAccepterId:accepterId accepterCatalogName:accepterCatalogName requesterCatalogName:requesterCatalogName agreeFlag:agreeFlag];
    
    [_rapidEngine sendMessageToUser:nil informationType:_talkBaseinfoTypes.handleAddFriendRequest sendingMsg:[contract serialize] tagFlag:requestId toOtherClientOfMine:YES withMsgIndex:nil];
    if(agreeFlag)
    {
        id<IOrayUser> friend = [_clientGlobalCache getUserByID:requestId];
        [_clientGlobalCache.currentUser addFriendWithFriendId:friend.ID to:accepterCatalogName];
        [_clientGlobalCache addFriend:friend];
    }
}
/*
-(void)onFriendAddedBy:(NSString *)sourceUserID
{
    if(self.delegates && self.delegates.count > 0)
    {
        for (id<IClientOutterDelegate> del in self.delegates) {
            if([del respondsToSelector:@selector(friendAdded:)])
            {
                dispatch_async(dispatch_get_global_queue(DISPATCH_QUEUE_PRIORITY_DEFAULT, 0), ^{
                    [del friendAdded:sourceUserID];
                });
            }
        }
    }
  
}*/
-(void)onRemoveGroupBan4UserInGroupReceived:(NSString*)groupId
{
    if(self.delegates && self.delegates.count > 0)
    {
        for(NSObject<IClientOutterDelegate>* del in self.delegates)
        {
            if([del respondsToSelector:@selector(removeBan4UserInGroup:)])
            {
                dispatch_async(dispatch_get_global_queue(0, 0), ^{
                    [del removeBan4UserInGroup:groupId];
                });
            }
        }
    }
}
-(void)onRemoveGroupBanReceived:(NSString *)groupId
{
    if(self.delegates && self.delegates.count > 0)
    {
        for (NSObject<IClientOutterDelegate>* del in self.delegates) {
            if ([del respondsToSelector:@selector(removeBan4AllUsersInGroup:)])
            dispatch_async(dispatch_get_global_queue(0, 0), ^{
                [del removeBan4AllUsersInGroup:groupId];
            });
        }
    }
}
-(BOOL)checkGroupBanStatusInGroup:(NSString *)groupId
{
    BOOL returnValue = NO;
    NSData* data = [_rapidEngine.customizeOutter queryWithInformationType:_talkBaseinfoTypes.checkGroupBan withInfo:[groupId dataUsingEncoding:NSUTF8StringEncoding] error:nil];
    if (data) {
        [data getBytes:&returnValue range:NSMakeRange(0, sizeof(returnValue))];
    }
    
    return returnValue;
}
-(void)onGroupBan4AllUsersReceived:(NSString *)tag inGroup:(NSString *)groupId
{
    if(self.delegates && self.delegates.count > 0)
    {
        for (id<IClientOutterDelegate> del in self.delegates) {
            dispatch_async(dispatch_get_global_queue(0, 0), ^{
                [del groupBan4AllUsersInGroup:groupId comment:tag];
            });
        }
    }
}

-(void)onGroupBan4UserReceivedWithOperator:(NSString *)operatorId group:(NSString *)groupId banTime:(double)minutes comment:(NSString *)comment
{
    if(self.delegates && self.delegates.count > 0)
    {
        for (NSObject<IClientOutterDelegate>* del in self.delegates) {
            if([del respondsToSelector:@selector(ban4UserInGroup:operator:banTime:comment:)])
            {
                dispatch_async(dispatch_get_global_queue(0, 0), ^{
                    [del ban4UserInGroup:groupId operator:operatorId banTime:minutes comment:comment];
                });
            }
        }
    }
}
-(void)onOrgChatMessageReceivedBy:(NSString *)broadcasterID inOrg:(NSString *)orgID content:(ChatBoxContent *)content onTime:(NSDate *)offlineMsgOccurTime
{
    [self asyncSaveChatMessageRecordFromSource:broadcasterID toUnitId:orgID chatContent:content unitType:OrayUnitTypeOrg];
    
    if(self.delegates && self.delegates.count > 0)
    {
        for (NSObject<IClientOutterDelegate>* del in self.delegates) {
            if([del respondsToSelector:@selector(onOrgChatMessageReceivedBy:inOrg:content:onTime:)])
            {
                dispatch_async(dispatch_get_global_queue(DISPATCH_QUEUE_PRIORITY_DEFAULT, 0), ^{
                    [del orgChatMessageReceived:broadcasterID withOrg:orgID withContent:content withDate:offlineMsgOccurTime];
                });
            }
        }
    }
   
    [self setLastWordsRecordToUnitBySpeakUserId:broadcasterID toAudience:orgID chatContent:content chatType:content.chatboxContentType unitType:OrayUnitTypeOrg triggerRecentUI:YES];
}

-(void)onChatMessageReceivedBy:(NSString*)sourceUserId chatContext:(ChatBoxContent*)chatContext
{
    [self asyncSaveChatMessageRecordFromSource:sourceUserId toUnitId:_clientGlobalCache.currentUser.ID chatContent:chatContext unitType:OrayUnitTypeUser];
    
    if(self.delegates && self.delegates.count > 0)
    {
        dispatch_async(dispatch_get_global_queue(DISPATCH_QUEUE_PRIORITY_DEFAULT, 0), ^
        {
            for (NSObject<IClientOutterDelegate>* del in self.delegates)
            {
                //这里的事件是给chatPannel append message使用
                if([del respondsToSelector:@selector(friendChateMessageReceived:withContent:)])
                {
                    [del friendChateMessageReceived:sourceUserId withContent:chatContext];
                }
            }
            //这里需要反向更新listview么？如果需要，则需要反向更新listview
            [self setLastWordsRecordToUnitBySpeakUserId:sourceUserId toAudience:self->_clientGlobalCache.currentUser.ID chatContent:chatContext chatType:chatContext.chatboxContentType unitType:OrayUnitTypeUser triggerRecentUI:YES];
        });
    }
}

-(void)onGroupChatMessageReceivedBy:(NSString *)broadcasterID inGroup:(NSString *)groupID content:(ChatBoxContent *)content
{
    [self asyncSaveChatMessageRecordFromSource:broadcasterID toUnitId:groupID chatContent:content unitType:OrayUnitTypeGroup];
    if(self.delegates && self.delegates.count > 0)
    {
        dispatch_async(dispatch_get_global_queue(DISPATCH_QUEUE_PRIORITY_DEFAULT, 0), ^{
                for (NSObject<IClientOutterDelegate>* del in self.delegates) {
                    if([del respondsToSelector:@selector(groupChatMessageReceived:withGroupID:withContent:)])
                    {
                        
                            [del groupChatMessageReceived:broadcasterID withGroupID:groupID withContent:content];
                        
                    }
                }
        });
    }
    
    [self setLastWordsRecordToUnitBySpeakUserId:broadcasterID toAudience:groupID chatContent:content chatType:content.chatboxContentType unitType:OrayUnitTypeGroup triggerRecentUI:YES];
    
}

-(void)onSendingFileTransferStarting:(NSString *)speakerId audienceId:(NSString*)audienceId project:(TransferingProject*)project
{
    [_localChatRecordPersister updateFileChatMessageRecord:project status:FileTransferStatusStartingSend unitType:OrayUnitTypeUser audienceId:audienceId speakerId:speakerId block:^(FileChatBoxContent* fileChatBox){
        if(self.delegates && self.delegates.count > 0)
        {
            dispatch_async(dispatch_get_global_queue(DISPATCH_QUEUE_PRIORITY_HIGH, 0), ^{
                for(NSObject<IClientOutterDelegate>* del in self.delegates)
                {
                    if([del respondsToSelector:@selector(fileSendTransStartFromProject:)])
                    {
                        [del fileSendTransStartFromProject:project];
                    }
                }
            });
        }
        if(fileChatBox)
        {
            [self setLastWordsRecordToUnitBySpeakUserId:speakerId toAudience:audienceId chatContent:fileChatBox chatType:fileChatBox.chatboxContentType unitType:OrayUnitTypeUser triggerRecentUI:YES];
        }
    }];
}

-(void)onAcceptFileTransferStarting:(NSString*)speakerId audienceId:(NSString *)audienceId project:(TransferingProject *)project
{
    [_localChatRecordPersister updateFileChatMessageRecord:project status:FileTransferStatusStartingAccept unitType:OrayUnitTypeUser audienceId:audienceId speakerId:speakerId block:^(FileChatBoxContent* fileChatBox){
        if(self.delegates && self.delegates.count > 0)
        {
            dispatch_async(dispatch_get_global_queue(DISPATCH_QUEUE_PRIORITY_HIGH, 0), ^{
                for(NSObject<IClientOutterDelegate>* del in self.delegates)
                {
                    if([del respondsToSelector:@selector(fileAcceptTransStartFromProject:)])
                    {
                        [del fileAcceptTransStartFromProject:project];
                    }
                }
            });
        }
        if(fileChatBox)
        {
            [self setLastWordsRecordToUnitBySpeakUserId:speakerId toAudience:_clientGlobalCache.currentUser.ID chatContent:fileChatBox chatType:fileChatBox.chatboxContentType unitType:OrayUnitTypeUser triggerRecentUI:YES];
        }
    }];
}
-(void)onSendFileTransferCompleted:(NSString*)speakerId audienceId:(NSString *)audienceId project:(TransferingProject *)project
{
     [_localChatRecordPersister updateFileChatMessageRecord:project status:FileTransferStatusCompletedSend unitType:OrayUnitTypeUser audienceId:speakerId speakerId:audienceId block:^(FileChatBoxContent *fileChatBox){
     
         if(self.delegates && self.delegates.count > 0)
         {
             dispatch_sync(dispatch_get_global_queue(DISPATCH_QUEUE_PRIORITY_HIGH, 0), ^{
                 for(NSObject<IClientOutterDelegate>* del in self.delegates)
                 {
                     if([del respondsToSelector:@selector(fileSendTransCompletedFromProject:)])
                     {
                         [del fileSendTransCompletedFromProject:project];
                     }
                 }
             });
         }
         if(fileChatBox)
         {
             [self setLastWordsRecordToUnitBySpeakUserId:speakerId toAudience:audienceId chatContent:fileChatBox chatType:fileChatBox.chatboxContentType unitType:OrayUnitTypeUser triggerRecentUI:YES];
         }
     }];
}
-(void)onAcceptFileTransferCompleted:(NSString *)speakerId audienceId:(NSString *)audienceId project:(TransferingProject *)project
{
    [_localChatRecordPersister updateFileChatMessageRecord:project status:FileTransferStatusCompletedAccept unitType:OrayUnitTypeUser audienceId:audienceId speakerId:speakerId block:^(FileChatBoxContent* fileChatBox){
        if(self.delegates && self.delegates.count > 0)
        {
            dispatch_async(dispatch_get_global_queue(DISPATCH_QUEUE_PRIORITY_HIGH, 0), ^{
                for(NSObject<IClientOutterDelegate>* del in self.delegates)
                {
                    if([del respondsToSelector:@selector(fileAcceptTransCompletedFromProject:)])
                    {
                        [del fileAcceptTransCompletedFromProject:project];
                    }
                }
            });
        }
        if(fileChatBox)
        {
            [self setLastWordsRecordToUnitBySpeakUserId:speakerId toAudience:audienceId chatContent:fileChatBox chatType:fileChatBox.chatboxContentType unitType:OrayUnitTypeUser triggerRecentUI:YES];
        }
    }];
   
}

-(void)onFileDistrupptedOnSendToUser:(NSString *)speakerId audienceId:(NSString *)audienceId project:(TransferingProject *)project distrupptedType:(FileTransDisrupttedType)type
{
    [_localChatRecordPersister updateFileChatMessageRecord:project status:FileTransferStatusFailedSend unitType:OrayUnitTypeUser audienceId:audienceId speakerId:speakerId block:^(FileChatBoxContent* fileChatBox){
        fileChatBox.fileInfo.disrupptedType = type;
        if(self.delegates && self.delegates.count > 0)
        {
            dispatch_async(dispatch_get_global_queue(DISPATCH_QUEUE_PRIORITY_HIGH, 0), ^{
                for(NSObject<IClientOutterDelegate>* del in self.delegates)
                {
                    if([del respondsToSelector:@selector(fileTransDistrupptedOnSendFromPrj:type:)])
                    {
                        [del fileTransDistrupptedOnSendFromPrj:project type:type];
                    }
                }
            });
        }
        if(fileChatBox)
        {
            [self setLastWordsRecordToUnitBySpeakUserId:speakerId toAudience:audienceId chatContent:fileChatBox chatType:fileChatBox.chatboxContentType unitType:OrayUnitTypeUser triggerRecentUI:YES];
        }
    }];
}

-(void)onFileDistrupptedOnAcceptFromUser:(NSString*)speakerId audienceId:(NSString *)audienceId project:(TransferingProject *)project distrupptedType:(FileTransDisrupttedType)type
{
    [_localChatRecordPersister updateFileChatMessageRecord:project status:FileTransferStatusFailedAccept unitType:OrayUnitTypeUser audienceId:audienceId speakerId:speakerId block:^(FileChatBoxContent* fileChatBox){
        fileChatBox.fileInfo.disrupptedType = type;
        
        if(self.delegates && self.delegates.count > 0)
        {
            dispatch_async(dispatch_get_global_queue(DISPATCH_QUEUE_PRIORITY_HIGH, 0), ^{
                for(NSObject<IClientOutterDelegate>* del in self.delegates)
                {
                    if([del respondsToSelector:@selector(fileTransDistrupptedOnAcceptFromPrj:type:)])
                    {
                        [del fileTransDistrupptedOnAcceptFromPrj:project type:type];
                    }
                }
            });
        }
        if(fileChatBox)
        {
            [self setLastWordsRecordToUnitBySpeakUserId:speakerId toAudience:audienceId chatContent:fileChatBox chatType:fileChatBox.chatboxContentType unitType:OrayUnitTypeUser triggerRecentUI:YES];
        }
    }];
   
}

-(void)onRecieveAudioMessageFromUser:(NSString *)senderUserId clientType:(ClientTypeEnum)ctype auidoContent:(AudioChatBoxContent *)data echoFlag:(BOOL)isEcho
{
    [self asyncSaveChatMessageRecordFromSource:senderUserId toUnitId:_clientGlobalCache.currentUser.ID chatContent:data unitType:OrayUnitTypeUser];
    
    if(self.delegates && self.delegates.count > 0)
    {
        dispatch_async(dispatch_get_global_queue(DISPATCH_QUEUE_PRIORITY_HIGH, 0), ^{
            for(NSObject<IClientOutterDelegate>* del in self.delegates)
            {
                if([del respondsToSelector:@selector(audioMessageRecievedFromUser:clientType:echoFlag:audioContent:)])
                {
                    [del audioMessageRecievedFromUser:senderUserId clientType:ctype echoFlag:isEcho audioContent:data];
                }
            }
            [self setLastWordsRecordToUnitBySpeakUserId:senderUserId toAudience:_clientGlobalCache.currentUser.ID chatContent:data chatType:data.chatboxContentType unitType:OrayUnitTypeUser triggerRecentUI:YES];
        });
    }
}

-(void)onSendingFileRequestReceivedFromUser:(NSString*)senderUserId clientType:(ClientTypeEnum)ctype fileContent:(FileChatBoxContent*)data echoFlag:(BOOL)isEcho
{
    [self asyncSaveChatMessageRecordFromSource:senderUserId toUnitId:_clientGlobalCache.currentUser.ID chatContent:data unitType:OrayUnitTypeUser];
  
    if(self.delegates && self.delegates.count > 0) {
    
        dispatch_async(dispatch_get_global_queue(DISPATCH_QUEUE_PRIORITY_HIGH, 0), ^{
            for(NSObject<IClientOutterDelegate>* del in self.delegates) {
                if([del respondsToSelector:@selector(sendingFileRequestReceivedFromUser:clientType:echoFlag:fileInfo:)]) {
                        [del sendingFileRequestReceivedFromUser:senderUserId clientType:ctype echoFlag:isEcho fileInfo:data];
                }
            }
            [self setLastWordsRecordToUnitBySpeakUserId:senderUserId toAudience:_clientGlobalCache.currentUser.ID chatContent:data chatType:data.chatboxContentType unitType:OrayUnitTypeUser triggerRecentUI:YES];
        });
    }
}


-(void)onChatMessageEchoReceivedFromClientType:(ClientTypeEnum)cType sourceUserId:(NSString *)sourceUserId content:(ChatBoxContent *)content
{
    [self asyncSaveChatMessageRecordFromSource:sourceUserId toUnitId:_clientGlobalCache.currentUser.ID chatContent:content unitType:OrayUnitTypeUser];
    
    if(self.delegates && self.delegates.count > 0) {
        dispatch_async(dispatch_get_global_queue(DISPATCH_QUEUE_PRIORITY_DEFAULT, 0), ^{
            for( NSObject<IClientOutterDelegate>* del in self.delegates)
            {
                if([del respondsToSelector:@selector(echoChatMessageReceivedFromClientType:sourceUserId:content:)])
                {
                    [del echoChatMessageReceivedFromClientType:cType sourceUserId:sourceUserId content:content];
                }
            }
            
            [self setLastWordsRecordToUnitBySpeakUserId:sourceUserId toAudience:_clientGlobalCache.currentUser.ID chatContent:content chatType:content.chatboxContentType unitType:OrayUnitTypeUser triggerRecentUI:YES];
        });
    }
    
}

-(void)setLastWordsRecordToUnitBySpeakUserId:(NSString*)speakerUserId toAudience:(NSString*)audienceId chatContent:(ChatBoxContent*)content chatType:(ChatMessageType)chatType unitType:(OrayUnitType)unitType triggerRecentUI:(BOOL)triggerFlag {
    
    if (unitType == OrayUnitTypeUser) {
        LastWordsRecord *lastWordsRecord = [[LastWordsRecord alloc]initWithSpeaker:speakerUserId withAudience:audienceId unitType:unitType withChat: content == nil ? nil : [content serialize] chatType:content.chatboxContentType];
        __block id<IOrayUser> spker = nil;
        __block id<IOrayUnit> audience = nil;
        [_clientGlobalCache getSpeakerOut:&spker withAudienceOut:&audience fromSpeakerId:speakerUserId fromAudienceId:audienceId userFlag:YES];
        audience.lastWordsRecord = lastWordsRecord;
        if(self.delegates && self.delegates.count > 0 && triggerFlag)
        { 
            for (NSObject<IClientOutterDelegate>* del in self.delegates) {
                if([del respondsToSelector:@selector(lastWordsChangedWithSpeaker:audience:lastWordsChanged:)])
                {
                    dispatch_async(dispatch_get_global_queue(DISPATCH_QUEUE_PRIORITY_DEFAULT, 0), ^(){
                        [del lastWordsChangedWithSpeaker:spker audience:audience lastWordsChanged:lastWordsRecord];
                    });
                }
            }
        }
    }
    else if (unitType == OrayUnitTypeGroup || unitType == OrayUnitTypeOrg) {
        LastWordsRecord* lastWordsRecord = [[LastWordsRecord alloc]initWithSpeaker:speakerUserId withAudience:audienceId unitType:unitType  withChat:[content serialize] chatType:content.chatboxContentType];
        __block id<IOrayUser> spker = nil;
        __block id<IOrayUnit> audience = nil;
        [_clientGlobalCache getSpeakerOut:&spker withAudienceOut:&audience fromSpeakerId:speakerUserId fromAudienceId:audienceId userFlag:NO];
        audience.lastWordsRecord = lastWordsRecord;
        if(self.delegates && self.delegates.count > 0)
        {
            for (NSObject<IClientOutterDelegate>* del in self.delegates) {
                if([del respondsToSelector:@selector(lastWordsChangedWithSpeaker:audience:lastWordsChanged:)])
                {
                    dispatch_async(dispatch_get_global_queue(DISPATCH_QUEUE_PRIORITY_DEFAULT, 0), ^(){
                        [del lastWordsChangedWithSpeaker:spker audience:audience lastWordsChanged:lastWordsRecord];
                    });
                }
            }
        }
    }
}



-(void)onEchoMessageReceivedFromClientType:(ClientTypeEnum)cType sourceUser:(NSString *)sourceUserId meidaType:(CommunicateMediaType)mediaType communicateType:(CommunicateType)communicateType tag:(NSString *)tag
{
    if(self.delegates && self.delegates.count > 0)
    {
        for(NSObject<IClientOutterDelegate>* del in self.delegates)
        {
            if([del respondsToSelector:@selector(echoMessageReceivedFromClientType:sourceUserId:meidaType:communicateType:tag:)])
            {
                dispatch_async(dispatch_get_global_queue(DISPATCH_QUEUE_PRIORITY_DEFAULT, 0), ^{
                    [del echoMessageReceivedFromClientType:cType sourceUserId:sourceUserId meidaType:mediaType communicateType:communicateType tag:tag];
                });
            }
        }
    }
}



-(void)onMediaCommunicateReceivedBy:(NSString *)sourceUserID meidaType:(CommunicateMediaType)mediaType communicateType:(CommunicateType)communicateType tag:(NSString *)tag handleOnDeviceType:(ClientTypeEnum)ctype
{
    if(self.delegates && self.delegates.count > 0)
    {
        for (NSObject<IClientOutterDelegate>* del in self.delegates) {
            if([del respondsToSelector:@selector(mediaCommunicateReceived:mediaType:communicateType:tag:handleOnDeviceType:)])
            {
                dispatch_async(dispatch_get_global_queue(DISPATCH_QUEUE_PRIORITY_DEFAULT, 0), ^{
                    [del mediaCommunicateReceived:sourceUserID mediaType:mediaType communicateType:communicateType tag:tag handleOnDeviceType:ctype];
                });
            }
        }
    }

}

-(void)onOfflineFileResultReceivedBy:(NSString *)sourceUserID fileName:(NSString *)fileName accept:(BOOL)accept
{
    if(self.delegates && self.delegates.count > 0)
    {
        for (NSObject<IClientOutterDelegate> *del in self.delegates) {
            if([del respondsToSelector:@selector(offlineFileResultReceived:fileName:acceptIndicator:)])
            {
                dispatch_async(dispatch_get_global_queue(DISPATCH_QUEUE_PRIORITY_DEFAULT, 0), ^{
                    [del offlineFileResultReceived:sourceUserID fileName:fileName acceptIndicator:accept];
                });
            }
        }
    }
    
}

-(FileChatBoxContent*)forwardFileToOfflineUser:(NSString *)destUserId fileInfoModel:(UIFileTransferRecordModel *)fileModel
{
    NSString* prjId = nil;
    SendingFileParas* params = [[SendingFileParas alloc]initWithPackageSize:2048 withSendSpans:0];
    [_rapidEngine.fileOutter beginSendFileToUser:nil filePath:fileModel.savedPath withComments:[Comment4OfflineFile buildCommentBySenderId:_clientGlobalCache.currentUser.ID] witParameters:params withProjectID:&prjId];
    FileChatBoxContent* chatbox = [[FileChatBoxContent alloc]init];
    chatbox.fileInfo = [[FileModelEntity alloc]init];
    chatbox.fileInfo.projectId = prjId;
    chatbox.fileInfo.fileName = fileModel.fileName;
    chatbox.fileInfo.fileSize = fileModel.fileTotalSize;
    chatbox.fileInfo.fileTransferStatus = FileTransferStatusNotStartingSend;
    chatbox.fileInfo.savedPath = fileModel.savedPath;
    
    [chatbox setOfflineMessageFlag:NO];
    [chatbox setMessageChatTime:NSDate.date];
   
    [self asyncSaveChatMessageRecordFromSource:_clientGlobalCache.currentUser.ID toUnitId:destUserId chatContent:chatbox unitType:OrayUnitTypeUser];
    
    [self setLastWordsRecordToUnitBySpeakUserId:_rapidEngine.currentUserID toAudience:destUserId chatContent:chatbox chatType:chatbox.chatboxContentType unitType:OrayUnitTypeUser triggerRecentUI:YES];
    return chatbox;
}

-(FileChatBoxContent*)forwardFileToOnlineUser:(NSString *)destUserId fileInfoModel:(UIFileTransferRecordModel *)fileModel
{
    NSString* prjId = nil;
    NSLog(@"save path on engine: %@", fileModel.savedPath);
    [_rapidEngine.fileOutter beginSendFileToUser:destUserId filePath:fileModel.savedPath withComments:nil withProjectID:&prjId];
    
    FileChatBoxContent* chatbox = [[FileChatBoxContent alloc]init];
    chatbox.fileInfo = [[FileModelEntity alloc]init];
    chatbox.fileInfo.projectId = prjId;
    chatbox.fileInfo.fileName = fileModel.fileName;
    chatbox.fileInfo.fileSize = fileModel.fileTotalSize;
    chatbox.fileInfo.fileTransferStatus = FileTransferStatusNotStartingSend;
    chatbox.fileInfo.savedPath = fileModel.savedPath;
    [chatbox setOfflineMessageFlag:NO];
    [chatbox setMessageChatTime:NSDate.date];
    [self asyncSaveChatMessageRecordFromSource:_clientGlobalCache.currentUser.ID toUnitId:destUserId chatContent:chatbox unitType:OrayUnitTypeUser];
    [self setLastWordsRecordToUnitBySpeakUserId:_clientGlobalCache.currentUser.ID toAudience:destUserId chatContent:chatbox chatType:chatbox.chatboxContentType unitType:OrayUnitTypeUser triggerRecentUI:YES];
    return chatbox;
    
}
-(void)sendAcceptFileRequestToUser:(NSString*)projectId fileName:(NSString*)fileName
{
    NSString*documentPath  = NSSearchPathForDirectoriesInDomains ( NSDocumentDirectory , NSUserDomainMask , YES ).firstObject;
    NSString *filePath = [NSString stringWithFormat:@"%@/%@", documentPath, fileName];
    [_rapidEngine.fileOutter beginReceiveFile:projectId savedPath:filePath resumeIndicator:YES];
}

-(void)asyncSaveChatMessageRecordFromSource: (NSString*)spkerId toUnitId:(NSString*)unitId chatContent:(ChatBoxContent*)content unitType:(OrayUnitType)unitType{
    dispatch_async(dispatch_get_global_queue(0, 0), ^{
        
        ChatMessageRecord* record = [[ChatMessageRecord alloc]initFromSpeaker:spkerId toAudience:unitId unitType:unitType content:content.contentData messageType:content.chatboxContentType occurTime:[content getMessageChatTime]];
        if ([content isKindOfClass:[SnapChatMessageBoxContent class]]) {
            record.messageId = ((SnapChatMessageBoxContent*)content).id;
        }
        [_localChatRecordPersister insertChatMessageRecord:record];
        
    });
}

-(void)sendAudioMessageToUnit:(NSString*)targetUnitId audioMessage:(AudioMessage*)audioMessage unitType:(OrayUnitType)unitType
{
    if(!audioMessage) return;
    NSData* data = [audioMessage serialize];
    [_rapidEngine sendMessageToUser:targetUnitId informationType:_talkBaseinfoTypes.audioMessage sendingMsg:data tagFlag:nil toOtherClientOfMine:NO withMsgIndex:nil];
    AudioChatBoxContent* chatBoxContent = [[AudioChatBoxContent alloc]init];
    chatBoxContent.audioMessage = audioMessage;
    [chatBoxContent setOfflineMessageFlag:NO];
    [chatBoxContent setMessageChatTime:NSDate.date];
    [self asyncSaveChatMessageRecordFromSource:_clientGlobalCache.currentUser.ID toUnitId:targetUnitId chatContent:chatBoxContent unitType:unitType];
    [self setLastWordsRecordToUnitBySpeakUserId:_clientGlobalCache.currentUser.ID toAudience:targetUnitId chatContent:chatBoxContent chatType:chatBoxContent.chatboxContentType unitType:unitType triggerRecentUI:YES];
}

-(void)sendChatMessageToUser:(NSString *)destUserID content:(ChatBoxContent *)msg callback:(ResultHandler)__attribute__((noescape))  handler
{
    [_rapidEngine sendMessageToUser:nil informationType:msg.chatboxContentType == ChatMessageTypeText ? _talkBaseinfoTypes.chat : _talkBaseinfoTypes.snapchat sendingMsg:[msg serialize] tagFlag:destUserID toOtherClientOfMine:YES fragmentSize:2048 withMsgIndex:nil handler:handler handlerTag:nil];
    [msg setOfflineMessageFlag:NO];
    [msg setMessageChatTime:NSDate.date];
    [self asyncSaveChatMessageRecordFromSource:_clientGlobalCache.currentUser.ID toUnitId:destUserID chatContent:msg unitType:OrayUnitTypeUser];
    [self setLastWordsRecordToUnitBySpeakUserId:_clientGlobalCache.currentUser.ID toAudience:destUserID chatContent:msg chatType:msg.chatboxContentType unitType:OrayUnitTypeUser triggerRecentUI:YES];
}



-(void)sendGroupChatMessageToGroup:(NSString *)groupID content:(ChatBoxContent *)msg atMemberIds:(NSString *)memberIds callback:(ResultHandler)__attribute__((noescape))   handler
{
    [_rapidEngine.contactsOutter broadcastBlobToGroup:groupID broadcastType:_talkBaseinfoTypes.groupChat blobData:[msg serialize] witTag:memberIds fragmentSize:2048 resultHandler:handler handlerTag:nil withMsgIndex:nil];
    [msg setOfflineMessageFlag:NO];
    [msg setMessageChatTime:NSDate.date];
    [self asyncSaveChatMessageRecordFromSource:_clientGlobalCache.currentUser.ID toUnitId:groupID chatContent:msg unitType:OrayUnitTypeGroup];
    
    [self setLastWordsRecordToUnitBySpeakUserId:_clientGlobalCache.currentUser.ID toAudience:groupID chatContent:msg chatType:msg.chatboxContentType unitType:OrayUnitTypeGroup triggerRecentUI:YES];
}

-(void)sendOrgChatMessageToOrg:(NSString *)orgID content:(ChatBoxContent *)msg callback:(ResultHandler) __attribute__((noescape))  handler
{
    [_rapidEngine sendMessageToUser:nil informationType:_talkBaseinfoTypes.orgChat sendingMsg:[msg serialize] tagFlag:orgID toOtherClientOfMine:YES fragmentSize:2048 withMsgIndex:nil handler:handler handlerTag:nil];
    [msg setOfflineMessageFlag:NO];
    [msg setMessageChatTime:NSDate.date];
   
    [self asyncSaveChatMessageRecordFromSource:_clientGlobalCache.currentUser.ID toUnitId:orgID chatContent:msg unitType:OrayUnitTypeOrg];
    
    [self setLastWordsRecordToUnitBySpeakUserId:_clientGlobalCache.currentUser.ID toAudience:orgID chatContent:msg
                                        chatType:msg.chatboxContentType unitType:OrayUnitTypeOrg triggerRecentUI:YES];
}

-(void)sendVibrationToUser:(NSString *)destUserID
{
    [_rapidEngine.customizeOutter sendToUser:destUserID withInformationType:_talkBaseinfoTypes.vibration withInfo:nil error:nil];
}

-(void)removeGroupBan:(NSString *)groupId
{
    [_rapidEngine sendMessageToUser:nil informationType:_talkBaseinfoTypes.removeGroupBan sendingMsg:[groupId dataUsingEncoding:NSUTF8StringEncoding] tagFlag:nil toOtherClientOfMine:YES withMsgIndex:nil];
}
-(void)sendInputingNotifyToUser:(NSString *)destUserID
{
    [_rapidEngine.customizeOutter sendToUser:destUserID withInformationType:_talkBaseinfoTypes.inputingNotify withInfo:nil withPostIndicator:YES withActionIndicator:Discard error:nil];
}

-(AddFriendResult)addFriend:(NSString *)friendID withCatlog:(NSString *)catalogName
{
    AddFriendContract* contract = [[AddFriendContract alloc]initWithFriend:friendID withCatalog:catalogName];
    NSData* info = [contract serialize];
    NSData* bRes = [_rapidEngine.customizeOutter queryWithInformationType:_talkBaseinfoTypes.addFriend withInfo:info error:nil];
    
    AddFriendResult res = [((NSNumber*)[[NSNumber numberWithInt:1]deserializeFromNSData:bRes]) intValue];
    if(res == AddFriendResultSucceed)
    {
        id<IOrayUser> friend = [_clientGlobalCache getUserByID:friendID];
        [_clientGlobalCache addFriend:friend];
    }
    return res;
}

-(void)removeFriend:(NSString *)friendID
{
    //[_rapidEngine.customizeOutter sendCertainlyToUser:nil withInformationType:_talkBaseinfoTypes.removeFriend withInfo:[friendID dataUsingEncoding:NSUTF8StringEncoding]];
    [_rapidEngine sendMessageToUser:nil informationType:_talkBaseinfoTypes.removeFriend sendingMsg:[friendID dataUsingEncoding:NSUTF8StringEncoding] tagFlag:nil toOtherClientOfMine:true withMsgIndex:nil];
    [_clientGlobalCache removeFriend:friendID];
}

-(void)requestAddFriendWithAccepterId:(NSString *)accepterId withComment:(NSString *)comment catalogName:(NSString *)requesterCatalogName
{
    RequestAddFriendContract* contract = [[RequestAddFriendContract alloc]initWithRequesterId:_clientGlobalCache.currentUser.ID withAccepterId:accepterId withRequestCatalog:requesterCatalogName withComment:comment];
    
    NSData* sendData = [contract serialize];
    
    [_rapidEngine sendMessageToUser:nil
                    informationType:_talkBaseinfoTypes.requestAddFriend sendingMsg:sendData tagFlag:accepterId toOtherClientOfMine:YES withMsgIndex:nil];
}

-(void)getAddFriendPage
{
    GetAddFriendPageContract* contract = [[GetAddFriendPageContract alloc]initWithUserId:_clientGlobalCache.currentUser.ID pageIndex:0 pageSize:20];
    NSData* data = [contract serialize];
    
    [_rapidEngine sendMessageToUser:nil informationType:_talkBaseinfoTypes.getAddRequestPage sendingMsg:data tagFlag:nil toOtherClientOfMine:NO withMsgIndex:nil];
}
-(BOOL)isInHisBlackListFromUser:(NSString *)destUserID
{
    NSData *res = [_rapidEngine.customizeOutter queryWithInformationType:_talkBaseinfoTypes.inHisBlackList withInfo:[destUserID dataUsingEncoding:NSUTF8StringEncoding] error:nil];
    NSNumber* sampleBool = [NSNumber numberWithBool:YES];
    NSNumber* boolValue = (NSNumber*)[sampleBool deserializeFromNSData:res];
    return [boolValue boolValue];
}

-(void)changeUnitCommentName:(NSString *)unitID commentName:(NSString *)commentName
{
    ChangeCommentNameContract* contract = [[ChangeCommentNameContract alloc]initWithUnitId:unitID withCommentName:commentName];
    NSData* data = [contract serialize];
     [_rapidEngine sendMessageToUser:nil informationType:_talkBaseinfoTypes.changeUnitCommentName sendingMsg:data tagFlag:nil toOtherClientOfMine:YES withMsgIndex:nil];
    
//    [_rapidEngine.customizeOutter sendWithInformationType:_talkBaseinfoTypes.changeUnitCommentName withInfo:data withMsgIndex:nil error:nil];
    [_clientGlobalCache.currentUser changeUnitCommentName:unitID withName:commentName];
    [_clientGlobalCache changeUnitCommentNameByUnitID:unitID toCommentName:commentName];
}

-(void)moveFriendCatalog:(NSString *)friendID from:(NSString *)oldCatalog to:(NSString *)newCatalog
{
    [_clientGlobalCache.currentUser moveFriend:friendID fromCatalog:oldCatalog toCatalog:newCatalog];
    MoveFriendToOtherCatalogContract* contract = [[MoveFriendToOtherCatalogContract alloc]initWithFriendId:friendID fromCatalog:oldCatalog toCatalog:newCatalog];
    NSData* info = [contract serialize];
    [_rapidEngine.customizeOutter sendWithInformationType:_talkBaseinfoTypes.moveFriendToOtherCatalog withInfo:info withMsgIndex:nil error:nil];
    [_clientGlobalCache moveFriendCatalogChanged:friendID from:oldCatalog to:newCatalog];
}

-(void)removeFriendCatalog:(NSString *)catalog
{
    [_clientGlobalCache.currentUser removeFriendCatalog:catalog];
    [_rapidEngine.customizeOutter sendWithInformationType:_talkBaseinfoTypes.removeFriendCatalog withInfo:[catalog dataUsingEncoding:NSUTF8StringEncoding] withMsgIndex:nil error:nil];
}

-(void)changeFriendCatalogName:(NSString *)oldName to:(NSString *)newName mergeIndicator:(BOOL)isMerge
{
    [_clientGlobalCache.currentUser changeFriendCatalogFrom:oldName to:newName];
    ChangeCatalogContract* contract = [[ChangeCatalogContract alloc]initWithOldName:oldName withNewName:newName];
    NSData* info = [contract serialize];
    [_rapidEngine.customizeOutter sendWithInformationType:_talkBaseinfoTypes.changeFriendCatalogName withInfo:info withMsgIndex:nil error:nil];
}

-(void)addFriendCatalog:(NSString *)catalog
{
    [_rapidEngine.customizeOutter sendWithInformationType:_talkBaseinfoTypes.addFriendCatalog withInfo:[catalog dataUsingEncoding:NSUTF8StringEncoding] withMsgIndex:nil error:nil];
     [_clientGlobalCache.currentUser addFriendCatalog:catalog];
    [_clientGlobalCache addFriendCatalogChanged:catalog];
}

-(CreateGroupResult)createGroup:(NSString *)groupID withName:(NSString *)name withAnnounce:(NSString *)announce withMembers:(NSArray<NSString *> *)members withIsPrivate:(bool) isPriave
{
    return [self createGroup:OrayGroupTypeCommon withGroupID:groupID withName:name withAnnounce:announce withMembers:members withIsPrivate:isPriave];
}

-(CreateGroupResult)createGroup:(OrayGroupType)gType withGroupID:(NSString *)gID withName:(NSString *)gName withAnnounce:(NSString *)announce withMembers:(NSArray<NSString *> *)members withIsPrivate:(BOOL)isPrivate
{
    id<IOrayGroup> group = nil;
    CreateGroupContract* contract = [[CreateGroupContract alloc]initWithGroup:gType withId:gID withName:gName withGroupAnn:announce withMemberList:members withIsPrivate:isPrivate];
    NSData* bRes = [_rapidEngine.customizeOutter queryWithInformationType:_talkBaseinfoTypes.createGroup withInfo:[contract serialize] error:nil];
    NSNumber* sampleNumber = [NSNumber numberWithInt:1];
    NSNumber* nRes = (NSNumber*)[sampleNumber deserializeFromNSData:bRes];
    CreateGroupResult result = (CreateGroupResult)(nRes.intValue);
    if(result == CreateGroupResultSucceed)
    {
        [_clientGlobalCache.currentUser joinGroup:gID];
        group = [_talkBaseHelper doCreateGroupBy:_clientGlobalCache.currentUser.ID withGroupID:gID withGroupName:gName withAnnounce:announce withMembers:members withIsPrivate:isPrivate];
        [_clientGlobalCache onCreateGroup:group];
    }
    
    return result;
}

-(JoinGroupResult)joinGroupFromGroupID:(NSString *)groupID
{
    NSData* bRes = [_rapidEngine.customizeOutter queryWithInformationType:_talkBaseinfoTypes.joinGroup withInfo:[groupID dataUsingEncoding:NSUTF8StringEncoding] error:nil];
    NSNumber* sampleNum = [NSNumber numberWithInt:1];
    NSNumber* nRes = (NSNumber*)[sampleNum deserializeFromNSData:bRes];
    JoinGroupResult result = nRes.intValue;
    if(result == JoinGroupResultSucceed)
    {
        [_clientGlobalCache.currentUser joinGroup:groupID];
        [_clientGlobalCache getGroupByID:groupID];
    }
    return result;
}

-(void)quitGroup:(NSString *)groupID
{
    //[_rapidEngine.customizeOutter sendCertainlyToUser:nil withInformationType:_talkBaseinfoTypes.quitGroup withInfo:[groupID dataUsingEncoding:NSUTF8StringEncoding]];
    [_rapidEngine sendMessageToUser:nil informationType:_talkBaseinfoTypes.quitGroup sendingMsg:[groupID dataUsingEncoding:NSUTF8StringEncoding] tagFlag:nil toOtherClientOfMine:true withMsgIndex:nil];
    [_clientGlobalCache quitGroupById:groupID];
}

-(void)deleteGroup:(NSString *)groupID operatorId:(NSString*)operatorId
{
    [_rapidEngine sendMessageToUser:nil
                    informationType:_talkBaseinfoTypes.deleteGroup sendingMsg:[groupID dataUsingEncoding:NSUTF8StringEncoding] tagFlag:nil toOtherClientOfMine:true withMsgIndex:nil];
    [_clientGlobalCache removeGroupByID:groupID];
    
}

-(void)changeGroupInfo:(NSString *)groupID withName:(NSString *)gName withAnnounce:(NSString *)announce
{
    id<IOrayGroup> group = [_clientGlobalCache getGroupByID:groupID];
    if(groupID == nil) return;
    
    ChangeGroupInfoContract* contract = [[ChangeGroupInfoContract alloc]initWithOperator:_rapidEngine.currentUserID withGroup:groupID withName:gName withAnnounce:announce];
    [_rapidEngine.customizeOutter sendWithInformationType:_talkBaseinfoTypes.changeGroupInfo withInfo:[contract serialize] error:nil];
    group.name = gName;
    group.announce = announce;
    [_clientGlobalCache onGroupInfoChanged:groupID byOperator:_rapidEngine.currentUserID];
}

-(void)changeGroupMembers:(NSString *)groupID members:(NSArray<NSString *> *)members
{
    id<IOrayGroup> group = [_clientGlobalCache getGroupByID:groupID];
    if(groupID == nil) return;
    
    NSMutableArray<NSString*>* addedList = [[NSMutableArray alloc]init];
    NSMutableArray<NSString*>* removedList = [[NSMutableArray alloc]init];
    for (NSString* userID in members) {
        if(![group.memberList containsObject:userID])
        {
            [addedList addObject:userID];
        }
    }
    
    for (NSString* userID in group.memberList) {
        if (![members containsObject:userID]) {
            [removedList addObject:userID];
        }
    }
    
    ChangeGroupMembersContract* contract = [[ChangeGroupMembersContract alloc]initWithGroupId:groupID withAdded:addedList withRemoved:removedList];
    [_rapidEngine.customizeOutter sendWithInformationType:_talkBaseinfoTypes.changeGroupMember withInfo:[contract serialize] error:nil];
    [_clientGlobalCache onUsersPulledIntoGroup:groupID operatorID:_rapidEngine.currentUserID guestsList:addedList];
    [_clientGlobalCache onUsersRemovedFromGroup:groupID operatorID:_rapidEngine.currentUserID guestsList:removedList];
}

-(NSString *)addOrgItem:(NSObject<IOrayOrgItem>*)item
{
    if(item == nil || [item.orgId isEqualToString:@""])
    {
        item.orgId = [NSString createDateTimeString];
    }
    
    NSData* data = [((NSObject*)item) serialize];
    [_rapidEngine.customizeOutter sendWithInformationType:_talkBaseinfoTypes.addOrgItem withInfo:data error:nil];
    [_clientGlobalCache.organizationManager addOrgItem:item];
    
    return item.orgId;
}

-(void)updateOrgItem:(NSString<IOrayOrgItem>*)item
{
    NSData* data = [((NSObject*)item) serialize];
    
    [_rapidEngine.customizeOutter sendWithInformationType:_talkBaseinfoTypes.updateOrgItem withInfo:data error:nil];
    [_clientGlobalCache.organizationManager updateOrgItem:item];
}

-(void)deleteOrgItem:(NSString *)orgID
{
    NSData *data = [orgID dataUsingEncoding:NSUTF8StringEncoding];
    [_rapidEngine.customizeOutter sendWithInformationType:_talkBaseinfoTypes.deleteOrgItem withInfo:data error:nil];
    [_clientGlobalCache.organizationManager deleteOrgItem:orgID];
}

-(void)sendSystemMessageToUnit:(NSString *)receiverUnitID msgType:(int)sysMsgType content:(NSData *)content offlineMode:(BOOL)useOfflineMessageMode
{
    SystemMessageContract* contract = [[SystemMessageContract alloc]initWithSourceId:_rapidEngine.currentUserID withReceiver:receiverUnitID withMessageType:sysMsgType withContent:content withOfflineMode:useOfflineMessageMode];
    NSData* data = [contract serialize];
    [_rapidEngine sendMessageToUser:nil informationType:_talkBaseinfoTypes.systemMessage sendingMsg:data tagFlag:nil toOtherClientOfMine:YES fragmentSize:2048 withMsgIndex:nil];
}

-(void)sendSystemMessageInOrg:(NSString *)orgID containsChild:(BOOL)containsChildOrg msgType:(int)sysMsgType content:(NSData *)content offlineMode:(BOOL)useOfflineMessageMode
{
    SystemMessageInOrgContract* contract = [[SystemMessageInOrgContract alloc]initBySourceUser:_rapidEngine.currentUserID inOrg:orgID withContainsChildOrgFlag:containsChildOrg withSysMsgType:sysMsgType withContent:content withOfflineMode:useOfflineMessageMode];
    NSData* data = [contract serialize];
    
    [_rapidEngine sendMessageToUser:nil informationType:_talkBaseinfoTypes.systemMessageInOrg sendingMsg:data tagFlag:nil toOtherClientOfMine:YES fragmentSize:2048 withMsgIndex:nil];
}


-(void)changeMyStatus:(OrayUserStatus)status
{
    [_clientGlobalCache changeUserStatusByID:_rapidEngine.currentUserID toStatus:status];
    NSNumber* statusNumber = [NSNumber numberWithInt:status];
    
    [_rapidEngine.customizeOutter sendWithInformationType:_talkBaseinfoTypes.changeStatus withInfo:[statusNumber serialize] error:nil];
}

-(ChangePasswordResult)changeMyPassword:(NSString *)oldPwdMD5 newPwd:(NSString *)newPasswordMD5
{
    ChangePasswordContract* contract = [[ChangePasswordContract alloc]initWithOldPWD:oldPwdMD5 newPWD:newPasswordMD5];
    NSData* bRes = [_rapidEngine.customizeOutter queryWithInformationType:_talkBaseinfoTypes.changePassword withInfo:[contract serialize] error:nil];
    NSNumber* sample = [NSNumber numberWithInt:1];
    ChangePasswordResult result = ((NSNumber *)[sample deserializeFromNSData:bRes]).intValue;
    
    return result;
}

-(void)changeMyBaseInfo:(NSString *)uName signature:(NSString *)signature depart:(NSString *)department
{
    ChangeUserBaseInfoContract* contract = [[ChangeUserBaseInfoContract alloc]initWithUId:_rapidEngine.currentUserID withUName:uName withSignarture:signature withOrg:department];
    //contract.userLatestVersion = _clientGlobalCache.currentUser.version + 1;
    NSData* data = [contract serialize];
    //NSError* error;
    //[_rapidEngine.customizeOutter sendWithInformationType:_talkBaseinfoTypes.changeMyBaseInfo withInfo:data error:&error];
    [_rapidEngine sendMessageToUser:nil informationType:_talkBaseinfoTypes.changeMyBaseInfo sendingMsg:data tagFlag:@"" toOtherClientOfMine:YES withMsgIndex:nil];
    [_clientGlobalCache updateUserBaseInfoByID:_rapidEngine.currentUserID name:uName signature:signature orgID:department version:_clientGlobalCache.currentUser.version + 1];
}

-(void)changeMyHeadImage:(int)defaultHeadImageIndex image:(NSData *)customizedHeadImage callback:(ResultHandler)__attribute__((noescape))   handler
{
    ChangeHeadImageContract* contract = [[ChangeHeadImageContract alloc]initWithUserId:_rapidEngine.currentUserID withHeadIndex:defaultHeadImageIndex withHeadContent:customizedHeadImage];
    NSData* data = [contract serialize];
    [_rapidEngine sendMessageToUser:nil informationType:_talkBaseinfoTypes.changeMyHeadImage sendingMsg:data tagFlag:nil toOtherClientOfMine:YES fragmentSize:2048 withMsgIndex:nil handler:handler handlerTag:nil];
    [_clientGlobalCache updateHeadImageForUser:_rapidEngine.currentUserID index:defaultHeadImageIndex imageData:customizedHeadImage version:_clientGlobalCache.currentUser.version + 1];
}

-(void)changeMyBusinessInfo:(NSDictionary<NSString *,NSData *> *)businessInfo notifyContacts:(BOOL)notify increaseVersion:(BOOL)increaseVersion
{
    ChangeUserBusinessInfoContract* contract = [[ChangeUserBusinessInfoContract alloc]initWithUId:_rapidEngine.currentUserID withBusiness:businessInfo withNotify:notify withIncrease:increaseVersion];
    NSData* data = [contract serialize];

    [_rapidEngine sendMessageToUser:nil informationType:_talkBaseinfoTypes.changeMyBusinessInfo sendingMsg:data tagFlag:nil toOtherClientOfMine:YES withMsgIndex:nil];
    
    int ver = increaseVersion ? _clientGlobalCache.currentUser.version + 1 : _clientGlobalCache.currentUser.version;
    [_clientGlobalCache updateUserBusinessInfoByID:_rapidEngine.currentUserID info:businessInfo version:ver];
}

-(void)changeMyBusinessInfo:(NSString *)key info:(NSData *)info notifyContacts:(BOOL)notify increaseVersion:(BOOL)increaseVersion
{
    NSMutableDictionary<NSString*, NSData*>* businessInfo = [[NSMutableDictionary alloc]init];
    [businessInfo setObject:info forKey:key];
    [self changeMyBusinessInfo:businessInfo notifyContacts:notify increaseVersion:increaseVersion];
}

-(void)requestOfflineMessage{
    [_rapidEngine.customizeOutter sendWithInformationType:_talkBaseinfoTypes.getOfflineMessage withInfo:nil error:nil];
}

-(void)requestOfflineFile
{
    [_rapidEngine.customizeOutter sendWithInformationType:_talkBaseinfoTypes.getOfflineFile withInfo:nil error:nil];
}

-(BOOL)deleteUser:(NSString *)userID
{
    NSData* res = [_rapidEngine.customizeOutter queryWithInformationType:_talkBaseinfoTypes.deleteUser withInfo:[userID dataUsingEncoding:NSUTF8StringEncoding] error:nil];
    NSNumber* sample = [NSNumber numberWithBool:YES];
    BOOL result = ((NSNumber*)[sample deserializeFromNSData:res]).boolValue;
    if(result)
    {
        [_clientGlobalCache onUserDeletedWithUserID:userID byOperator:_rapidEngine.currentUserID];
    }
    
    return result;
}

-(void)syncUserBaseInfoByID:(NSString *)userID
{
    if(![_clientGlobalCache isUserInCacheUsingUserID:userID])
    {
        [_clientGlobalCache getUserByID:userID];
        return;
    }
    id<IOrayUser> user = [_clientGlobalCache getUserByID:userID];
    
    GetUserInfoNewVersionContact* contract = [[GetUserInfoNewVersionContact alloc]initWithUId:userID withVersion:user.version];
    NSData* bUser = [_rapidEngine.customizeOutter queryWithInformationType:_talkBaseinfoTypes.getUserInfoNewVersion withInfo:[contract serialize] error:nil];
    if(!bUser) return;
    
    
    id<IOrayUser> newVersion = (id<IOrayUser>)[((NSObject*)user) deserializeFromNSData:bUser];
    [_clientGlobalCache manualSyncUserBaseInfoUsingUser:newVersion];
}

-(void)syncUserBaseInfoInBackgroundByID:(NSString *)userID
{
    dispatch_async(dispatch_get_global_queue(DISPATCH_QUEUE_PRIORITY_DEFAULT, 0), ^()
    {
        [self syncUserBaseInfoByID:userID];
    });
}




-(void)sendMediaCommunicateToUser:(NSString *)destUserId mediaType:(CommunicateMediaType)mediaType communicateType:(CommunicateType)communicateType tag:(NSString *)tag clientType:(ClientTypeEnum)cType
{
    
    MediaCommunicateContract *contract = [[MediaCommunicateContract alloc]initWithMediaType:mediaType withCommType:communicateType withTag:tag toClient:cType];
    NSData* data = [contract serialize];
    
    if (communicateType == CommunicateTypeRequest) {
        [_rapidEngine sendMessageToUser:nil informationType:_talkBaseinfoTypes.mediaCommunication sendingMsg:data tagFlag:destUserId toOtherClientOfMine:NO withMsgIndex:nil];
    }
    else {
        [_rapidEngine sendMessageToUser:destUserId informationType:_talkBaseinfoTypes.mediaCommunication sendingMsg:data tagFlag:tag toOtherClientOfMine:YES withMsgIndex:nil];
    }
}

-(void)snapchatMessageRead:(NSString *)messageID messageCreateID:(NSString *)msgCreateID
{
    SnapChatReadBoxContent * read = [[SnapChatReadBoxContent alloc]init];
    read.messageId = messageID;
    read.sourceCreatorId = msgCreateID;
     [_rapidEngine sendMessageToUser:msgCreateID informationType:_talkBaseinfoTypes.snapchatRead sendingMsg:[read serialize] tagFlag:nil toOtherClientOfMine:YES withMsgIndex:nil];
}
-(NSArray<id<IOrayGroup>>*)findGroup:(NSString *)idOrName {
    NSData* bGroup = [_rapidEngine.customizeOutter queryWithInformationType:_talkBaseinfoTypes.findGroup withInfo:[idOrName dataUsingEncoding:NSUTF8StringEncoding] error:nil];
    NSMutableArray* sampleArray = [NSMutableArray new];
    GGTalkGroupEntity* sampleEntity = [[GGTalkGroupEntity alloc]init];
    [sampleArray addObject:sampleEntity];
    NSMutableArray<id<IOrayGroup>>* groupList = (NSMutableArray*)[sampleArray deserializeFromNSData:bGroup];
    return groupList;
}
-(NSArray<id<IOrayUser>>*)findUser:(NSString *)idOrName
{
    NSData* bUser = [_rapidEngine.customizeOutter queryWithInformationType:_talkBaseinfoTypes.findUser withInfo:[idOrName dataUsingEncoding:NSUTF8StringEncoding] error:nil];

    
    NSMutableArray* sampleArray = [NSMutableArray new];
    GGTalkUserEntity* sampleEntity = [GGTalkUserEntity new];
    [sampleArray addObject:sampleEntity];
    
    
    NSMutableArray<id<IOrayUser>>* userList = (NSMutableArray*)[sampleArray deserializeFromNSData:bUser];
    return userList;
}

-(NSString *)getUserPhone:(NSString *)userID
{                                                                        
    NSData* res = [_rapidEngine.customizeOutter queryWithInformationType:OperationInformationTypeGetUserPhone withInfo:[userID dataUsingEncoding:NSUTF8StringEncoding] error:nil];
    NSString* phone = [[NSString alloc]initWithData:res encoding:NSUTF8StringEncoding];
    return phone;
}

-(BOOL)sendSmsCode:(NSString *)phone smsCodeType:(SmsCodeCommand) type
{
    SendSmsCodeContract *contract = [[SendSmsCodeContract alloc] init];
    contract.phone = phone;
    contract.smsCodeType = type;
    NSData* res = [_rapidEngine.customizeOutter queryWithInformationType:OperationInformationTypeSendSmmsCode withInfo:[contract serialize] error:nil];
    NSNumber* sample = [NSNumber numberWithBool:YES];
    BOOL result = ((NSNumber*)[sample deserializeFromNSData:res]).boolValue;
    return result;
}

-(NSString *)getSmsCode:(NSString *)phone
{
    NSData* res = [_rapidEngine.customizeOutter queryWithInformationType:OperationInformationTypeGetSmmsCode withInfo:[phone dataUsingEncoding:NSUTF8StringEncoding] error:nil];
    NSString* code = [[NSString alloc]initWithData:res encoding:NSUTF8StringEncoding];
    return code;
}

-(ChangeMyPhoneResult)changeMyPhone:(NSString *)phone
{
    NSData* res = [_rapidEngine.customizeOutter queryWithInformationType:OperationInformationTypeChangeMyPhone withInfo:[phone dataUsingEncoding:NSUTF8StringEncoding] error:nil];
    NSNumber* sample = [NSNumber numberWithInt:1];
    ChangeMyPhoneResult result = ((NSNumber *)[sample deserializeFromNSData:res]).intValue;
    return result;
}

-(NSString *)createGroupID
{
    NSData* res = [_rapidEngine.customizeOutter queryWithInformationType:OperationInformationTypeCreateGroupId withInfo:nil error:nil];
    NSString* groupID = [[NSString alloc]initWithData:res encoding:NSUTF8StringEncoding];
    return groupID;
}

-(int)resetPassword:(ResetPasswordContract *)contract
{
    NSData* res = [_rapidEngine.customizeOutter queryWithInformationType:OperationInformationTypeResetPassword withInfo:[contract serialize] error:nil];
    int returnValue;
    [res getBytes:&returnValue length:sizeof(returnValue)];
    
    return returnValue;
}

-(void)onSnapchatReadBy:(NSString *)sourceUserID content:(SnapChatReadBoxContent*)content;
{
    if(self.delegates && self.delegates.count > 0)
    {
        dispatch_async(dispatch_get_global_queue(DISPATCH_QUEUE_PRIORITY_DEFAULT, 0), ^
        {
            for (NSObject<IClientOutterDelegate>* del in self.delegates)
            {
                if([del respondsToSelector:@selector(friendSnapchatRead:withContent:)])
                {
                    [del friendSnapchatRead:sourceUserID withContent:content];
                }
            }
        });
    }
}

-(void)onUserStateChanged:(UserFunctionState)state
{
    if(self.delegates && self.delegates.count > 0)
    {
        dispatch_async(dispatch_get_global_queue(DISPATCH_QUEUE_PRIORITY_DEFAULT, 0), ^
        {
            for (NSObject<IClientOutterDelegate>* del in self.delegates)
            {
                if([del respondsToSelector:@selector(userStateChanged:)])
                {
                    [del userStateChanged:state];
                }
            }
        });
    }
}

-(void)onSnapchatBy:(NSString *)sourceUserID content:(SnapChatMessageBoxContent*)message;
{
    if(self.delegates && self.delegates.count > 0)
    {
        [self asyncSaveChatMessageRecordFromSource:sourceUserID toUnitId:_clientGlobalCache.currentUser.ID chatContent:message unitType:OrayUnitTypeUser];
        dispatch_async(dispatch_get_global_queue(DISPATCH_QUEUE_PRIORITY_DEFAULT, 0), ^
        {
            for (NSObject<IClientOutterDelegate>* del in self.delegates)
            {
                if([del respondsToSelector:@selector(friendChateMessageReceived:withContent:)])
                {
                    [del friendSnapChateMessageReceived:sourceUserID withContent: message];
                }
            }
            [self setLastWordsRecordToUnitBySpeakUserId:sourceUserID toAudience:_clientGlobalCache.currentUser.ID chatContent:message chatType:ChatMessageTypeSnap unitType:OrayUnitTypeUser triggerRecentUI:YES];
        });
    }
}

- (void)onOrgChatMessageReceivedBy:(NSString *)broadcasterID inOrg:(NSString *)orgID content:(ChatBoxContent *)content {
    
}

@end
