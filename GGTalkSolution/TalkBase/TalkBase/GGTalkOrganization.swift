//
//  GGTalkOrganization.swift
//  TalkBase
//
//  Created by Lawrence Zhang on 2021/5/29.
//

import Foundation
import TalkCommon
@objc public class GGTalkOrganization: NSObject, IOrayEntity, IOrayOrgItem, NSCoding, ICompactlySerializable {
    
    let FIELDNAME_ORGID: String = "orgID";
    let FIELDNAME_NAME: String = "name";
    let FIELDNAME_ORGFULLPATH: String = "orgFullPath";
    let FIELDNAME_PARENTID: String = "parentID";
    let FIELDNAME_ORGLEVEL: String = "orgLevel";
    let lock: NSLock = NSLock()
    @objc public func getPKeyValue() -> AnyObject? {
        return self.orgId as AnyObject
    }
    
    @objc public func getNoSaveName() -> String {
        if _noSaveName.isEmpty {
            self.withLock(lock, f: {
                _noSaveName = self.name
            })
        }
        
        return _noSaveName
    }
    
    private var _noSaveName: String = ""
    @objc(setNoSaveName:) public func setNoSaveName(value: String) {
        self.withLock(lock, f: {
            self._noSaveName = value
        })
    }
    
    public func encode(with coder: NSCoder) {
        coder.encode(self.orgId, forKey: FIELDNAME_ORGID)
        coder.encode(self.name, forKey: FIELDNAME_NAME)
        coder.encode(self.orgFullPath, forKey: FIELDNAME_ORGFULLPATH)
        coder.encode(self.parentId, forKey: FIELDNAME_PARENTID)
        coder.encode(self.orgLevel, forKey: FIELDNAME_ORGLEVEL)
    }
    
    public required init?(coder: NSCoder) {
        super.init()
        self.orgId = coder.decodeObject(forKey: FIELDNAME_ORGID) as! String
        self.name = coder.decodeObject(forKey: FIELDNAME_NAME) as! String
        self.orgFullPath = coder.decodeObject(forKey: FIELDNAME_ORGFULLPATH) as! String
        self.parentId = coder.decodeObject(forKey: FIELDNAME_PARENTID) as! String
        self.orgLevel = coder.decodeInt32(forKey: FIELDNAME_ORGLEVEL)
        
        self.withLock(lock, f: {
            _noSaveName = self.name
        })
    }
    
    @objc(replaceOldUnit:) public func replaceOldUnit(old: IOrayUnit) {
        
    }
    
    @objc(updateBusinessInfo:) public func updateBusinessInfo(businessInfo: Dictionary<String, Data>) {
        
    }
    
    @objc public func getIdName() -> OrayParameter<NSString, NSString> {
        return OrayParameter<NSString, NSString>(t1: NSString(string: self.orgId), t2: NSString(string: self.name))
    }
    
    @objc public var ID: String {
        get {
            return self.orgId
        }
    }
    
    private var _orgName: String = ""
    @objc public var name: String {
        get {
            return _orgName
        }
        set {
            _orgName = newValue
        }
    }
    
    @objc public var version: Int32 = 0
    
    @objc public var unitType: OrayUnitType {
        get {
            return .Org
        }
    }
    
    @objc public var isUser: Bool {
        get {
            return false
        }
    }
    
    @objc public var commentName: String? {
        get {
            return self.name
        }
        
        set {
            
        }
    }
    
    @objc public var displayName: String {
        get {
            return self.name
        }
    }
    
    @objc public var lastWordsRecord: LastWordsRecord?
    
    @objc public var orgId: String = ""
    
    @objc public var orgFullPath: String = ""
    
    @objc public var orgLevel: Int32 = 0
    
    @objc public var parentId: String = ""
    
    override public var description: String {
        get {
            return String("\(self.orgId) - \(self.name), Level:\(self.orgLevel)")
        }
    }
    
    @objc(initWithName:fullPath:) public init(name: String, fullPath: String) {
        super.init()
        let ary: Array = fullPath.components(separatedBy: FunctionOptions.orgPathSeparator)
        orgId = ary[ary.count - 1]
        _orgName = name
        orgFullPath = fullPath
        
        if ary.count >= 2 {
            parentId = ary[ary.count - 2]
        }
        else {
            parentId = ""
        }
        
        orgLevel = Int32(ary.count - 1)
        
        self.withLock(lock, f: {
            _noSaveName = self.name
        })
    }
    
    @objc public override init() {
        super.init()
    }
    @objc public func getUnserializedProperties() -> [String] {
        return ["lastWordsRecord"]
    }
}
