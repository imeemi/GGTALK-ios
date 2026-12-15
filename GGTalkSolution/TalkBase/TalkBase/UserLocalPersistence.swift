//
//  UserLocalPersistence.swift
//  TalkBase
//
//  Created by Lawrence Zhang on 2021/5/20.
//

import Foundation
import ESFramework_M
public class UserLocalPersistence_Swift<TUser: IOrayUser, TGroup: IOrayGroup, TOrg: IOrayOrgItem>: NSObject, NSCoding {
    private let FIELDNAME_FRIENDLIST: String = "firendList";
    private let FIELDNAME_GROUPLIST: String = "groupList";
    private let FIELDNAME_ORGANIZATION: String = "organization";
    private let FIELDNAME_RECENTLIST: String = "recentList";
    private let FIELDNAME_QUICKANSWERLIST: String = "quickAnswerList";
    private let FIELDNAME_LOGONUSERSLIST: String = "LogonUsersList";
    private let FIELDNAME_FRIENDADDCOUNT: String = "FriendAddCount";
    private let FIELDNAME_GROUPREQUESTMESSAGELIST: String = "GroupRequestMessageList";
    
    
    public func encode(with coder: NSCoder) {
        
    }
    
    public required init?(coder: NSCoder) {
        
    }
    
    public var friendList: Array<TUser>?
    public var groupList: Array<TGroup>?
    public var organization: OrganizationBag_Swift<TOrg>?
    public var recentList: Array<OrayRecentEntity>?
    public var quickAnswerList: Array<String>?
    private var _recentMessageCount: Int = 0
    public var recentMessageCount: Int {
        get {
            var result: Int = 0
            self.withLock(recentMessageCountLocker, f: {
                result = _recentMessageCount
            })
            return result
        }
    }
    public var groupRequestMessageList: Array<GroupRequestContract>? =  Array<GroupRequestContract>()
    public var friendAddCount: Int = 0
    private var currentUserId: String?
    private var recentMessageCountLocker: NSLock = NSLock()
    
    
    public static func loadFromLocalDbByCurrentUserID(userId: String)->UserLocalPersistence_Swift<TUser, TGroup, TOrg>? {
        return nil
    }
    
    public static func loadLogonUserList() -> LogonUsersList? {
        let userDefault: UserDefaults = UserDefaults.standard
        
        let data: Data? = userDefault.object(forKey: "LogonUsersList") as? Data
        if (data == nil) {
            return nil
        }
        
        let sample: LogonUsersList = LogonUsersList()
        let logonUserList: LogonUsersList? = sample.deserialize(from: data!) as? LogonUsersList
        if logonUserList != nil {
            logonUserList!.setAddedFlag()
        }
        return logonUserList
    }
    
    public static func saveLogonUserList(userList: LogonUsersList) {
        
    }
    
    public func save() {
        
    }
    
    public init(uId: String, friends: Array<TUser>, groups: Array<TGroup>, recents: Array<OrayRecentEntity>, quickAnswers: Array<String>, org: OrganizationBag_Swift<TOrg>, friendAddCount: Int, groupRequestMsg: Array<GroupRequestContract>) {
        
    }
    
    public func increaseRecentMessageCount(count: Int) {
        
    }
    public func decreaseRecentMessageCount(count: Int) {
        
    }
}
