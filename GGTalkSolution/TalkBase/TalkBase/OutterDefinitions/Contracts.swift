//
//  Contracts.swift
//  ESFrameworkBoots
//
//  Created by Lawrence Zhang on 2020/12/27.
//  Copyright © 2020 Lawrence Zhang. All rights reserved.
//

import Foundation
import TalkCommon
@objc public class OperateContract: NSObject {
    @objc public var operatorUserId: String
    @objc public var targetUserId: String
    
    public override init() {
        self.operatorUserId = ""
        self.targetUserId = ""
    }
    
    @objc(initWithOperatorId:withTargetId:) public init(operId: String, targId: String) {
        self.operatorUserId = operId
        self.targetUserId = targId
    }
}

@objc public class UserStatusChangedContract: NSObject {
    @objc public var userId: String
    @objc public var newedStatus: Int32
    @objc public override init() {
        self.userId = ""
        self.newedStatus = Int32.min
    }
    @objc(initWithUID:withStatus:) public init(uid: String, status: Int32) {
        self.userId = uid
        self.newedStatus = status
    }
}



@objc public class MoveFriendToOtherCatalogContract: NSObject {
    @objc public var friendId: String?
    @objc public var oldCatalog: String?
    @objc public var newCatalog: String?
    
    @objc(initWithFriendId:fromCatalog:toCatalog:) public init(fId: String, oldCata: String, newedCata: String) {
        self.friendId = fId
        self.oldCatalog = oldCata
        self.newCatalog = newedCata
    }
}

@objc public class SystemMessageInOrgContract: NSObject {
    @objc public var sourceUserId: String?
    @objc public var receiverOrgId: String?
    @objc public var containsChildOrg: Bool = false
    @objc public var systemMessageType: Int32 = Int32.min
    @objc public var content: Data?
    @objc public var useOfflineMessageMode: Bool = false
    @objc override public init() {
        
    }
    
    @objc(initBySourceUser:inOrg:withContainsChildOrgFlag:withSysMsgType:withContent:withOfflineMode:) public init(sourceId: String, orgId: String, flagContainsChildOrg: Bool, sysMsgType: Int32, cont:Data, offlineMode: Bool) {
        self.sourceUserId = sourceId
        self.receiverOrgId = orgId
        self.containsChildOrg = flagContainsChildOrg
        self.systemMessageType = sysMsgType
        self.content = cont
        self.useOfflineMessageMode = offlineMode
    }
}
@objc public class SystemMessageContract: NSObject {
    @objc public var sourceUserId: String?
    @objc public var receiverUnitId: String?
    @objc public var systemMessageType: Int32 = Int32.min
    @objc public var content: Data?
    @objc public var useOfflineMessageMode: Bool = false
    @objc override public init() {
        
    }
    
    @objc(initWithSourceId:withReceiver:withMessageType:withContent:withOfflineMode:) public init(sourceId: String, receiverId: String, msgType: Int32, contentData: Data, offlineMode: Bool) {
        self.sourceUserId = sourceId
        self.receiverUnitId = receiverId
        self.systemMessageType = msgType
        self.content = contentData
        self.useOfflineMessageMode = offlineMode
    }
}

@objc public class ManageGroupMembersNotifyContract: NSObject {
    @objc public var operatorId: String?
    @objc public var guestList:[String]?
    @objc public override init() {
        self.guestList = Array()
        self.guestList?.append("sample")
    }
    
    @objc(initWithOper:withGuestList:) public init(operId: String, guests: [String]) {
        self.operatorId = operId
        if(guests.count == 0) {
            self.guestList?.append("sample")
        }
        self.guestList = guests
    }
}





@objc public class OfflineFileResultNotifyContract: NSObject {
    @objc public var accepterId: String?
    @objc public var fileName: String?
    @objc public var accept: Bool = false
    @objc override public init() {
        
    }
    @objc(initWithAccepter:withFile:withAccept:) public init(accepter: String, fileName: String, acceptIndicator: Bool) {
        self.accepterId = accepter
        self.fileName = fileName
        self.accept = acceptIndicator
    }
}


@objc public class UserBusinessInfoChangedNotifyContract: NSObject {
    @objc public var userId: String?
    @objc public var businessInfo: Dictionary<String, Data>?
    @objc public var latestVersion: Int32 = Int32.min
    @objc override public init() {
        businessInfo = Dictionary()
        businessInfo!["sample"] = Data()
    }
    @objc(initWithUId:withBusiness:withVersion:) public init(userId:String, business: Dictionary<String, Data>, ver: Int32) {
        self.userId = userId
        self.businessInfo = business
        self.latestVersion = ver
    }
}



@objc public class OfflineMessage: NSObject {
    @objc public var sourceUserId: String?
    @objc public var sourceType: Int32 = Int32.min
    @objc public var destUserId: String?
    @objc public var groupId: String?
    @objc public var informationType: Int32 = Int32.min
    @objc public var information: Data?
    @objc public var time: Date?
    @objc public var tag: String?
    @objc public override init() {
        self.time = Date()
    }
    
    @objc(initWithSource:withDestUserId:withGroupId:withInfoType:withInfo:) public init(sourceUserId: String, destUserId: String, groupId: String, infoType: Int32, info: Data) {
        self.sourceUserId = sourceUserId
        self.destUserId = destUserId
        self.groupId = groupId
        self.informationType = infoType
        self.information = info
        self.time = Date()
    }
}


@objc public class RemoveGroupBan4UserContract: NSObject {
    @objc public var groupId: String?
    @objc public var userId: String?
    @objc override public init() {
        
    }
    @objc(initWithUserId:inGroup:) public init(userId: String, groupId: String) {
        self.userId = userId
        self.groupId = groupId
    }
}
@objc public class SendSmsCodeContract: NSObject {
    @objc public var phone: String?
    @objc public var smsCodeType: SmsCodeCommand = .ChangePhone
    @objc public override init() {
        
    }
}

@objc public class ResetPasswordContract: NSObject {
    @objc public var phone: String?
    @objc public var smsCode: String?
    @objc public var newPasswordMD5: String?
    
    @objc override public init() {
    }
}

@objc public class AddFriendContract: NSObject {
    @objc public var friendId: String?
    @objc public var catalogName: String?
    @objc public override init() {
        
    }
    @objc(initWithFriend:withCatalog:) public init(fId: String, catalog: String) {
        self.friendId = fId
        self.catalogName = catalog
    }
}

@objc public class HandleAddFriendRequestContract : NSObject {
    @objc public var requesterId:String?
    @objc public var accepterId: String?
    @objc public var accepterCatalogName: String?
    @objc public var requesterCatalogName: String?
    @objc public var isAgreed: Bool = false
    @objc public override init() {
        
    }
    @objc(initFromRequestId:withAccepterId:accepterCatalogName:requesterCatalogName:agreeFlag:) public init(requesterId: String, accepterId: String, accepterCatalogName: String, requesterCatalogName: String, agreeFlag: Bool) {
        self.requesterId = requesterId
        self.accepterId = accepterId
        self.accepterCatalogName = accepterCatalogName
        self.requesterCatalogName = requesterCatalogName
        self.isAgreed = agreeFlag
    }
}

@objc public class AddFriendRequest: NSObject {
    @objc public var autoId: Int32 = Int32.min
    @objc public var requesterId: String?
    @objc public var accepterId: String?
    @objc public var requesterCatalogName: String?
    @objc public var accepterCatalogName: String?
    @objc public var comment: String?
    //state: 0-请求中  1-同意  2-拒绝
    @objc public var state: Int32 = Int32.min
    //notified: No: 申请未通知对方 YES: 申请已通知对方
    @objc public var notified: Bool = false
    @objc public var createTime: NSDate?
    @objc public override init() {
        
    }
}


@objc public class AddFriendRequestPage: NSObject {
    @objc public var addFriendRequestList: [AddFriendRequest]?
    @objc public var totalEntityCount: Int32 = Int32.min
    
    @objc public override init() {
        self.addFriendRequestList = Array()
        self.addFriendRequestList?.append(AddFriendRequest())
    }
}

@objc public class AddGroupRequest: NSObject {
    @objc public var autoId: Int32 = Int32.min
    @objc public var requesterId: String?
    @objc public var accepterId: String?
    @objc public var groupId: String?
    @objc public var comment: String?
    @objc public var state: Int32 = Int32.min
    @objc public var notified: Bool = false
    @objc public var createDate: NSDate?
    @objc override public init() {
    }
}

@objc public class AddGroupRequestPage: NSObject {
    @objc public var addGroupRequestList: [AddGroupRequest]?
    @objc public var totalEntityCount: Int32 = Int32.min
    
    @objc override public init() {
        self.addGroupRequestList = Array()
        self.addGroupRequestList?.append(AddGroupRequest())
    }
}

@objc public class ChangeCatalogContract: NSObject {
    @objc public var oldName: String
    @objc public var newName: String
    @objc public override init() {
        self.oldName = ""
        self.newName = ""
    }
    
    @objc(initWithOldName:withNewName:) public init(oName: String, nName: String) {
        self.oldName = oName
        self.newName = nName
    }
}

@objc public class ChangeCommentNameContract: NSObject {
    @objc public var unitId: String?
    @objc public var commentName: String?
    @objc public override init(){
        
    }
    @objc(initWithUnitId:withCommentName:) public init(uId: String, comment: String) {
        self.unitId = uId
        self.commentName = comment
    }
}

@objc public class ChangeGroupInfoContract: NSObject {
    @objc public var operatorId: String?
    @objc public var groupId: String?
    @objc public var groupName: String?
    @objc public var announce: String?
    @objc public override init() {
        
    }
    
    @objc(initWithOperator:withGroup:withName:withAnnounce:) public init(operId: String, gId: String, gName: String, gAnnounce: String) {
        self.operatorId = operId
        self.groupId = gId
        self.groupName = gName
        self.announce = gAnnounce
    }
}

@objc public class ChangeGroupMembersContract: NSObject {
    @objc public var groupId: String? = nil
    @objc public var addedMembers: [String]? = nil
    @objc public var removedMembers: [String]? = nil
    @objc override public init() {
        self.addedMembers = Array()
        self.addedMembers?.append("sample")
        self.removedMembers = Array()
        self.removedMembers?.append("sample")
    }
    @objc(initWithGroupId:withAdded:withRemoved:) public init(group: String, added: [String], removed: [String]) {
        super.init()
        self.groupId = group
        self.addedMembers = added
        self.removedMembers = removed
    }
}

@objc public class ChangeHeadImageContract: NSObject {
    @objc public var userId: String?
    @objc public var headImageIndex: Int32 = Int32.min
    @objc public var headImage: Data?
    @objc public var userLatestVersion: Int32 = Int32.min
    
    @objc override public init() {
        
    }
    
    @objc(initWithUserId:withHeadIndex:withHeadContent:) public init(uId: String, imageIndex: Int32, headImageContent: Data) {
        self.userId = uId
        self.headImageIndex = imageIndex
        self.headImage = headImageContent
    }
}
@objc public class ChangePasswordContract: NSObject {
    @objc public var oldPasswordMD5: String?
    @objc public var newPasswordMD5: String?
    @objc override public init() {
        
    }
    @objc(initWithOldPWD:newPWD:) public init(oldPWD: String, newPWD: String) {
        self.oldPasswordMD5 = oldPWD
        self.newPasswordMD5 = newPWD
    }
}


@objc public class ChangeUserBaseInfoContract: NSObject {
    @objc public var userId: String?
    @objc public var name: String?
    @objc public var signature: String?
    @objc public var orgId: String?
    @objc public var userLatestVersion: Int32 = Int32.min
    
    @objc override public init() {
        
    }
    
    @objc(initWithUId:withUName:withSignarture:withOrg:) public init(uId: String, uName:String, signValue: String, org: String) {
        self.userId = uId
        self.name = uName
        self.signature = signValue
        self.orgId = org
    }
}
@objc public class ChangeUserBusinessInfoContract: NSObject {
    @objc public var userId: String?
    @objc public var businessInfo: Dictionary<String, Data>?
    @objc public var notifyContracts: Bool = false
    @objc public var increaseVersion: Bool = false
    @objc override public init() {
        businessInfo = Dictionary()
        businessInfo!["sample"] = Data()
    }
    @objc(initWithUId:withBusiness:withNotify:withIncrease:) public init(uId: String, business: Dictionary<String, Data>, notify: Bool, increase: Bool) {
        self.userId = uId
        self.businessInfo = business
        self.notifyContracts = notify
        self.increaseVersion = increase
    }
}

@objc public class GGTalkUserRTData: NSObject {
    @objc public var userStatus: OrayUserStatus
    @objc public var version: Int32
    @objc public override init() {
        userStatus = .Online
        version = Int32.min
    }
    
    @objc(initWithStatus:withVersion:) public init(status: OrayUserStatus, ver: Int32) {
        self.userStatus = status
        self.version = ver
    }
}

@objc public class GGTalkContactRTData: NSObject {
    @objc public var userStatusDictionary: Dictionary<String, GGTalkUserRTData>
    @objc public var groupVersionDictionary: Dictionary<String, Int32>
    
    @objc public override init() {
        userStatusDictionary = Dictionary()
        groupVersionDictionary = Dictionary()
        userStatusDictionary["sample"] = GGTalkUserRTData()
        groupVersionDictionary["samaple"] = Int32.min
    }
}
@objc public class ContactsRTDataContract: GGTalkContactRTData {
    @objc(initWithuserID:withGroupVer:) public convenience init(userDic: Dictionary<String, GGTalkUserRTData>, gVer:Dictionary<String, Int32>) {
        self.init()
        self.userStatusDictionary = userDic
        self.groupVersionDictionary = gVer
    }
}

@objc public class CreateGroupContract: NSObject {
    @objc public var groupType: OrayGroupType = .Common
    @objc public var id: String?
    @objc public var name: String?
    @objc public var announce: String?
    @objc public var members: [String]?
    @objc public var isPrivate: Bool = false
    @objc public override init() {
        members = Array()
        members?.append("sample")
    }
    
    @objc(initWithGroup:withId:withName:withGroupAnn:withMemberList:withIsPrivate:) public init(groupType: OrayGroupType, groupId: String, groupName: String, groupAnnounce: String, membersList:[String], privateFlag: Bool) {
        super.init()
        self.groupType = groupType
        self.id = groupId
        self.name = groupName
        self.announce = groupAnnounce
        self.members = membersList
        self.isPrivate = privateFlag
    }
}

@objc public class RequestAddFriendContract: NSObject {
    @objc public var requesterId: String?
    @objc public var accepterId: String?
    @objc public var requesterCatalogName: String?
    @objc public var comment: String?
    override public init() {
        
    }
    
    @objc(initWithRequesterId:withAccepterId:withRequestCatalog:withComment:) public init(requesterId:String, accepterId: String, catalogName: String, comment: String) {
        self.requesterId = requesterId
        self.accepterId = accepterId
        self.requesterCatalogName = catalogName
        self.comment = comment
    }
}


@objc public class GetAddFriendPageContract: NSObject {
    @objc public var userId: String?
    @objc public var pageIndex: Int32 = Int32.min
    @objc public var pageSize: Int32 = Int32.min
    
    @objc override public init() {
        
    }
    
    @objc public init(userId: String, pageIndex: Int32, pageSize: Int32) {
        self.userId = userId
        self.pageIndex = pageIndex
        self.pageSize = pageSize
    }
}
@objc public class GetAddGroupPageContract : NSObject {
    @objc public var userId: String?
    @objc public var pageIndex: Int32 = Int32.min
    @objc public var pageSize: Int32 = Int32.min
    @objc override public init() {
        
    }
    
    @objc(initWithUserId:pageIndex:pageSize:) public init(userId: String, pageIndex: Int32, pageSize: Int32) {
        self.userId = userId
        self.pageIndex = pageIndex
        self.pageSize = pageSize
    }
}
@objc public class RequestAddGroupContract: NSObject {
    @objc public var requesterId: String?
    @objc public var groupId: String?
    @objc public var comment: String?
    @objc public override init() {
        
    }
    
    @objc(initWithRequester:group:comment:) public init(requesterId: String, groupId: String, comment: String) {
        self.requesterId = requesterId
        self.groupId = groupId
        self.comment = comment
    }
}

@objc public class GetUserInfoNewVersionContact: NSObject {
    @objc public var userId: String?
    @objc public var version: Int32 = Int32.min
    
    @objc override public init() {
        
    }
    @objc(initWithUId:withVersion:) public init(uId: String, ver: Int32) {
        self.userId = uId
        self.version = ver
    }
}

@objc public class GroupBan4UserContract: NSObject {
    @objc public var groupId: String?
    @objc public var operatorId: String?
    @objc public var userId: String?
    @objc public var comment: String?
    @objc public var minutes: Double = 0.0
    @objc override public init() {
        
    }
    
    @objc(initWithGroup:operator:toUser:comment:banTime:) public init(groupId: String, operatorId: String, userId: String, comment: String, banTime: Double) {
        self.groupId = groupId
        self.operatorId = operatorId
        self.userId = userId
        self.comment = comment
        self.minutes = banTime
    }
}

@objc public class MediaCommunicateContract : NSObject {
    @objc public var communicateMediaType : CommunicateMediaType = .Audio
    @objc public var communicateType: CommunicateType = .Agree
    @objc public var tag: String?
    @objc public var destClientType: Int32 = Int32.min
    @objc override public init() {
        
    }
    @objc(initWithMediaType:withCommType:withTag:toClient:) public init(mediaType:CommunicateMediaType, commType: CommunicateType, tagValue: String, destCType: Int32) {
        self.communicateMediaType = mediaType
        self.communicateType = commType
        self.tag = tagValue
        self.destClientType = destCType
    }
}

@objc public class HandleAddGroupRequestContract: NSObject {
    @objc public var requesterId: String?
    @objc public var groupId: String?
    @objc public var isAgreed: Bool = false
    @objc public override init() {
        
    }
    @objc(initWithRequesterId:group:agree:) public init(requesterId: String, groupId: String, agreeFlag: Bool) {
        self.requesterId = requesterId
        self.groupId = groupId
        self.isAgreed = agreeFlag
    }
}


