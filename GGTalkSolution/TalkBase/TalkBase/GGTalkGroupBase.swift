//
//  GGTalkGroupBase.swift
//  TalkBase
//
//  Created by Lawrence Zhang on 2021/1/2.
//

import Foundation
import TalkCommon
@objc open class GGTalkGroupBase: NSObject, IOrayUnit, IOrayGroup {
    private let FIELD_GGTALKGROUPID: String = "GroupId"
    private let FIELD_GGTALKGROUPNAME: String = "GroupName"
    private let FIELD_GGTALKCREATORID: String = "CreatorID"
    private let FIELD_GGTALKANNOUNCE: String = "Announce"
    private let FIELD_GGTALKMEMBERS: String = "Members"
    private let FEILD_GGTALKGROUPCREATETIME: String = "GroupCreateTime"
    private var _memberList: [String]?
    private var _members: String = ""
    @objc public var groupId: String = ""
    @objc public var groupType: OrayGroupType = .Common
    @objc public var name: String = ""
    @objc public var creatorId: String = ""
    @objc public var createTime: Date?
    @objc public var announce: String = ""
    
    @objc public var isPrivate: Bool = false
    @objc public var version: Int32 = 0
    @objc public var commentName: String?
    @objc open var lastWordsRecord: LastWordsRecord?
    @objc public var ID: String {
        get {
            return self.groupId
        }
    }
    @objc public var unitType: OrayUnitType {
        get {
            return .Group
        }
    }
    
    @objc public var isUser: Bool {
        return false
    }
    
    
    @objc public var displayName: String {
        get {
            if(self.commentName != nil && !self.commentName!.isEmpty()) {
                return self.commentName!
            }
            return self.name
        }
    }
    @objc public var memberList: Array<String> {
        get {
            if(_memberList == nil) {
                _memberList = self.members.components(separatedBy: ",")
            }
            
            return _memberList!
        }
    }
    @objc public var members: String {
        get {
            return _members
        }
        set {
            _members = newValue
            _memberList = nil
        }
    }
    
    private func inserNewUserId(_ userId: String) {
        if _memberList == nil {
            _memberList = self.members.components(separatedBy: ",")
        }
        
        _memberList!.append(userId)
    }
    
    @objc(addMember:) public func addMember(userId: String) {
        self.inserNewUserId(userId)
        self.members = self.memberList.joined(separator: ",")
    }
    @objc(removeMember:) public func removeMember(userId: String) {
        if let index = self.memberList.firstIndex(of: userId) {
            self._memberList!.remove(at: index)
        }
        
        self.members = self.memberList.joined(separator: ",")
    }
    
    @objc public func getIdName() -> OrayParameter<NSString, NSString> {
        return OrayParameter<NSString, NSString>(t1: NSString(string: self.groupId), t2: NSString(string: self.name))
    }
    
    @objc(changeMember:) public func changeMember(members: [String]) {
        self.members = members.joined(separator: ",")
    }
    
    @objc(replaceOldUnit:) public func replaceOldUnit(old: IOrayUnit) {
        
    }
    
    @objc(updateBusinessInfo:) public func updateBusinessInfo(businessInfo: Dictionary<String, Data>) {
        
    }
}


