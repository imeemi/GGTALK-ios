//
//  GGTalkGroupEntity.swift
//  TalkBase
//
//  Created by Lawrence Zhang on 2021/5/29.
//

import Foundation
import TalkCommon
@objc public class GGTalkGroupEntity: GGTalkGroupBase, IOrayEntity, NSCoding{
        
    private let FIELDNAME_GROUPID: String = "groupID"
    private let FIELDNAME_NAME: String = "name"
    private let FIELDNAME_CREATORID: String = "creatorID"
    private let FIELDNAME_ANNOUNCE: String = "announce"
    private let FIELDNAME_MEMBERS: String = "members"
    private let FIELDNAME_COMMENTNAME: String = "commentName"
    private let FIELDNAME_GROUPTYPE: String = "groupType"
    private let FIELDNAME_VERSION: String = "version"
    private let FIELDNAME_LASTWORDSRECORD: String = "lastWordsRecord"
    private let FIELDNAME_CREATETIME: String = "createTime"
    private let FIELDNAME_ISPRIVATE: String = "isPrvate"
    private var _chatBoxContent: ChatBoxContent?
    @objc override public var lastWordsRecord: LastWordsRecord? {
        set {
            super.lastWordsRecord = newValue
            self._chatBoxContent = nil
        }
        get {
            return super.lastWordsRecord
        }
    }
    @objc public var lastChatBoxContent: ChatBoxContent? {
        get {
            if(self._chatBoxContent == nil) {
                if (super.lastWordsRecord != nil && super.lastWordsRecord!.content != nil) {
                    self._chatBoxContent = self.lastWordsRecord!.chatContent
                }
            }
            return self._chatBoxContent
        }
    }
    
    @objc public func getPKeyValue() -> AnyObject? {
        return self.groupId as AnyObject
    }

    public func encode(with coder: NSCoder) {
        coder.encode(self.groupId, forKey: FIELDNAME_GROUPID)
        coder.encode(self.name, forKey: FIELDNAME_NAME)
        coder.encode(self.creatorId, forKey: FIELDNAME_CREATORID)
        coder.encode(self.announce, forKey: FIELDNAME_ANNOUNCE)
        coder.encode(self.members, forKey: FIELDNAME_MEMBERS)
        coder.encode(self.commentName, forKey: FIELDNAME_COMMENTNAME)
        coder.encode(self.createTime, forKey: FIELDNAME_CREATETIME)
        coder.encode(self.groupType.rawValue, forKey: FIELDNAME_GROUPTYPE)
        coder.encode(self.version, forKey: FIELDNAME_VERSION)
        coder.encode(self.lastWordsRecord, forKey: FIELDNAME_LASTWORDSRECORD)
        coder.encode(self.isPrivate, forKey: FIELDNAME_ISPRIVATE)
    }
    
    public required init?(coder: NSCoder) {
        super.init()
        self.groupId = coder.decodeObject(forKey: FIELDNAME_GROUPID) as! String
        self.name = coder.decodeObject(forKey: FIELDNAME_NAME) as! String
        self.creatorId = coder.decodeObject(forKey: FIELDNAME_CREATORID) as! String
        self.announce = coder.decodeObject(forKey: FIELDNAME_ANNOUNCE) as! String
        self.members = coder.decodeObject(forKey: FIELDNAME_MEMBERS) as! String
        self.commentName = coder.decodeObject(forKey: FIELDNAME_COMMENTNAME) as? String
        self.groupType = OrayGroupType(rawValue: coder.decodeInt32(forKey: FIELDNAME_GROUPTYPE))!
        self.version = coder.decodeInt32(forKey: FIELDNAME_VERSION)
        self.lastWordsRecord = coder.decodeObject(forKey: FIELDNAME_LASTWORDSRECORD) as? LastWordsRecord
        self.createTime = coder.decodeObject(forKey: FIELDNAME_CREATETIME) as? Date
        self.isPrivate = coder.decodeBool(forKey: FIELDNAME_ISPRIVATE)
        
    }
    
    public override var description: String {
        return "\(self.name)(\(self.groupId)"
    }
    
    @objc override public init() {
        super.init()
    }
    
    @objc(initWithID:withName:withCreator:withAnnounce:withMember:withIsPrivate:) public init(groupId: String, groupName: String, creator: String, announce: String, members: String, privateFlag: Bool) {
        super.init()
        self.groupId = groupId
        self.name = groupName
        self.creatorId = creator
        self.announce = announce
        self.members = members
        self.isPrivate = privateFlag
    }

    
    
}
