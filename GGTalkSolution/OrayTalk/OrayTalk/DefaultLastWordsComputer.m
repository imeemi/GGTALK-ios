//
//  DefaultLastWordsComputer.m
//  OrayTalk
//
//  Created by Lawrence Zhang on 01/12/2017.
//  Copyright © 2017 Ping Zhang. All rights reserved.
//

#import "DefaultLastWordsComputer.h"
#import <ESFramework_M/ESFramework_M.h>
#import "OrayTalkLoginUtility.h"
#import <TalkBase/OrayTalkParameter4.h>
#import <TalkBase/UnhandleMessageBox.h>
@implementation DefaultLastWordsComputer
-(id)initByResourceCenter:(ResourceCenter *)center
{
    if(self = [super init])
    {
        _resourceCenter = center;
    }
    return self;
}

-(NSString*)getTextLastWordsByTextChatBoxContent:(ChatBoxContent*)chatbox spker:(id<IOrayTalkUser>)spker userFlag:(BOOL)isUser {
    NSString* lastWords = @"";
    if(isUser) {
        if (chatbox == nil) {
            lastWords = @"";//[NSString stringWithFormat:@"%@:", ([spker.ID isEqualToString:_resourceCenter.currentUserID] ? @"我" : @"TA")];
        }
        else if (chatbox.chatboxContentType == ChatMessageTypeText) {
            NSString* content = [(TextChatBoxContent*)chatbox getStringWithoutAttributedText];
            
            lastWords = [NSString stringWithFormat:@"%@: %@", ([spker.ID isEqualToString:_resourceCenter.currentUserID] ? @"我" : @"TA"), content];
        }
        else if (chatbox.chatboxContentType == ChatMessageTypeSnap) {
            lastWords = [self getSnapchatLastWordsBySnapchatBoxContent:(SnapChatMessageBoxContent*)chatbox spker:spker userFlag:YES];
        }
        
    }
    else {
        if (chatbox == nil) {
            if([spker.ID isEqualToString:OrayTalkLoginUtility.sharedInstance.clientClobalCache.currentUser.ID])
            {
                lastWords = [NSString stringWithFormat:@"我:"];
            }
            else
            {
                lastWords = [NSString stringWithFormat:@"%@:", spker.name];
            }
        }
        else {
            NSString* content = [(TextChatBoxContent*)chatbox getStringWithoutAttributedText];
            if([spker.ID isEqualToString:OrayTalkLoginUtility.sharedInstance.clientClobalCache.currentUser.ID])
            {
                lastWords = [NSString stringWithFormat:@"我: %@",  content];
            }
            else
            {
                lastWords = [NSString stringWithFormat:@"%@: %@", spker.name, content];
            }
        }
        
    }
    
    return lastWords;
}

-(NSString*)getLastWordRealTimeByUnit:(id<IOrayTalkUser>)speakerUser audience:(id<IOrayTalkUnit>)unit record:(ChatBoxContent*)record
{
    NSString* lastWords = nil;
    if(unit.isUser)
    {
        if([record isKindOfClass:[FileChatBoxContent class]])
        {
            FileChatBoxContent* fileChat = (FileChatBoxContent*)record;
            if(fileChat.fileInfo.fileTransferStatus != FileTransferStatusFailedAccept)
            {
                lastWords = [NSString stringWithFormat:@"发送文件%@", ((FileChatBoxContent*)record).fileInfo.fileName];
            }
            else
            {
                if(fileChat.fileInfo.disrupptedType == ActiveCancel)
                {
                    lastWords = [NSString stringWithFormat:@"取消发送文件%@", fileChat.fileInfo.fileName];
                }
                else if(fileChat.fileInfo.disrupptedType == AnswerFileRequestOnOtherDevice)
                {
                    lastWords = @"其他设备处理";
                }
                else
                {
                    lastWords =@"文件传输失败";
                }

            }
            
        }
        else if([record isKindOfClass:[AudioChatBoxContent class]])
        {
            lastWords = [self getAudioLastWordsByAudioChatBoxContent:(AudioChatBoxContent*)record spker:speakerUser userFlag:true];
        }
        else if([record isKindOfClass:[TextChatBoxContent class]])
        {
            lastWords = [self getTextLastWordsByTextChatBoxContent:(TextChatBoxContent*)record spker:speakerUser userFlag:true];
        }
        else if ([record isKindOfClass:[SnapChatMessageBoxContent class]]) {
            lastWords = [self getSnapchatLastWordsBySnapchatBoxContent:(SnapChatMessageBoxContent*)record spker:speakerUser userFlag:true];
        }
    }
    else
    {
        TextChatBoxContent* textChat = (TextChatBoxContent*)record;
        lastWords = [self getTextLastWordsByTextChatBoxContent:textChat spker:speakerUser userFlag:NO];
    }
    return lastWords;
}

-(NSString*)getSnapchatLastWordsBySnapchatBoxContent:(SnapChatMessageBoxContent*)snapchat spker:(id<IOrayTalkUser>)spker userFlag:(BOOL)isUser {
    NSString* lastwords = @"";
    if (isUser) {
        lastwords =  [NSString stringWithFormat:@"%@: %@", ([spker.ID isEqualToString:_resourceCenter.currentUserID] ? @"我" : @"TA"), @"[悄悄话]"];
    }
    else {
        lastwords = [NSString stringWithFormat:@"%@: 发出悄悄话", spker.name];
    }
    return lastwords;
}

-(NSString*)getAudioLastWordsByAudioChatBoxContent:(AudioChatBoxContent*)audioChatBox spker:(id<IOrayTalkUser>)spker userFlag:(BOOL)isUser {
    NSString* lastWords = @"";
    if(isUser) {
        lastWords = [NSString stringWithFormat:@"%@: %@", ([spker.ID isEqualToString:_resourceCenter.currentUserID] ? @"我" : @"TA"), @"发出一条语音"];
    }
    else {
        lastWords = [NSString stringWithFormat:@"%@: %@", spker.name, @"发出一条语音"];
    }
    
    return lastWords;
}

-(NSString*)getFileLastWordsByFileChatBoxContent:(FileChatBoxContent*)fileChatContenxt spker:(id<IOrayTalkUser>)spker userFlag:(BOOL)isUser {
    NSString* lastWords = @"";
    if (isUser) {
        if(fileChatContenxt.fileInfo.fileTransferStatus == FileTransferStatusFailedAccept)
        {
            if(fileChatContenxt.fileInfo.disrupptedType == ActiveCancel)
            {
                lastWords = [NSString stringWithFormat:@"取消发送文件%@", fileChatContenxt.fileInfo.fileName];
            }
            else if(fileChatContenxt.fileInfo.disrupptedType == AnswerFileRequestOnOtherDevice)
            {
                lastWords = @"其他设备处理";
            }
            else
            {
                lastWords =@"文件传输失败";
            }
            
        }
        else if(fileChatContenxt.fileInfo.fileTransferStatus == FileTransferStatusNotStartingAccept)
        {
            lastWords = [NSString stringWithFormat:@"%@还未接收", fileChatContenxt.fileInfo.fileName];
        }
        else if(fileChatContenxt.fileInfo.fileTransferStatus == FileTransferStatusCompletedAccept)
        {
            lastWords = [NSString stringWithFormat:@"%@已接收", fileChatContenxt.fileInfo.fileName];
        }
        else if(fileChatContenxt.fileInfo.fileTransferStatus == FileTransferStatusStartingAccept)
        {
            lastWords = [NSString stringWithFormat:@"正在接收文件%@", fileChatContenxt.fileInfo.fileName];
        }
        else if(fileChatContenxt.fileInfo.fileTransferStatus == FileTransferStatusNotStartingSend)
        {
            lastWords = [NSString stringWithFormat:@"发送文件%@", fileChatContenxt.fileInfo.fileName];
        }
        else if(fileChatContenxt.fileInfo.fileTransferStatus == FileTransferStatusStartingSend)
        {
            lastWords = [NSString stringWithFormat:@"正在发送文件%@", fileChatContenxt.fileInfo.fileName];
        }
        else if(fileChatContenxt.fileInfo.fileTransferStatus == FileTransferStatusCompletedSend)
        {
            lastWords = [NSString stringWithFormat:@"发送完成"];
        }
        else if(fileChatContenxt.fileInfo.fileTransferStatus == FileTransferStatusFailedSend)
        {
            if(fileChatContenxt.fileInfo.disrupptedType == ActiveCancel)
            {
                lastWords = [NSString stringWithFormat:@"取消发送文件%@", fileChatContenxt.fileInfo.fileName];
            }
            else if(fileChatContenxt.fileInfo.disrupptedType == AnswerFileRequestOnOtherDevice)
            {
                lastWords = @"其他设备处理";
            }
            else if(fileChatContenxt.fileInfo.disrupptedType == RejectAccepting)
            {
                lastWords = @"拒绝接收";
            }
            else if(fileChatContenxt.fileInfo.disrupptedType == DestCancel)
            {
                lastWords = @"取消接收";
            }
            else
            {
                lastWords =@"文件传输失败";
            }
        }
    }
    
    return lastWords;
}

-(NSString*)getLastWordsByRecentUnitEntity:(OrayTalkRecentEntity*)recent {
    NSString* textValue = @"";
        if (recent == nil || recent.cachedMessageBox == nil || recent.cachedMessageBox.count == 0) {
        id<IOrayTalkUnit> unit = [OrayTalkLoginUtility.sharedInstance.clientClobalCache getUnitByID:recent.unitId];
        if (unit) {
            id<IOrayTalkUser> spker = [OrayTalkLoginUtility.sharedInstance.clientClobalCache getUserByID:unit.lastWordsRecord.speakerId];
            if (unit.lastWordsRecord.chatType == ChatMessageTypeText) {
                textValue = [self getTextLastWordsByTextChatBoxContent:(TextChatBoxContent*)unit.lastWordsRecord.chatContent spker:spker userFlag:YES];
            }
            
            if (unit.lastWordsRecord.chatType == ChatMessageTypeAudioMsg) {
                textValue = [self getAudioLastWordsByAudioChatBoxContent:(AudioChatBoxContent*)unit.lastWordsRecord.chatContent spker:spker userFlag:YES];
            }
            
            if (unit.lastWordsRecord.chatType == ChatMessageTypeFile) {
                textValue = [self getFileLastWordsByFileChatBoxContent:(FileChatBoxContent*)unit.lastWordsRecord.chatContent spker:spker userFlag:YES];
            }
            
            if (unit.lastWordsRecord.chatType == ChatMessageTypeSnap) {
                textValue = [self getSnapchatLastWordsBySnapchatBoxContent:(SnapChatMessageBoxContent*)unit.lastWordsRecord.chatContent spker:spker userFlag:YES];
            }
        }
    }
    else {
        if (recent.unitType == OrayTalkUnitTypeUser) {
            UnhandleFriendMessageBox* friendMessageBox = (UnhandleFriendMessageBox*)recent.cachedMessageBox;
            OrayTalkParameter4<NSNumber*, NSNumber*, NSNumber*, ChatBoxContent*>* param = friendMessageBox.lastMessageObject;
            id<IOrayTalkUser> spker = [_resourceCenter.clientGlobalCache getUserByID:recent.unitId];
            if ([param.arg4 isKindOfClass:TextChatBoxContent.class]) {
                textValue = [self getTextLastWordsByTextChatBoxContent:(TextChatBoxContent*)param.arg4 spker:spker userFlag:YES];
            }
            else if ([param.arg4 isKindOfClass:AudioChatBoxContent.class]) {
                textValue = [self getAudioLastWordsByAudioChatBoxContent:(AudioChatBoxContent*)param.arg4 spker:spker userFlag:YES];
            }
            else if([param.arg4 isKindOfClass:FileChatBoxContent.class]) {
                textValue = [self getFileLastWordsByFileChatBoxContent:(FileChatBoxContent*)param.arg4 spker:spker userFlag:YES];
            }
            else if ([param.arg4 isKindOfClass:SnapChatMessageBoxContent.class]) {
                textValue = [self getTextLastWordsByTextChatBoxContent:param.arg4 spker:spker userFlag:YES];
            }
        }
        else if(recent.unitType == OrayTalkUnitTypeGroup) {
            UnhandleGroupMessageBox* groupMessageBox = (UnhandleGroupMessageBox*)recent.cachedMessageBox;
            OrayTalkParameter3<NSString*, NSNumber*, ChatBoxContent*>* param = groupMessageBox.lastMessageObject;
            id<IOrayTalkUser> spker = [_resourceCenter.clientGlobalCache getUserByID:param.arg1];
            if ([param.arg3 isKindOfClass:TextChatBoxContent.class]) {
                textValue = [self getTextLastWordsByTextChatBoxContent:(TextChatBoxContent*)param.arg3 spker:spker userFlag:NO];
            }
            else if ([param.arg3 isKindOfClass:AudioChatBoxContent.class]) {
                textValue = [self getAudioLastWordsByAudioChatBoxContent:(AudioChatBoxContent*)param.arg3 spker:spker userFlag:NO];
            }
            else if([param.arg3 isKindOfClass:FileChatBoxContent.class]) {
                textValue = [self getFileLastWordsByFileChatBoxContent:(FileChatBoxContent*)param.arg3 spker:spker userFlag:NO];
            }
        }
    }
    return textValue;
}

-(NSString*)getLastWordsWithSpeaker:(id<IOrayTalkUser>)speaker audience:(id<IOrayTalkUnit>)audience withLastWords:(LastWordsRecord *)lastWords
{
    if(speaker == nil || audience == nil) return @"";
    
    if(lastWords == nil || lastWords == nil) return @"";
    //AudioChatBoxContent* audioSample = [[AudioChatBoxContent alloc]init];
    NSString* lastWordsString = @"";
    if(lastWords.chatType == ChatMessageTypeText)
    {
        lastWordsString = [self getTextLastWordsByTextChatBoxContent:(TextChatBoxContent*)lastWords.chatContent spker:speaker userFlag:audience.isUser];
    }
    else if(lastWords.chatType == ChatMessageTypeAudioMsg)
    {
        lastWordsString = [self getAudioLastWordsByAudioChatBoxContent:(AudioChatBoxContent*)lastWords.chatContent spker:speaker userFlag:audience.isUser];
       
    }
    else if(lastWords.chatType == ChatMessageTypeFile)
    {
        //FileChatBoxContent* fileChatContenxt = (FileChatBoxContent*)lastWords.content;
        lastWordsString = [self getFileLastWordsByFileChatBoxContent:(FileChatBoxContent*)lastWords.chatContent spker:speaker userFlag:audience.isUser];
    }
    else if(lastWords.chatType == ChatMessageTypeSnap) {
        lastWordsString = [self getSnapchatLastWordsBySnapchatBoxContent:(SnapChatMessageBoxContent*)lastWords.chatContent spker:speaker userFlag:audience.isUser];
    }
    
    return lastWordsString;
}




- (NSString * _Nonnull)getLastWords:(id<IOrayTalkUnit> _Nonnull)unit {
    return @"";
}

@end
