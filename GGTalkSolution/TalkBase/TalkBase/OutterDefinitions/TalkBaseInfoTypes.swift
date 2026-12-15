//
//  TalkBaseInfoTypes.swift
//  ESFrameworkBoots
//
//  Created by Lawrence Zhang on 2020/12/27.
//  Copyright © 2020 Lawrence Zhang. All rights reserved.
//

import Foundation
import ESFramework_M
@objc public class TalkBaseInfoTypes: BaseInformationTypes {
    @objc public var chat: Int32                        = 0
    @objc public var vibration: Int32                   = 1
    @objc public var mediaCommunication: Int32          = 2
    @objc public var inputingNotify: Int32              = 3
    @objc public var getOfflineMessage: Int32           = 4
    @objc public var recieveOfflineMessage: Int32       = 5
    @objc public var getOfflineFile: Int32              = 6
    @objc public var offlineFileResultNotify: Int32     = 7
    @objc public var systemMessage: Int32               = 8
    @objc public var systemMessageInOrg: Int32          = 9
    @objc public var audioMessage: Int32                = 10
    @objc public var getOrganization: Int32             = 11
    @objc public var addOrgItem: Int32                  = 12
    @objc public var updateOrgItem: Int32               = 13
    @objc public var deleteOrgItem: Int32               = 14
    @objc public var orgChat: Int32                     = 15
    
    
    @objc public var getUserInfo: Int32                 = 21
    @objc public var changeMyBaseInfo: Int32            = 22
    @objc public var baseInfoChanged: Int32             = 23
    @objc public var changeMyHeadImage: Int32           = 24
    @objc public var userHeadImageChanged: Int32        = 25
    @objc public var getSomeUsers: Int32                = 26
    @objc public var changeStatus: Int32                = 27
    @objc public var userStatusChanged: Int32           = 28
    @objc public var changePassword: Int32              = 29
    @objc public var changeUnitCommentName: Int32       = 30
    @objc public var changeMyBusinessInfo: Int32        = 31
    @objc public var userBusinessInfoChanged: Int32     = 32
    @objc public var getUserInfoNewVersion: Int32       = 33
    
    @objc public var someoneRegisteredNotify: Int32     = 40
    @objc public var getFriendIDList: Int32             = 41
    @objc public var getAllContacts: Int32              = 42
    @objc public var addFriend: Int32                   = 43
    @objc public var removeFriend: Int32                = 44
    @objc public var friendRemoveNotify: Int32          = 45
    @objc public var friendAddedNotify: Int32           = 46
    @objc public var inHisBlackList: Int32              = 47
    @objc public var addFriendCatalog: Int32            = 48
    @objc public var changeFriendCatalogName: Int32     = 49
    @objc public var removeFriendCatalog: Int32         = 50
    @objc public var moveFriendToOtherCatalog: Int32    = 51
    @objc public var getContactsRTData: Int32           = 52
    @objc public var getAllOrg: Int32                   = 53
    @objc public var getAllContactIDs: Int32            = 54
    @objc public var deleteUser: Int32                  = 55
    @objc public var someoneDeletedNotify: Int32        = 56
    
    @objc public var getMyGroups: Int32                 = 60
    @objc public var getSomeGroups: Int32               = 61
    @objc public var joinGroup: Int32                   = 62
    @objc public var getGroup: Int32                    = 63
    @objc public var createGroup: Int32                 = 64
    @objc public var quitGroup: Int32                   = 65
    @objc public var deleteGroup: Int32                 = 66
    @objc public var changeGroupMember: Int32           = 67
    @objc public var changeGroupInfo: Int32             = 68
    
    @objc public var requestAddFriend: Int32            = 72
    @objc public var handleAddFriendRequest: Int32      = 73
    @objc public var getAddRequestPage: Int32           = 74
    @objc public var requestAddGroup: Int32             = 75
    @objc public var handleAddGroupRequest: Int32       = 76
    @objc public var getAddGroupPage: Int32             = 77
    @objc public var findGroup: Int32                   = 78
    @objc public var findUser: Int32                    = 79
    @objc public var groupChat: Int32                   = 80
    @objc public var someoneJoinGroup: Int32            = 81
    @objc public var someoneQuitGroup: Int32            = 82
    @objc public var groupDeleted: Int32                = 83
    @objc public var groupInfoChanged: Int32            = 84
    @objc public var pulledIntoGroupNotify: Int32       = 85
    @objc public var removedFromGroupNotify: Int32      = 86
    @objc public var ban4UserInGroup: Int32             = 87
    @objc public var removeBanUserInGroup: Int32        = 88
    @objc public var checkBanInGroup4CurrentUser: Int32 = 89
    
    @objc public var checkGroupBan: Int32               = 91
    @objc public var groupBan4AllUsers: Int32           = 92
    @objc public var removeGroupBan: Int32              = 93
    
    @objc public var snapchat: Int32                    = 100
    @objc public var snapchatRead: Int32                = 101
    
    @objc public var userStateChanged: Int32            = 111
    
    @objc public var fileSendingRequest: Int32          = 200
    
    @objc public override init() {
        
    }
    
    @objc(initializeUsingStartKey:) public func initializeUsing(key: Int32) {
        super.initialize(withStartKey: key)
    }
}
