//
//  IClientOutter.swift
//  TalkBase
//
//  Created by Lawrence Zhang on 2021/5/28.
//

import Foundation
import ESFramework_M
import OMCSFramework
import TalkCommon

@objc public protocol IClientOutterDelegate {
    @objc optional func networkUnavailability()
    @objc(relogonCompletedWithResponse:) optional func relogonCompletedWithResponse(response: LogonResponse)
    @objc(beingPushedOut) optional func beingPushedOut()
    
    @objc(socketDisconnected) optional func socketDisconnected()
    @objc(connectionInterrupted) optional func connectionInterrupted()
    @objc(connectionRebuildStart) optional func connectionRebuildStart()
    @objc(sendingFileRequestReceivedFromUser:clientType:echoFlag:fileInfo:) optional func sendingFileRequestReceivedFromUser(userId:String, clientType:ClientTypeEnum, echoFlag:Bool, fileInfo:FileChatBoxContent)
    @objc(fileTransDistrupptedOnAcceptFromPrj:type:) optional func fileTransDistrupptedOnAcceptFromPrj(project:TransferingProject, type:FileTransDisrupttedType)
    @objc(fileTransDistrupptedOnSendFromPrj:type:) optional func fileTransDistrupptedOnSendFromPrj(project: TransferingProject, type:FileTransDisrupttedType)
    @objc(fileAcceptTransCompletedFromProject:) optional func fileAcceptTransCompletedFromProject(project:TransferingProject)
    @objc(fileSendTransCompletedFromProject:) optional func fileSendTransCompletedFromProject(project:TransferingProject)
    @objc(fileAcceptTransStartFromProject:) optional func fileAcceptTransStartFromProject(project:TransferingProject)
    @objc(fileSendTransStartFromProject:) optional func fileSendTransStartFromProject(project:TransferingProject)

    @objc(audioMessageRecievedFromUser:clientType:echoFlag:audioContent:) optional func audioMessageRecievedFromUser(userId:String, clientType:ClientTypeEnum, echoFlag:Bool, audioContent:AudioChatBoxContent)
    /// <summary>
    /// 当与某个Unit最后交谈记录发生变化时，触发此事件。（在触发此事件之前，已经为目标Unit的LastWordsRecord属性赋值）
    /// 1.当发送消息给好友或群后；2.在GroupChatMessageReceived或FriendChatMessageReceived之后触发。
    /// </summary>
    @objc(lastWordsChangedWithSpeaker:audience:lastWordsChanged:) optional func lastWordsChangedWithSpeaker(spkeaer: IOrayUser,  audience:IOrayUnit, lastWordsChanged:LastWordsRecord)
    /// <summary>
    /// 当接收到对方的正在输入的通知时，触发此事件。参数：sourceUserID
    /// </summary>
    @objc(inputingNofifyReceived:) optional func inputingNofifyReceived(sourceUserID: String)

    /// <summary>
    /// 当接收到对方的抖屏时，触发此事件。参数：sourceUserID
    /// </summary>
    @objc(vibrationReceived:) optional func vibrationReceived(sourceUserID: String)

    /// <summary>
    /// 当接收到对方关于视频/语音/远程协助的沟通信息时，触发此事件。参数：sourceUserID - CommunicateMediaType - CommunicateType - tag
    /// </summary>
    
    @objc(mediaCommunicateReceived:mediaType:communicateType:tag:handleOnDeviceType:) optional func mediaCommunicateReceived(sourceUserID: String, mediaType:CommunicateMediaType, communicateType:CommunicateType, tag:String, handleOnDeviceType:ClientTypeEnum)
    /// <summary>
    /// 被对方添加为好友，参数：sourceUserID。（托盘闪动点击后触发。在触发此事件之前，已经将好友添加到本地缓存。）
    /// </summary>
    @objc(friendAdded:) optional func friendAdded(sourceUserID: String)

    /// <summary>
    /// 当接收到群聊天消息时，触发此事件。参数：broadcasterID - groupID - content - offlineMsgOccurTime。（在触发此事件之前，已经消息添加到本地聊天记录。）
    /// </summary>
    @objc(groupChatMessageReceived:withGroupID:withContent:) optional func groupChatMessageReceived(broadcasterID: String, groupID: String, content: ChatBoxContent)

    @objc(ban4UserInGroup:operator:banTime:comment:) optional func ban4UserInGroup(groupId: String, operatorId: String, banTimeMinutes:Double, comment: String)
    
    @objc(groupBan4AllUsersInGroup:comment:) optional func groupBan4AllUsersInGroup(groupId:String, comment: String)
    @objc(removeBan4AllUsersInGroup:) optional func removeBan4AllUsersInGroup(groupId:String)
    @objc(removeBan4UserInGroup:) optional func removeBan4UserInGroup(groupId: String)
    /// <summary>
    /// 当接收到组织聊天消息时，触发此事件。参数：broadcasterID - OrgID - content - offlineMsgOccurTime。（在触发此事件之前，已经消息添加到本地聊天记录。）
    /// </summary>

    @objc(orgChatMessageReceived:withOrg:withContent:withDate:) optional func orgChatMessageReceived(broadcasterID: String, orgID: String, content: ChatBoxContent, offlineMsgOccurTime: Date)
    /// <summary>
    /// 当接收到对方的聊天消息时，触发此事件。参数：sourceUserID - content - offlineMsgOccurTime。（在触发此事件之前，已经消息添加到本地聊天记录。）
    /// </summary>

    @objc(friendChateMessageReceived:withContent:) optional func friendChateMessageReceived(sourceUserID: String, content: ChatBoxContent)

    @objc(friendSnapChateMessageReceived:withContent:) optional func friendSnapChateMessageReceived(sourceUserID: String, content: SnapChatMessageBoxContent)

    @objc(friendSnapchatRead:withContent:) optional func friendSnapchatRead(sourceUserID: String, content: SnapChatReadBoxContent)

    @objc(userStateChanged:) optional func userStateChanged(state: UserFunctionState)

    /// <summary>
    /// 当接收到对方对我发给他的离线文件的处理结果后，触发此事件，参数：sourceUserID - fileName - accept 。
    /// </summary>
    @objc(offlineFileResultReceived:fileName:acceptIndicator:) optional func offlineFileResultReceived(sourceUserID: String, fileName: String, acceptIndicator:Bool)

    /// <summary>
    /// 当收到系统消息时，触发此事件。参数：senderID, receiverUnitID, sysMsgType, info, useOfflineMessageMode - offlineMsgOccurTime。
    /// </summary>

    @objc(systemMessageReceived:toReceiver:msgType:info:offlineMode:withDate:) optional func systemMessageReceived(senderID: String, receiverUnitID: String, sysMsgType:Int, info:Data, offlineMode:Bool, offlineMsgOccurTime: Date)

    /// <summary>
    /// 当收到系统消息时，触发此事件。参数：senderID, orgID, sysMsgType, info, useOfflineMessageMode - offlineMsgOccurTime。
    /// </summary>
    @objc(systemMessageInOrgReceived:toOrg:msgType:info:offlineMode:withDate:) optional func systemMessageInOrgReceived(senderID: String, orgID: String, sysMsgType: Int, info: Data, useOfflineMessageMode: Bool, offlineMsgOccurTime: Date)
    @objc(echoMessageReceivedFromClientType:sourceUserId:meidaType:communicateType:tag:) optional func echoMessageReceivedFromClientType(cType:ClientTypeEnum, sourceUserId: String, meidaType:CommunicateMediaType, communicateType:CommunicateType, tag:String)
    @objc(echoChatMessageReceivedFromClientType:sourceUserId:content:) optional func echoChatMessageReceivedFromClientType(cType:ClientTypeEnum, sourceUserId: String, content:ChatBoxContent)
}


@objc public protocol IClientOutter {
    @objc(delegates) var delegates: Array<IClientOutterDelegate>? {
        get
        set
    }
    
    @objc(setLastWordsRecordToUnitBySpeakUserId:toAudience:chatContent:chatType:unitType:triggerRecentUI:) func setLastWordsRecordToUnitBySpeakUserId(speakerUserId: String, audienceId: String, chatContent:ChatBoxContent?, chatType:ChatMessageType, unitType:OrayUnitType, triggerRecentUI:Bool)
    
    @objc(sendAcceptFileRequestToUser:fileName:) func sendAcceptFileRequestToUser(projectId: String, fileName: String)
    @objc(forwardFileToOnlineUser:fileInfoModel:) func forwardFileToOnlineUser(destUserId: String, fileInfoModel:UIFileTransferRecordModel) -> FileChatBoxContent?
    @objc(forwardFileToOfflineUser:fileInfoModel:) func forwardFileToOfflineUser(destUserId: String, fileInfoModel:UIFileTransferRecordModel) -> FileChatBoxContent?
    @objc(sendMediaCommunicateToUser:mediaType:communicateType:tag:clientType:) func sendMediaCommunicateToUser(destUserId: String, mediaType:CommunicateMediaType, communicateType:CommunicateType, tag:String?, clientType:ClientTypeEnum)
    @objc(snapchatMessageRead:messageCreateID:) func snapchatMessageRead(messageID: String, messageCreateID:String)
    @objc(handleAddFriendRequestFromRequestId:accepterId:accepterCatalogName:requesterCatalogName:agreeFlag:) func handleAddFriendRequestFromRequestId(requestId: String, accepterId:String, accepterCatalogName:String, requesterCatalogName:String, agreeFlag:Bool)
    @objc(handleAddGroupRequestFromRequesterId:group:agreeFlag:) func handleAddGroupRequestFromRequesterId(requesterId: String, groupId: String, agreeFlag:Bool)
    @objc(getAddGroupPage) func getAddGroupPage()
    @objc(requestAddGroup:comment:) func requestAddGroup(groupId: String, comment: String)
    @objc(checkBan4CurrentUserInGroup:) func checkBan4CurrentUserInGroup(groupId: String)
    @objc(asyncSaveChatMessageRecordFromSource:toUnitId:chatContent:unitType:) func asyncSaveChatMessageRecordFromSource(spkerId: String, unitId: String, chatContent:ChatBoxContent, unitType:OrayUnitType)
    
    /// <summary>
    /// 发送聊天消息。（并插入本地聊天记录）
    /// </summary>
    @objc(sendChatMessageToUser:content:callback:) func sendChatMessageToUser(destUserID: String, msg: ChatBoxContent, callback: @escaping ResultHandler)
    
    
    /// <summary>
    /// 发送悄悄话消息。（并插入本地聊天记录）
    /// </summary>
  //  @objc(sendSnapChatMessageToUser:content:callback:) func sendSnapChatMessageToUser(destUserID: String, msg:SnapChatMessageBoxContent, callback:@escaping ResultHandler)
    
    /// <summary>
    /// 发送群聊天消息。（并插入本地聊天记录）
    /// </summary>
    @objc(sendGroupChatMessageToGroup:content:atMemberIds:callback:) func sendGroupChatMessageToGroup(groupID: String, msg:ChatBoxContent, memberIds: String, callback: @escaping ResultHandler)
    
    /// <summary>
    /// 发送组织聊天消息，只有目标组织节点下的直接用户可以收到该消息。（并插入本地聊天记录）
    /// </summary>
    @objc(sendOrgChatMessageToOrg:content:callback:) func sendOrgChatMessageToOrg(orgID: String, msg: Data, callback:@escaping ResultHandler)
    @objc(sendAudioMessageToUnit:audioMessage:unitType:) func sendAudioMessageToUnit(targetUnitId: String, audioMessage: AudioMessage, unitType:OrayUnitType)
    
    /// <summary>
    /// 发送振动提醒。
    /// </summary>
    @objc(sendVibrationToUser:) func sendVibrationToUser(destUserID: String)
    
    @objc(sendInputingNotifyToUser:) func sendInputingNotifyToUser(destUserID: String)
    @objc(removeGroupBan:) func removeGroupBan(groupId: String)
    /// <summary>
    /// 添加好友。如果服务器返回成功，则将其资料添加到本地缓存。
    /// </summary>
    @objc(addFriend:withCatlog:) func addFriend(friendID: String, catalogName: String) -> AddFriendResult
    /// <summary>
    /// 删除好友。（修改本地个人资料，从缓存中移除用户，向服务器发送通知）
    /// </summary>
    @objc(removeFriend:) func removeFriend(friendID: String)
    /// <summary>
    /// 查询服务器自己是否位于对方的黑名单中？
    /// </summary>
    @objc(isInHisBlackListFromUser:) func isInHisBlackListFromUser(destUserID: String) -> Bool
    
    /// <summary>
    /// 将好友从一个分组移动到另一个分组。（修改本地个人资料，向服务器发送通知）
    /// </summary>
    @objc(moveFriendCatalog:from:to:) func moveFriendCatalog(friendID: String, oldCatalog: String, newCatalog: String)
    
    @objc(requestAddFriendWithAccepterId:withComment:catalogName:) func requestAddFriendWithAccepterId(accepterId: String, comment: String, requesterCatalogName: String)
    @objc(getAddFriendPage) func getAddFriendPage()
    
    /// <summary>
    /// 删除一个分组。（修改本地个人资料，向服务器发送通知）
    /// </summary>
    @objc(removeFriendCatalog:) func removeFriendCatalog(catalog: String)
    /// <summary>
    /// 修改分组名称。（修改本地个人资料，向服务器发送通知）
    /// </summary>
    @objc(changeFriendCatalogName:to:mergeIndicator:) func changeFriendCatalogName(oldName: String, newName: String, mergeIndicator:Bool)

    /// <summary>
    /// 添加分组。（修改本地个人资料，向服务器发送通知）
    /// </summary>
    @objc(addFriendCatalog:) func addFriendCatalog(catalog: String)

    @objc(setGroupBan4UserInGroup:dest:comment:banTime:) func setGroupBan4UserInGroup(groupId: String, destUserId: String, comment: String, banTimeMins:Double)
    
    @objc(setAllUserBanInGroup:) func setAllUserBanInGroup(groupId: String)
    
    @objc(removeBanUserInGroup:dest:) func removeBanUserInGroup(groupId:String, destUserId: String)
    @objc(checkGroupBanStatusInGroup:) func checkGroupBanStatusInGroup(groupId: String) -> Bool
    /// <summary>
    /// 创建组。如果创建成功，则将组添加到本地缓存中。
    /// </summary>
    @objc(createGroup:withName:withAnnounce:withMembers:withIsPrivate:) func createGroup(groupID: String, groupName:String, announce: String, members: Array<String>, isPriave: Bool) -> CreateGroupResult
    
    /// <summary>
    /// 创建组（如：群、讨论组、语音聊天室、视频会议 等）。如果创建成功，则将组添加到本地缓存中。
    /// </summary>
    @objc(createGroup:withGroupID:withName:withAnnounce:withMembers:withIsPrivate:) func createGroup(gType:OrayGroupType, groupId: String, groupName: String, announce:String,members: Array<String>, isPriave: Bool) -> CreateGroupResult
    
    
    
    /// <summary>
    /// 加入组。如果加入成功，则将从服务器加载组资料，本地缓存。
    /// </summary>
    @objc(joinGroupFromGroupID:) func joinGroupFromGroupID(groupID: String) -> JoinGroupResult
    
    
    
    /// <summary>
    /// 退出组。（向服务器发送通知，从当前缓存中移除目标组，从个人资料中删除组）
    /// </summary>
    @objc(quitGroup:) func quitGroup(groupID: String)
    
    
    
    /// <summary>
    /// 删除组。（向服务器发送通知，从当前缓存中移除目标组，从个人资料中删除组）
    /// </summary>
    @objc(deleteGroup:operatorId:) func deleteGroup(groupID: String, operatorId: String)
    
    
    
    /// <summary>
    /// 修改组资料。（向服务器发送通知，修改当前缓存中的目标组资料）
    /// </summary>
    @objc(changeGroupInfo:withName:withAnnounce:) func changeGroupInfo(groupID: String, groupName: String, announce: String)
    
    /// <summary>
    /// 修改组成员。（向服务器发送通知，修改当前缓存中的目标组资料）
    /// </summary>
    @objc(changeGroupMembers:members:) func changeGroupMembers(groupID: String, members: Array<String>)
    
    /// <summary>
    /// 添加一个组织结构节点（比如部门）。（将信息提交到服务器，然后修改缓存中组织结构资料。如果操作成功，其它在线客户端会触发ClientGlobalCache.Organization的OrgItemAdded事件）
    /// </summary>
    /// <param name="item">节点item。如果item的ID为null，表示由系统自动分配ID（时间串），并通过返回值返回。</param>
    @objc(addOrgItem:) func addOrgItem(item: IOrayOrgItem) -> String

    @objc(updateOrgItem:) func updateOrgItem(item: IOrayOrgItem)
    
    /// <summary>
    /// 删除某个组织结构节点（前提：该节点下无任何用户和下级节点，否则删除会失败）。（将信息提交到服务器，然后修改缓存中组织结构资料。如果操作成功，其它在线客户端会触发ClientGlobalCache.Organization的OrgItemDeleted事件）
    /// </summary>
    /// <param name="orgID">节点的ID</param>
    @objc(deleteOrgItem:) func deleteOrgItem(orgID: String)
    
    /// <summary>
    /// 发送系统消息给某个用户或群组。（接收方将触发SystemMessageReceived事件）
    /// </summary>
    /// <param name="receiverUnitID">接收者的ID，可以为UserID或GroupID。如果为null，表示发送给所有用户。</param>
    /// <param name="sysMsgType">系统消息类型</param>
    /// <param name="content">系统消息的内容</param>
    /// <param name="useOfflineMessageMode">如果某接收者不在线，是否将其转化为离线消息。</param>
    @objc(sendSystemMessageToUnit:msgType:content:offlineMode:) func sendSystemMessageToUnit(receiverUnitID: String, sysMsgType: Int, content:Data, offlineMode: Bool)

    /// <summary>
    /// 发送系统消息给某个组织节点下的用户。（接收方将触发SystemMessageInOrgReceived事件）
    /// </summary>
    /// <param name="orgID">组织节点的ID。</param>
    /// <param name="containsChildOrg">消息是否也发送给目标节点下的子节点下的用户？</param>
    /// <param name="sysMsgType">系统消息类型</param>
    /// <param name="content">系统消息的内容</param>
    /// <param name="useOfflineMessageMode">如果某接收者不在线，是否将其转化为离线消息。</param>
    @objc(sendSystemMessageInOrg:containsChild:msgType:content:offlineMode:) func sendSystemMessageInOrg(orgID: String, containsChild:Bool, sysMsgType: Int, content:Data, offlineMode:Bool)
    

    /// <summary>
    /// 修改当前状态。（修改缓存中自己的状态，向服务器发送通知）
    /// </summary>
    @objc(changeMyStatus:) func changeMyStatus(status: OrayUserStatus)
    
    /// <summary>
       /// 修改密码。
       /// </summary>
    @objc(changeMyPassword:newPwd:) func changeMyPassword(oldPwdMD5: String, newPwdMD5: String) -> ChangePasswordResult
    
    
    
    /// <summary>
    /// 修改个人基础资料（将修改个人信息的版本号）。（将信息提交到服务器，然后修改缓存中自己的资料）
    /// </summary>
    @objc(changeMyBaseInfo:signature:depart:) func changeMyBaseInfo(username: String, signature:String, department: String)

    
    /// <summary>
    /// 修改自己的头像（将修改个人信息的版本号）。（将信息提交到服务器，然后修改缓存中自己的资料）
    /// </summary>
    @objc(changeMyHeadImage:image:callback:) func changeMyHeadImage(defaultHeadImageIndex: Int, customizedHeadImage: Data, callback: @escaping ResultHandler)
    
    
    /// <summary>
    /// 修改自己的业务信息（可能会影响到个人信息的版本号）。（将信息提交到服务器，然后修改缓存中自己的资料，缓存将触发MyBusinessInfoChanged事件。）
    /// </summary>
    /// <param name="key">业务信息项Key</param>
    /// <param name="info">业务信息数据</param>
    /// <param name="notifyContacts">是否将变化告知我的联系人。（联系人一方的缓存将触发UserBusinessInfoChanged事件）</param>
    /// <param name="increaseVersion">是否增加版本号</param>
    @objc(changeMyBusinessInfo:info:notifyContacts:increaseVersion:) func changeMyBusinessInfo(key: String, info:Data, notifyContacts:Bool, increaseVersion: Bool)

    /// <summary>
    /// 修改自己的业务信息（可能会影响到个人信息的版本号）。（将信息提交到服务器，然后修改缓存中自己的资料，缓存将触发MyBusinessInfoChanged事件。）
    /// </summary>
    /// <param name="businessInfo">Key:业务信息项 ,Value:业务信息数据</param>
    /// <param name="notifyContacts">是否将变化告知我的联系人。（联系人一方的缓存将触发UserBusinessInfoChanged事件）</param>
    /// <param name="increaseVersion">是否增加版本号</param>
    @objc(changeMyBusinessInfo:notifyContacts:increaseVersion:) func changeMyBusinessInfo(businessInfo: Dictionary<String, Data>, notifyContacts:Bool, increaseVersion:Bool)
    
    /// <summary>
    /// 请求离线消息（包括好友聊天消息、系统消息）。如果有离线消息，随后将触发OfflineChatMessageReceived事件。
    /// </summary>
    @objc(requestOfflineMessage) func requestOfflineMessage()

    
    /// <summary>
    /// 请求离线文件。如果有离线文件，随后将触发OfflineFileResultReceived事件。
    /// </summary>

    @objc(requestOfflineFile) func requestOfflineFile()
    
    
    
    /// <summary>
    /// 增加或更新好友/群备注。如果commentName为null或String.Empty，则表示取消备注。（向服务器发送通知、修改本地自己的个人资料，修改缓存中对应Unit的CommentName字段）
    /// </summary>
    @objc(changeUnitCommentName:commentName:) func changeUnitCommentName(unitID: String, commentName: String)
    
    
    
    /// <summary>
    /// 彻底删除用户（将信息提交到服务器，然后从好友中移除、从群中移除、从缓存中移除、从DB中移除）。
    /// </summary>
    @objc(deleteUser:) func deleteUser(userID: String) -> Bool
    
    
    
    /// <summary>
    /// 查看服务器上是否有目标用户资料的最新版本，如果有，则同步到本地。（如果有更新，本地缓存将触发UserBusinessInfoChanged事件）
    /// </summary>
    @objc(syncUserBaseInfoByID:) func syncUserBaseInfoByID(userID: String)

        
    /// <summary>
    /// [后台运行]查看服务器上是否有目标用户资料的最新版本，如果有，则同步到本地。（如果有更新，本地缓存将触发UserBusinessInfoChanged事件）
    /// </summary>
    @objc(syncUserBaseInfoInBackgroundByID:) func syncUserBaseInfoInBackgroundByID(userID: String)
    
    @objc(findUser:) func findUser(idOrName: String) -> Array<IOrayUser>
    
    @objc(findGroup:) func findGroup(idOrName: String) -> Array<IOrayGroup>
    
    @objc(getUserPhone:) func getUserPhone(userID: String) -> String
    @objc(sendSmsCode:smsCodeType:) func sendSmsCode(phone: String, smsCodeType:SmsCodeCommand) -> Bool
    
    @objc(getSmsCode:) func getSmsCodeByPhone(phone: String) -> String
    
    @objc(changeMyPhone:) func changeMyPhone(phoneNumber: String) -> ChangeMyPhoneResult

    @objc(createGroupID) func createGroupID() -> String
    @objc(resetPassword:) func resetPassword(contract: ResetPasswordContract) -> Int
}
