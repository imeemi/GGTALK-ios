//
//  Protocols.swift
//  ESFrameworkBoots
//
//  Created by Lawrence Zhang on 2020/12/24.
//  Copyright © 2020 Lawrence Zhang. All rights reserved.
//

import Foundation
import ESFramework_M
import ESFrameworkBoots_M
import UIKit
import TalkCommon
@objc public protocol ILastWordsComputer {
    @objc(getLastWords:) func getLastWords(unit: IOrayUnit) -> String
    @objc(getLastWordsByRecentUnitEntity:) func getLastWordsByRecentUnitEntity(recent: OrayRecentEntity) -> String
    @objc(getLastWordsWithSpeaker:audience:withLastWords:) func getLastWordsWithSpeaker(speaker: IOrayUser, audience: IOrayUnit, lastWords: LastWordsRecord) -> String
    @objc(getLastWordRealTimeByUnit:audience:record:) func getLastWordRealTimeByUnit(speakerUser: IOrayUser, audience: IOrayUnit, record: ChatBoxContent) -> String
    //@objc(getLastWordRealTimeByUnit:snapchatrecord:chatType:) func getLastWordRealTimeByUnit(speakerUser: IOrayUser, record: SnapChatMessageBoxContent, type: ChatMessageType) -> String
  
}
@objc public protocol IOrayUnit {
    @objc var ID: String { get }
    @objc var name: String { get set }
    @objc var version: Int32 { get set }
    @objc var unitType: OrayUnitType {get}
    @objc var isUser: Bool {get}
    @objc var commentName: String? {get set}
    @objc var displayName: String {get}
    @objc var lastWordsRecord: LastWordsRecord?{get set}
    @objc(replaceOldUnit:) func replaceOldUnit(old: IOrayUnit)
    @objc(updateBusinessInfo:) func updateBusinessInfo(businessInfo: Dictionary<String, Data>)
    @objc func getIdName() -> OrayParameter<NSString, NSString>
}

@objc public protocol IOrayGroup: IOrayUnit {
    @objc var groupType: OrayGroupType {get}
    @objc var creatorId: String {get}
    @objc var isPrivate: Bool {get}
    @objc var createTime: Date? {get set}
    @objc var memberList: [String] {get}
    @objc(addMember:) func addMember(userId: String)
    @objc(removeMember:) func removeMember(userId: String)
    @objc var announce: String {get set}
    @objc(changeMember:) func changeMember(members: [String])
}

@objc public protocol IOrayOrgInfoProviderEvent {
    @objc(orgItemAdded:) optional func orgItemAdded(addedItem: AnyObject)
    @objc(orgItemChanged:) optional func orgItemChanged(changedItem: AnyObject)
    @objc(orgItemDeleted:) optional func orgItemDeleted(deletedItemName: String)
}

/// <summary>
/// 组织结构信息提供者接口。
/// </summary>
@objc public protocol IOrayOrgInfoProvider {
    @objc(getInfoById:) func getInfoById(itemId: String) -> AnyObject?
    @objc func getItems() -> [AnyObject]?
    @objc(getOrgNameById:) func getOrgNameById(orgId: String) -> String?
    @objc var orgInfoProviderEvent: [IOrayOrgInfoProviderEvent] {get set}
    @objc var version: Int32 {get set}
}


@objc public protocol IChatRecordGetter {
    /// <summary>
    /// 获取一页与好友的聊天记录。
    /// </summary>
    /// <param name="timeScope">日期范围</param>
    /// <param name="myID">自己的UserID</param>
    /// <param name="friendID">好友的ID</param>
    /// <param name="pageSize">页大小</param>
    /// <param name="pageIndex">页索引</param>
    /// <returns>聊天记录页</returns>
    @objc(getChatMessageRecordScope:myId:friendId:pageSize:pageIndex:) func getChatMessageRecord(timeScope: ChatRecordTimeScope, myId: String, friendId: String, pageSize: Int32, pageIndex: Int32) -> ChatRecordPage
    /// <summary>
    /// 获取一页群聊天记录。
    /// </summary>
    /// <param name="timeScope">日期范围</param>
    /// <param name="groupID">群ID</param>
    /// <param name="pageSize">页大小</param>
    /// <param name="pageIndex">页索引</param>
    /// <returns>聊天记录页</returns>
    @objc(getGroupChatRecordPageScope:groupId:pageSize:pageIndex:) func getGroupChatRecordPage(timeScope: ChatRecordTimeScope, groupId: String, pageSize: Int32, pageIndex: Int32) -> ChatRecordPage
    
    ///// <summary>
    ///// 获取与目标好友的最后一条聊天记录。
    ///// </summary>
    @objc(getLastFriendRecord:forFriend:) func getLastFriendRecord(myId: String, friendId: String) -> ChatMessageRecord?
    
    @objc(getLastGroupRecordFromGroup:) func getLastGroupRecordFromGroup(groupId: String) -> ChatMessageRecord?
    
}

@objc public protocol IChatRecordPersister: IChatRecordGetter {
    @objc(insertChatMessageRecord:) func insertChatMessageRecord(record: ChatMessageRecord)
    @objc(deleteAsyncChatRecordWithMyId:friendId:) func deleteChatRecordAsync(myId: String, friendId: String)
    @objc(deleteAsyncGroupChatRecordInGroup:) func deleteGroupChatRecordAsync(groupId: String)
    @objc(getFriendChatMessageRecordBySpeakerId:audienceId:unitType:skipCount:fetchCount:) func getFriendChatMessageRecordBySpeakerId(speakId: String, audienceId: String, unitType: OrayUnitType, skipCount: Int32, fetchCount: Int32) -> [ChatMessageRecord]
    @objc(getChatMessageRecodeByType:unitFlag:speakerId:audienceId:prjId:fileName:) func getChatMessageRecodeByType(messageType: ChatMessageType, unitType: OrayUnitType, speakerId: String, audienceId: String, projectId: String, fileName: String) -> ChatMessageRecord?
    @objc(deleteSnapChatMessageById:) func deleteSnapChatMessageById(messageId: String)
    @objc(updateFileChatMessageRecord:) func updateFileChatMessageRecord(record: ChatMessageRecord)
    
    @objc(updateFileChatMessageRecord:status:unitType:audienceId:speakerId:block:) func updateFileChatMessageRecord(transferPrj: TransferingProject, stauts: FileTransferStatus, unitType: OrayUnitType, audienceId: String, speakerId: String, block: ((_ fileChatBoxContent: AnyObject) -> Void)?)
    @objc func clearAllChatRecord()
    
    @objc(deleteGroupChatRecordForGroupId:) func deleteGroupChatRecordByGroupId(groupId: String)
    @objc(deleteChatRecordForSpeakerId:friendId:) func deleteChatRecordBySpeakerId(speakerId: String, friendId: String)
    @objc(deleteSnapChatRecordBySpkId:friendId:occurTime:) func deleteSnapChatRecordBy(spkId: String, friendId: String, occurTime: Date)
}

@objc public class IOrayUnitConstants: NSObject {
    @objc public static let FIELD_NAME_ID : String = "ID"
    @objc public static let FIELD_NAME_NAME: String = "name"
}

@objc public class IOrayUserConstans: NSObject {
    @objc public static let FIELD_NAME_USERSTATUS: String = "userStatus"
}
@objc public protocol IOrayUser : IOrayUnit {
    @objc(ID) var ID: String {get}
    @objc var groupList:[String] {get}
    @objc var userStatus: OrayUserStatus {get set}
    @objc var userState: OrayUserState {get set}
    @objc(getFriendCatalogWithFriend:) func getFriendCatalogWithFriend(friendId: String) -> String?
    @objc(getUnitCommentNameWithUnit:) func getUnitCommentNameWithUnit(unitId: String) -> String?
    @objc var signature: String {get set}
    @objc var orgId: String {get set}
    @objc(isFriend:) func isFriend(userId: String) -> Bool
    @objc(isFriend4UserId:) func isFriend4UserId(userId: String) -> Bool 
    @objc func getAllFriendList() -> [String]
    @objc func getFriendCatalogList() -> [String]
    @objc(changeHeadImageWithIndex:withImage:) func changeHeadImageWithIndex(defaultHeadImageIndex: Int32, customizedHeadImage: Data)
    @objc var partialCopy: IOrayUser {get}
    @objc var headImageData: Data? {get}
    @objc var headImageIndex: Int32 {get}
    @objc var headImage: UIImage? {get}
    @objc var headImageGrey: UIImage? {get}
    @objc(addFriendWithFriendId:to:) func addFriendWithFriendId(friendId: String, catalog: String)
    @objc(removeFriend:) func removeFriend(friendId: String)
    @objc(changeFriendCatalogFrom:to:) func changeFriendCatalogFrom(oldName: String, newName: String)
    @objc(addFriendCatalog:) func addFriendCatalog(name: String)
    @objc(removeFriendCatalog:) func removeFriendCatalog(name: String)
    @objc(moveFriend:fromCatalog:toCatalog:) func moveFriend(friendId: String, oldCatalog: String, newCatalog:String)
    @objc(joinGroup:) func joinGroup(groupId: String)
    @objc(quitGroup:) func quitGroup(groupId: String)
    @objc(isInBlackList:) func isInBlackList(friendUserId: String) -> Bool
    
    /// <summary>
    /// 由于PartialCopy有缓存，所以，每次修改资料后，应调用此方法将缓存的PartialCopy删除。2015.04.15
    /// </summary>
    @objc func deletePartialCopy()
    /// <summary>
    /// 增加或更新好友备注。如果commentName为null或String.Empty，则表示取消备注。
    /// </summary>
    @objc(changeUnitCommentName:withName:) func changeUnitCommentName(unitId: String, commentName: String)
    
    @objc var onlineOrHide: Bool {get}
    @objc var offlineOrHide: Bool {get}
}


@objc public protocol IOrayOrgItem: IOrayUnit {
    @objc var orgId: String {get set}
    @objc var orgFullPath: String {get set}
    @objc var orgLevel: Int32 {get set}
    @objc var parentId: String {get set}
    @objc func getNoSaveName() -> String
    @objc(setNoSaveName:) func setNoSaveName(value: String)
}



/// <summary>
/// Unit基础信息提供者接口。
/// </summary>
@objc public protocol IUnitInfoProvider {
    /// <summary>
    /// 获取Unit的头像。（Unit可能是用户，也可能是群）
    /// </summary>
    @objc(getHeadImage:) func getHeadImage(unit: IOrayUnit) -> UIImage
    /// <summary>
    /// 获取Unit所在分组的组名。（Unit可能是用户，也可能是群）
    /// </summary>
    @objc(getCatalog:) func getCatalog(unit: IOrayUnit) -> String
}

@objc public protocol IUnitTypeRecognizer {
    @objc(recognizeByUnitId:) func recognizeByUnitId(unitId: String) -> OrayUnitType
}

@objc public protocol ITalkBaseHelper : IUnitTypeRecognizer {
    @objc(doCreateGroupBy:withGroupID:withGroupName:withAnnounce:withMembers:withIsPrivate:) func doCreateGroup(creatorId: String, groupId: String, groupName: String, announce: String, members: [String], isPrivate:Bool) -> IOrayGroup
    
    @objc var key4MessageEncrypt: String? {get}
}

@objc public protocol INotifySupporter {
    @objc(getFriendNameById:) func getFriendNameById(friendId: String) -> String
    @objc(getGroupNameById:)func getGroupNameById(groupId: String) -> String
    @objc(getOrgNameById:)func getOrgNameById(orgId: String) -> String
    @objc(playAudioAsyn) func playAudioAsyn()
    //用来判断当前的chatform是否对应相应的用户
    @objc(needShowChat4User:)func needShowChat4User(userId: String) -> Bool
    @objc(needTwinkle4Group:)func needTwinkle4Group(groupId: String) -> Bool
    @objc(needTwinkle4Org:)func needTwinkle4Org(orgId: String) -> Bool
    @objc(needTwinkle4AddFriend) func needTwinkle4AddFriend() -> Bool
    @objc(needTwinkle4AddGroup) func needTwinkle4AddGroup() -> Bool
}


@objc public protocol IOrayEntity {
    @objc func getPKeyValue() -> AnyObject?
}

