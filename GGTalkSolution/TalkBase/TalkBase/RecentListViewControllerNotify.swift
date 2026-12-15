//
//  RecentListViewControllerNotify.swift
//  TalkBase
//
//  Created by Lawrence Zhang on 2021/5/30.
//

import Foundation
import UIKit
import ESFrameworkBoots_M

@objc public class RecentListViewControllerNotify: NSObject, UITabBarControllerDelegate{
    private var clientOutter: IBridge4Client?
    private var talkBaseInfoTypes: TalkBaseInfoTypes?
    private var clientGlobalCache: ClientGlobalCache<NSObject & IOrayUser, NSObject & IOrayGroup, NSObject & IOrayOrgItem>?
    private var resourceCenter: ResourceCenter<NSObject & IOrayUser, NSObject & IOrayGroup, NSObject & IOrayOrgItem>?
    @objc public var notifySupporter: INotifySupporter?
    
    @objc public weak var delegate: ListViewNotifyDelegate?
    
    @objc(initWithOutter:withTalkBase:withCache:withResourceCenter:) public func initWith(outter: IBridge4Client, talkBaseInfoTypes: TalkBaseInfoTypes, clientGlobalCache: ClientGlobalCache<NSObject & IOrayUser, NSObject & IOrayGroup, NSObject & IOrayOrgItem>, resourceCenter: ResourceCenter<NSObject & IOrayUser, NSObject & IOrayGroup, NSObject & IOrayOrgItem>) {
        self.clientOutter = outter
        self.talkBaseInfoTypes = talkBaseInfoTypes
        self.clientGlobalCache = clientGlobalCache
        self.resourceCenter = resourceCenter
        self.notifySupporter = NotifySupporter(clientGlobalCache: clientGlobalCache, resourceCenter: resourceCenter)
    }
    
   
    
    @objc(pushFriendMessageByUser:infoType:clientType:echoFlag:content:) public func pushFriendMessageByUser(userId:String, informationType:Int32, clientType:ClientTypeEnum, echoFlag:Bool, content:ChatBoxContent) {
        notifySupporter?.playAudioAsyn()
        
        if (notifySupporter!.needShowChat4User(userId: userId)) {
            
        }
        else {
            let cache: UnhandleFriendMessageBox<NSNumber, NSNumber, NSNumber, ChatBoxContent> = clientGlobalCache?.getRecentEntityBy(unitId: userId, unitType: .User).cachedMessageBox as! UnhandleFriendMessageBox<NSNumber, NSNumber, NSNumber, ChatBoxContent>
            cache.addMessageObject(OrayParameter4<NSNumber, NSNumber, NSNumber, ChatBoxContent>(t1: NSNumber(value:echoFlag), t2: NSNumber(value: informationType), t3: NSNumber(value: clientType.rawValue), t4: content))
            
            if (self.delegate != nil) {
                
                var spker: IOrayUser? = nil
                var audience: IOrayUnit? = nil
                
                clientGlobalCache!.getSpeakerOut(&spker, withAudienceOut: &audience, fromSpeakerId: userId, fromAudienceId: clientGlobalCache!.currentUser.ID, userFlag: true)
                
                DispatchQueue.global(qos: .default).async {
                    self.delegate!.unhandleMessageOccuredWithUnit?(unit: audience!, speaker: spker!, chatRecordMsg: content, unreadCount: cache.count)
                }
            }
        }
    }
    
    @objc(pushFriendAddMessageByRequesterId:comment:clientType:) public func pushFriendAddMessageByRequesterId(requesterId:String, comment:String, clientType:ClientTypeEnum) {
        notifySupporter?.playAudioAsyn()
        DispatchQueue.asyncRunningInMainQueue({
            let existVC: Bool = self.notifySupporter!.needTwinkle4AddFriend()
                 if (existVC) {
                    self.resourceCenter?.clientOutter.getAddFriendPage()
                     return
                 }
                 
            let count: UInt = self.clientGlobalCache!.increaseFriendAddCount(1)
                 
                 if self.delegate != nil {
                     DispatchQueue.global(qos: .default).async {
                         self.delegate!.unhandleAddFriendRequestOccuredWithId?(requesterId: requesterId, unreadCount: count)
                     }
                 }
            })
        
    }
    
    @objc(pushGroupAddMessageByRequesterId:comment:group:clientType:) public func pushGroupAddMessageByRequesterId(requesterId: String, comment:String, groupId: String, clientType:ClientTypeEnum) {
        notifySupporter?.playAudioAsyn()
        let existVC: Bool = notifySupporter!.needTwinkle4AddGroup()
        if (existVC) {
            resourceCenter!.clientOutter.getAddGroupPage()
            return
        }
        
        let groupMsg: GroupRequestContract = GroupRequestContract(requestId: requesterId, groupId: groupId, requestDate: Date())
        let count: UInt = clientGlobalCache!.pushGroupApplyCount(groupMsg)
        if (self.delegate != nil) {
            DispatchQueue.global(qos: .default).async {
                self.delegate!.unhandleGroupAddNotify?(requesterId: requesterId, groupId: groupId, totalUnread: count)
            }
        }
    }
    
    @objc(pushHandleAddFriendRequestMessageByRequesterId:accepterId:requestCatalog:acceptCatalog:acceptFlag:clientType:) public func pushHandleAddFriendRequestMessageByRequesterId(requesterId: String, accepterId:String, requestCatalog:String, acceptCatalog:String, acceptFlag:Bool, clientType:ClientTypeEnum){
        
        
        notifySupporter?.playAudioAsyn()
        let count: UInt = clientGlobalCache!.increaseFriendAddCount(1)
        if (self.delegate != nil) {
            DispatchQueue.global(qos: .default).async {
                self.delegate!.unhandleAddFriendRequestOccuredWithId?(requesterId: requesterId, unreadCount: count)
            }
        }
    }
    
    @objc(pushHandleAddGroupRequestMessageByRequesterId:group:agreeFlag:clientType:) public func pushHandleAddGroupRequestMessageByRequesterId(requesterId: String, groupId:String, agreeFlag:Bool, clientType:ClientTypeEnum){
        notifySupporter?.playAudioAsyn()
        let group: IOrayGroup = clientGlobalCache!.getGroupByID(groupId)
        if group.creatorId == clientGlobalCache!.currentUser.ID {
            return
        }
        
        let existVC = notifySupporter!.needTwinkle4AddGroup()
        
        if existVC {
            resourceCenter!.clientOutter.getAddGroupPage()
            return
        }
        let msg: GroupRequestContract = GroupRequestContract(requestId: requesterId, groupId: groupId, requestDate: Date())
        
        let count: UInt = clientGlobalCache!.pushGroupApplyCount(msg)
        if self.delegate != nil {
            DispatchQueue.global(qos: .default).async {
                self.delegate!.unhandleGroupAddNotify?(requesterId: requesterId, groupId: groupId, totalUnread: count)
            }
        }
        
    }

    @objc(pushFileRequestRecieveMessageByUser:infoType:clientType:echoFlag:fileInfoData:) public func pushFileRequestRecieveMessageByUser(senderId: String, informationType: Int32, clientType:ClientTypeEnum, echoFlag:Bool, fileInfoData:FileChatBoxContent) {
        notifySupporter?.playAudioAsyn()
        
        if notifySupporter!.needShowChat4User(userId: senderId) {
            
        }
        else {
            let cache: UnhandleFriendMessageBox<NSNumber, NSNumber, NSNumber, ChatBoxContent> = clientGlobalCache!.getRecentEntityBy(unitId: senderId, unitType: .User).cachedMessageBox as! UnhandleFriendMessageBox<NSNumber, NSNumber, NSNumber, ChatBoxContent>
            cache.addMessageObject(OrayParameter4(t1: NSNumber(value: echoFlag), t2: NSNumber(value: informationType), t3: NSNumber(value: clientType.rawValue), t4: fileInfoData))
            if self.delegate != nil {
                DispatchQueue.global(qos: .default).async {
                    var spker: IOrayUser?
                    var audience:  IOrayUnit?
                    self.clientGlobalCache!.getSpeakerOut(&spker, withAudienceOut: &audience, fromSpeakerId: senderId, fromAudienceId: self.resourceCenter!.currentUserID, userFlag: true)
                    if informationType == self.talkBaseInfoTypes!.fileSendingRequest {
                        self.delegate?.unhandleMessageOccuredWithUnit?(unit: audience!, speaker: spker!, chatRecordMsg: fileInfoData, unreadCount: cache.count)
                    }
                }
            }
        }
    }
    
    @objc(pushAudioMessageRecieveMessageByUser:infoType:clientType:echoFlag:audioData:) public func pushAudioMessageRecieveMessageByUser(senderId: String, informationType: Int32, clientType:ClientTypeEnum, echoFlag:Bool, audioData:AudioChatBoxContent) {
        notifySupporter?.playAudioAsyn()
        
        if notifySupporter!.needShowChat4User(userId: senderId) {
            
        }
        else {
            let cache: UnhandleFriendMessageBox<NSNumber, NSNumber, NSNumber, ChatBoxContent> = clientGlobalCache!.getRecentEntityBy(unitId: senderId, unitType: .User).cachedMessageBox as! UnhandleFriendMessageBox<NSNumber, NSNumber, NSNumber, ChatBoxContent>
            
            cache.addMessageObject(OrayParameter4(t1: NSNumber(value: echoFlag), t2: NSNumber(value: informationType), t3: NSNumber(value:clientType.rawValue), t4: audioData))
            if self.delegate != nil {
                DispatchQueue.global(qos: .default).async {
                    if informationType == self.talkBaseInfoTypes!.audioMessage {
                        var spkUser: IOrayUser?
                        var audience: IOrayUnit?
                        self.clientGlobalCache!.getSpeakerOut(&spkUser, withAudienceOut: &audience, fromSpeakerId: senderId, fromAudienceId: self.clientGlobalCache!.currentUser.ID, userFlag: true)
                        
                        self.delegate!.unhandleMessageOccuredWithUnit?(unit: audience!, speaker: spkUser!, chatRecordMsg: audioData, unreadCount: cache.count)
                    }
                }
            }
            
        }
    }

    @objc(updateFileRequestWithSenderId:audienceId:project:status:withType:) public func updateFileRequestWithSenderId(senderId: String, audienceId:String, project:TransferingProject, status:FileTransferStatus, disrupttedType: FileTransDisrupttedType) {
        var speakerUser: IOrayUser?
        var audience: IOrayUnit?
        self.clientGlobalCache!.getSpeakerOut(&speakerUser, withAudienceOut: &audience, fromSpeakerId: senderId, fromAudienceId: audienceId, userFlag: true)
        let cache: UnhandleFriendMessageBox<NSNumber, NSNumber, NSNumber, ChatBoxContent>? = self.clientGlobalCache!.getRecentEntityBy(unitId: audience!.ID, unitType: .User).cachedMessageBox as? UnhandleFriendMessageBox<NSNumber, NSNumber, NSNumber, ChatBoxContent>
        if cache != nil {
            let obj: OrayParameter4 = cache!.lastMessageObject()
            if obj.arg2.intValue == self.talkBaseInfoTypes!.fileSendingRequest {
                let fileChatBox: FileChatBoxContent = obj.arg4 as! FileChatBoxContent
                if fileChatBox.fileInfo?.projectId == project.projectID {
                    fileChatBox.fileInfo?.fileTransferStatus = status
                    fileChatBox.fileInfo?.disrupptedType = disrupttedType
                    if self.delegate != nil {
                        DispatchQueue.global(qos: .default).async {
                            self.delegate!.unhandleMessageOccuredWithUnit?(unit: audience!, speaker: speakerUser!, chatRecordMsg: fileChatBox, unreadCount: cache!.count)
                        }
                    }
                }
            }
        }
        else {
            let record: LastWordsRecord = audience!.lastWordsRecord!
            if record.chatType == .File {
                let sample: FileChatBoxContent = FileChatBoxContent()
                let chatBox:FileChatBoxContent = sample.deserialize(from: record.content!) as! FileChatBoxContent
                chatBox.fileInfo?.fileTransferStatus = status
                chatBox.fileInfo?.disrupptedType = disrupttedType
                if self.delegate != nil {
                    DispatchQueue.global(qos: .default).async {
                        self.delegate!.lastwordChangedWithSpeaker?(speaker: speakerUser!, audience: audience!, lastWordsRecord: record)
                    }
                }
            }
        }
        
    }
    
    @objc(notifyFriendAdded:addedUser:) public func notifyFriendAdded(userId: String, addedUser:IOrayUser) {
        if self.delegate != nil {
            DispatchQueue.global(qos: .default).async {
                self.delegate!.unhandleFriendAddNotify?(friendId: userId, addedFriend: addedUser, totalUnread: self.clientGlobalCache!.friendAddCount)
            }
        }
    }
    
    @objc(getAddFriendPageList:total:) public func getAddFriendPageList(requestList: Array<AddFriendRequest>, totalCount: UInt) {
        if self.delegate != nil {
            DispatchQueue.global(qos: .default).async {
                self.delegate!.addFriendRequestPageResponsedWithList?(requestList: requestList, totalCount: totalCount)
            }
        }
    }

    @objc(getAddGroupPageList:total:) public func getAddGroupPageList(requestList: Array<AddGroupRequest>, totalCount: UInt) {
        if self.delegate != nil {
            DispatchQueue.global(qos: .default).async {
                self.delegate?.addGroupRequestPageResponseWithList?(requestList: requestList, totalCount: totalCount)
            }
        }
    }
    
    @objc(pushGroupMessageByBroadcast:inGroup:broadcastType:content:) public func pushGroupMessageByBroadcast(broadcasterId: String, groupId: String, broadcastType:Int32, content:ChatBoxContent) {
        if broadcasterId != resourceCenter!.currentUserID {
            notifySupporter?.playAudioAsyn()
        }
        
        if notifySupporter!.needTwinkle4Group(groupId: groupId) {
            self.message4GroupByBroad(broadcasterId: broadcasterId, groupId: groupId, broadcastType: broadcastType, content: content, offlineMessageType: content.getInformationType4OfflineMsg())
        }
        else {
            let cache: UnhandleGroupMessageBox<NSString, NSNumber, ChatBoxContent> = clientGlobalCache!.getRecentEntityBy(unitId: groupId, unitType: .Group).cachedMessageBox as! UnhandleGroupMessageBox<NSString, NSNumber, ChatBoxContent>
            
            cache.addMessageObject(OrayParameter3<NSString, NSNumber, ChatBoxContent>(t1: broadcasterId as NSString, t2: NSNumber(value:broadcastType), t3: content))
            
            if self.delegate != nil {
                DispatchQueue.global(qos: .default).async {
                    var spker: IOrayUser?
                    var audience: IOrayUnit?
                    self.clientGlobalCache!.getSpeakerOut(&spker, withAudienceOut: &audience, fromSpeakerId: broadcasterId, fromAudienceId: groupId, userFlag: false)
                    self.delegate!.unhandleMessageOccuredWithUnit?(unit: audience!, speaker: spker!, chatRecordMsg: content, unreadCount: cache.count)
                }
            }
            
        }
    }
    
    @objc(pushOrgMessageByBroadcasterID:inOrg:broadcastType:content:) public func pushOrgMessageByBroadcasterID(broadcasterId: String, orgId: String, broadcastType:Int32, content:ChatBoxContent) {
        notifySupporter?.playAudioAsyn()
        if !notifySupporter!.needTwinkle4Org(orgId: orgId) {
            self.message4OrgByBroad(broadcasterId: broadcasterId, orgId: orgId, broadcastType: broadcastType, content: content)
        }
        else {
            let cache: UnhandleGroupMessageBox<NSString, NSNumber, ChatBoxContent>? = self.clientGlobalCache!.getRecentEntityBy(unitId: orgId, unitType: .Org).cachedMessageBox as? UnhandleGroupMessageBox<NSString, NSNumber, ChatBoxContent>
            
            if cache  != nil {
                cache!.addMessageObject(OrayParameter3<NSString, NSNumber, ChatBoxContent>(t1: broadcasterId as NSString, t2: NSNumber(value: broadcastType), t3: content))
                
                if self.delegate != nil {
                    var spker: IOrayUser?
                    var audience: IOrayUnit?
                    self.clientGlobalCache!.getSpeakerOut(&spker, withAudienceOut: &audience, fromSpeakerId: broadcasterId, fromAudienceId: orgId, userFlag: false)
                    DispatchQueue.global(qos: .default).async {
                        self.delegate!.unhandleMessageOccuredWithUnit?(unit: audience!, speaker: spker!, chatRecordMsg: content, unreadCount: cache!.count)
                    }
                }
            }
        }
    }
    
    @objc(pickoutFriendMessageByUserID:) public func pickoutFriendMessageByUserID(userId: String) {
        let friendMessageQueue: UnhandleFriendMessageBox<NSNumber, NSNumber, NSNumber, ChatBoxContent>? = self.clientGlobalCache!.getRecentEntityBy(unitId: userId, unitType: .User).cachedMessageBox as? UnhandleFriendMessageBox<NSNumber, NSNumber, NSNumber, ChatBoxContent>
        
        if friendMessageQueue != nil {
            let msgList: Array<OrayParameter4<NSNumber, NSNumber, NSNumber, ChatBoxContent>> = friendMessageQueue!.removeMessageObjectsFromList()
            
            for it in msgList {
                if it.arg2.intValue == self.talkBaseInfoTypes!.fileSendingRequest {
                    self .message4UserForFile(senderUserId: userId, echoFlag: it.arg1.boolValue, informationType: it.arg2.int32Value, clientType: ClientTypeEnum(it.arg3.int32Value), content: it.arg4)
                }
                else if it.arg2.intValue == self.talkBaseInfoTypes!.audioMessage {
                    self.message4UserForAudioMessage(senderUserId: userId, echoFlag: it.arg1.boolValue, informationType: it.arg2.int32Value, clientType: ClientTypeEnum(it.arg3.int32Value), audioMessage: it.arg4)
                }
                else if it.arg2.intValue == self.talkBaseInfoTypes!.recieveOfflineMessage {
                    self.message4UserBySource(sourceUserID: userId, echoFlag: it.arg1.boolValue, informationType: it.arg2.int32Value, clientType: ClientTypeEnum(it.arg3.int32Value), content: it.arg4)
                }
                else {
                    self.message4UserBySource(sourceUserID: userId, echoFlag: it.arg1.boolValue, informationType: it.arg2.int32Value, clientType: ClientTypeEnum(it.arg3.int32Value), content: it.arg4)
                }
            }
            
            if self.delegate != nil {
                DispatchQueue.global(qos: .default).async {
                    self.delegate!.unhandleMessagePickedOutWithUserID?(userID: userId, unitType: .User)
                }
            }
        }
    }
    
    @objc(pickoutGroupMessageByGroupID:) public func pickoutGroupMessageByGroupID(groupId: String) {
        let groupMessageQueue: UnhandleGroupMessageBox<NSString, NSNumber, ChatBoxContent>? = self.clientGlobalCache!.getRecentEntityBy(unitId: groupId, unitType: .Group).cachedMessageBox as? UnhandleGroupMessageBox<NSString, NSNumber, ChatBoxContent>
        if groupMessageQueue != nil {
            let msgList: Array<OrayParameter3<NSString, NSNumber, ChatBoxContent>> = groupMessageQueue!.removeMessageObjectsFromList()
            
            for it in msgList {
                self.message4GroupByBroad(broadcasterId: it.arg1 as String, groupId: groupId, broadcastType: it.arg2.int32Value, content: it.arg3, offlineMessageType: it.arg3.getInformationType4OfflineMsg())
            }
            
            if self.delegate != nil {
                DispatchQueue.global(qos: .default).async {
                    self.delegate!.unhandleMessagePickedOutWithUserID?(userID: groupId, unitType: .Group)
                }
            }
        }
    }
    
    private func message4UserForAudioMessage(senderUserId: String, echoFlag:Bool, informationType: Int32, clientType:ClientTypeEnum, audioMessage:ChatBoxContent) {
        if informationType == self.talkBaseInfoTypes!.audioMessage {
            self.clientOutter!.onRecieveAudioMessageFromUser(senderUserId: senderUserId, ctype: clientType, auidoContent: audioMessage as! AudioChatBoxContent, isEcho: echoFlag)
        }
    }

    
    private func message4UserForFile(senderUserId: String, echoFlag:Bool, informationType: Int32, clientType:ClientTypeEnum, content:ChatBoxContent) {
        if informationType == self.talkBaseInfoTypes!.fileSendingRequest {
            let fileChatBox: FileChatBoxContent = content as! FileChatBoxContent
            if fileChatBox.fileInfo?.fileTransferStatus != .FailedAccept {
                self.clientOutter!.onSendingFileRequestReceivedFromUser(senderUserId: senderUserId, clientType: clientType, data: fileChatBox, isEcho: echoFlag)
            }
            else {
                let project: TransferingProject = TransferingProject(projectID: fileChatBox.fileInfo!.projectId, originFilePath: fileChatBox.fileInfo!.fileName, originFileLastUpdateTime: nil, accepter:self.resourceCenter!.currentUserID, sender: senderUserId, fileSize: fileChatBox.fileInfo!.fileSize, sendIndicator: false, withComments: nil)
                
                self.clientOutter!.onFileDistrupptedOnAcceptFromUser(speakerId: senderUserId, audienceId: self.resourceCenter!.currentUserID, project: project, distrupptedType: fileChatBox.fileInfo!.disrupptedType)
            }
        }
    }

    
    private func message4OrgByBroad(broadcasterId: String, orgId: String, broadcastType: Int32, content: ChatBoxContent) {
        if broadcastType == self.talkBaseInfoTypes!.orgChat {
            self.clientOutter!.onOrgChatMessageReceivedBy(broadcasterID: broadcasterId, orgID: orgId, content: content)
            return
        }
        
        if broadcastType == self.talkBaseInfoTypes!.recieveOfflineMessage {
            self.clientOutter!.onOrgChatMessageReceivedBy(broadcasterID: broadcasterId, orgID: orgId, content: content)
            return
        }
    }
    
    private func message4GroupByBroad(broadcasterId: String, groupId: String, broadcastType:Int32, content:ChatBoxContent, offlineMessageType:Int32) {
        if broadcastType == self.talkBaseInfoTypes!.groupChat {
            clientOutter!.onGroupChatMessageReceivedBy(broadcasterID: broadcasterId, groupId: groupId, content: content)
            return
        }
        
        if broadcastType == self.talkBaseInfoTypes!.recieveOfflineMessage {
            if offlineMessageType == self.talkBaseInfoTypes!.groupChat {
                self.clientOutter!.onGroupChatMessageReceivedBy(broadcasterID: broadcasterId, groupId: groupId, content: content)
            }
        }
    }

    
    private func message4UserBySource(sourceUserID: String, echoFlag:Bool, informationType: Int32, clientType:ClientTypeEnum, content:ChatBoxContent) {
        if informationType == talkBaseInfoTypes?.chat {
            if echoFlag {
                clientOutter?.onChatMessageEchoReceivedFromClientType(cType: clientType, sourceUserId: sourceUserID, content: content)
            }
            else {
                clientOutter?.onChatMessageReceivedBy(sourceUserId: sourceUserID, chatContext: content)
            }
        }
        
        if informationType == talkBaseInfoTypes?.recieveOfflineMessage {
            if echoFlag {
                clientOutter?.onChatMessageEchoReceivedFromClientType(cType: clientType, sourceUserId: sourceUserID, content: content)
            }
            else {
                clientOutter?.onChatMessageReceivedBy(sourceUserId: sourceUserID, chatContext: content)
            }
        }
        
        if informationType == talkBaseInfoTypes?.snapchat {
            if echoFlag {
                clientOutter?.onChatMessageEchoReceivedFromClientType(cType: clientType, sourceUserId: sourceUserID, content: content)
            }
            else {
                clientOutter?.onSnapchatReadBy(sourceUserID: sourceUserID, snapchatRead: content as! SnapChatReadBoxContent)
            }
        }
        
        if informationType == talkBaseInfoTypes?.friendAddedNotify {
            return
        }
        
        if informationType == talkBaseInfoTypes?.offlineFileResultNotify {
            
        }
    }

}

