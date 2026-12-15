//
//  GGTalkUserEntity.swift
//  TalkBase
//
//  Created by Lawrence Zhang on 2021/5/29.
//

import Foundation
import TalkCommon
@objc public class GGTalkUserEntity: GGTalkUserBase {
    public override func encode(with coder: NSCoder) {
        
        coder.encode(self.passwordMD5, forKey: FIELDNAME_PASSWORDMD5)
        coder.encode(self.userId, forKey: FIELDNAME_USERID)
        coder.encode(self.name, forKey: FIELDNAME_NAME)
        coder.encode(self.signature, forKey: FIELDNAME_SIGNATURE)
        coder.encode(self.orgId, forKey: FIELDNAME_ORGID)
        coder.encode(self.headImageIndex, forKey: FIELDNAME_HEADIMAGEINDEX)
        coder.encode(self.groups, forKey: FIELDNAME_GROUPS)
        coder.encode(self.commentName, forKey: FIELDNAME_COMMENTNAME)
        coder.encode(self.commentNames, forKey: FIELDNAME_COMMENTNAMES)
        coder.encode(self.headImageData, forKey: FIELDNAME_HEADIMAGEDATA)
        coder.encode(self.createTime, forKey: FIELDNAME_CREATETIME)
        coder.encode(self.version, forKey: FIELDNAME_VERSION)
        coder.encode(self.lastWordsRecord, forKey: FIELDNAME_LASTWORDSRECORD)
        coder.encode(self.userState.rawValue, forKey: FIELDNAME_USERSTATE)
       
    }
    
    public required init?(coder: NSCoder) {
        super.init(coder: coder)
        self.passwordMD5 = coder.decodeObject(forKey: FIELDNAME_PASSWORDMD5) as? String
        self.userId = coder.decodeObject(forKey: FIELDNAME_USERID) as! String
        self.name = coder.decodeObject(forKey: FIELDNAME_NAME) as! String
        self.signature = coder.decodeObject(forKey: FIELDNAME_SIGNATURE) as! String
        self.orgId = coder.decodeObject(forKey: FIELDNAME_ORGID) as! String
        self.headImageIndex = coder.decodeInt32(forKey: FIELDNAME_HEADIMAGEINDEX)
        self.groups = coder.decodeObject(forKey: FIELDNAME_GROUPS) as! String
        self.commentName = coder.decodeObject(forKey: FIELDNAME_COMMENTNAME) as? String
        self.commentNames = coder.decodeObject(forKey: FIELDNAME_COMMENTNAMES) as! String
        self.headImageData = coder.decodeObject(forKey: FIELDNAME_HEADIMAGEDATA) as? Data
        self.createTime = coder.decodeObject(forKey: FIELDNAME_CREATETIME) as? Date
        self.version = coder.decodeInt32(forKey: FIELDNAME_VERSION)
        self.lastWordsRecord = coder.decodeObject(forKey: FIELDNAME_LASTWORDSRECORD) as? LastWordsRecord
        self.userState = OrayUserState(rawValue:coder.decodeInt32(forKey: FIELDNAME_USERSTATE))!
    }
    
    @objc(initWithUserID:withPwd:withName:withFriend:withOrgID:withSignature:withHeadIndex:withGroup:) public init(userId: String, pwd: String, name: String, friendsString: String, orgId: String, signature: String, headIndex:Int32, groupString: String) {
        super.init()
        self.userId = userId
        self.passwordMD5 = pwd
        self.name = name
        self.friends = friendsString
        self.orgId = orgId
        self.signature = signature
        self.headImageIndex = headIndex
        self.groups = groupString
    }
    
    @objc public override init() {
        super.init()
    }
    
    override public var description: String {
        get {
            return String("\(self.name)(\(self.userId)-\(self.userStatus), Ver: \(self.version)")
        }
    }
    /*
    -(id)initWithDBEntity:(DBOrayUser *)dbEntity
    {
        if(self = [self initWithUserID:dbEntity.userID withPwd:dbEntity.passwordMD5 withName:dbEntity.name withFriend:dbEntity.friends withOrgID:dbEntity.orgID withSignature:dbEntity.signature withHeadIndex:dbEntity.headImageIndex withGroup:dbEntity.groups])
        {
        }
        
        return self;
    }*/

    
    
    private var _lastChatBoxContent: ChatBoxContent?
    @objc public var lastChatBoxContent: ChatBoxContent? {
        get {
            if (self._lastChatBoxContent == nil) {
                if(super.lastWordsRecord != nil && super.lastWordsRecord?.content != nil) {
                    self._lastChatBoxContent = super.lastWordsRecord?.chatContent
                }
            }
            return self._lastChatBoxContent
        }
    }
    
    @objc override public var lastWordsRecord: LastWordsRecord? {
        get {
            return super.lastWordsRecord
        }
        set {
            super.lastWordsRecord = newValue
            self._lastChatBoxContent = nil
        }
    }
    
    
    let FIELDNAME_PASSWORDMD5: String = "passwordMD5";
    let FIELDNAME_USERID: String = "userID";
    let FIELDNAME_NAME: String = "name";
    let FIELDNAME_SIGNATURE: String = "signature";
    let FIELDNAME_ORGID: String = "orgID";
    let FIELDNAME_HEADIMAGEINDEX: String = "headImageIndex";
    let FIELDNAME_GROUPS: String = "groups";
    let FIELDNAME_COMMENTNAMES: String = "commentNames";
    let FIELDNAME_COMMENTNAME: String = "commentName";
    let FIELDNAME_HEADIMAGEDATA: String = "headImageData";
    let FIELDNAME_CREATETIME: String = "createTime";
    let FIELDNAME_VERSION: String = "version";
    let FIELDNAME_LASTWORDSRECORD: String = "lastWordsRecord";
    let FIELDNAME_USERSTATE: String = "userState";
}
