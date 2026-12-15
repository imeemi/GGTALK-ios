//
//  OrayRecentEntity.swift
//  TalkBase
//
//  Created by Lawrence Zhang on 2021/5/20.
//

import Foundation
import TalkCommon
@objc public class OrayRecentEntity: NSObject, NSCoding {
    @objc public static let FIELDNAME_OCCURETIME: String = "occureTime"
    @objc public static let FIELDNAME_UNITID: String = "unitId"
    @objc public static let FIELDNAME_UNHANDLE_MESSAGE: String = "cachedMessageBox"
    @objc public static let FIELDNAME_UNIT_TYPE: String = "unitType"
    public required init?(coder: NSCoder) {
        occureTime = coder.decodeObject(forKey: OrayRecentEntity.FIELDNAME_OCCURETIME) as? Date
        unitId = coder.decodeObject(forKey: OrayRecentEntity.FIELDNAME_UNITID) as? String
        cachedMessageBox = coder.decodeObject(forKey: OrayRecentEntity.FIELDNAME_UNHANDLE_MESSAGE) as? UnhandleMessageBox
        unitType = OrayUnitType(rawValue: coder.decodeInt32(forKey: OrayRecentEntity.FIELDNAME_UNIT_TYPE))!
    }
    
    public func encode(with coder: NSCoder) {
        coder.encode(occureTime, forKey: OrayRecentEntity.FIELDNAME_OCCURETIME)
        coder.encode(unitId, forKey: OrayRecentEntity.FIELDNAME_UNITID)
        coder.encode(cachedMessageBox, forKey: OrayRecentEntity.FIELDNAME_UNHANDLE_MESSAGE)
        coder.encode(unitType.rawValue, forKey: OrayRecentEntity.FIELDNAME_UNIT_TYPE)
    }
    
   
    private var cacheLock = NSLock()
    
    @objc public private(set) var unitId: String?
    @objc public private(set) var unitType: OrayUnitType
    
    @objc public var occureTime: Date?
    
    @objc public private(set) var cachedMessageBox: UnhandleMessageBox?
    @objc(initWithUnitID:withTime:withUnitType:) public init(uId: String, occTime: Date, type: OrayUnitType) {
        
        self.unitType = type
        
        if(type == .User) {
            cachedMessageBox = UnhandleFriendMessageBox<NSNumber, NSNumber, NSNumber, ChatBoxContent>(byUser: uId)
        }
        else {
            cachedMessageBox = UnhandleGroupMessageBox<NSString, NSNumber, ChatBoxContent>(byGroup: uId)
        }
        
        self.unitId = uId
        
        self.occureTime = occTime
        super.init()
    }
}

@objc public protocol UnhandleMessageBoxDelegate {
    @objc optional func messageCountIncreased(countNumber: UInt)
    @objc optional func messageCountDecreased(countNumber: UInt)
}


@objc open class UnhandleMessageBox_Swift: NSObject, NSCoding {
    @objc public weak var delegate: UnhandleMessageBoxDelegate?
    @objc public func encode(with coder: NSCoder) {
        
    }
    
    @objc public required init?(coder: NSCoder) {
        
    }
    
    @objc public var messageLock: NSLock = NSLock()
    @objc public var count: Int {
        get {
            return 0
        }
    }
    
    @objc public override init() {
        
    }
}

public class UnhandleFriendMessageBox_Swift<T1, T2, T3, T4>: UnhandleMessageBox_Swift {
    private var messageList: Array<OrayParameter4_Swift<T1, T2, T3, T4>>?
    private let USER_FIELD_NAME: String = "user"
    private let MESSAGE_LIST_FRIEND_NAME: String = "messageList"
    public var user: String?
    public override var count: Int {
        get {
            var result: Int = 0
            self.withLock(messageLock, f: {
                result = messageList!.count
            })
            return result
        }
    }
    
    public init(userId: String) {
        super.init()
        self.user = userId
        messageList = Array()
    }
    
    public override func encode(with coder: NSCoder) {
        super.encode(with: coder)
        coder.encode(user, forKey: USER_FIELD_NAME)
        coder.encode(messageList, forKey: MESSAGE_LIST_FRIEND_NAME)
    }
    
    public required init?(coder: NSCoder) {
        super.init(coder: coder)
        user = coder.decodeObject(forKey: USER_FIELD_NAME) as? String
        messageList = coder.decodeObject(forKey: MESSAGE_LIST_FRIEND_NAME) as? Array<OrayParameter4_Swift<T1, T2, T3, T4>>
    }
    
    public func addMessageObject(msgObj: OrayParameter4_Swift<T1, T2, T3, T4>) {
        self.withLock(messageLock, f: {
            if(messageList == nil) {
                messageList = Array()
            }
            
            messageList?.append(msgObj)
        })
        
        DispatchQueue.global(qos: .default).async {
            self.delegate?.messageCountIncreased?(countNumber: 1)
        }
    
    }
    
    public func removeMessageObjectsFromList() -> Array<OrayParameter4_Swift<T1, T2, T3, T4>> {
        var result : Array<OrayParameter4_Swift<T1, T2, T3, T4>>? = nil
        
        self.withLock(messageLock, f: {
            result = Array<OrayParameter4_Swift<T1, T2, T3, T4>>(messageList!)
            messageList?.removeAll()
        })
        
        DispatchQueue.global(qos: .default).async {
            self.delegate?.messageCountDecreased?(countNumber: UInt(result!.count))
        }
        
        return result!
    }
    
    public func removeMessageObjectAtIndex(index: Int) -> OrayParameter4_Swift<T1, T2, T3, T4>?{
        var result: OrayParameter4_Swift<T1, T2, T3, T4>? = nil
        self.withLock(messageLock, f: {
            if index > -1 && index < messageList!.count {
                result = messageList![index]
                messageList?.remove(at: index)
            }
        })
        
        DispatchQueue.global(qos: .default).async {
            self.delegate?.messageCountDecreased?(countNumber: 1)
        }
        
        return result
    }
    
    public func filterParameter(_ filterFunc: (OrayParameter4_Swift<T1, T2, T3, T4>)->Bool) -> Array<OrayParameter4_Swift<T1, T2, T3, T4>>? {
        var result: Array<OrayParameter4_Swift<T1, T2, T3, T4>>? = nil
        self.withLock(messageLock, f: {
            result = messageList?.filter(filterFunc)
        })
        return result
    }
    
    public func lastMessageObject() -> OrayParameter4_Swift<T1, T2, T3, T4>? {
        var result: OrayParameter4_Swift<T1, T2, T3, T4>? = nil
        
        self.withLock(messageLock, f: {
            result = messageList?.last
        })
        
        return result
    }
}

public class UnhandleGroupMessageBox_Swift<T1, T2, T3>: UnhandleMessageBox_Swift {
    private let GROUP_FEILD_NAME = "group"
    private let MESSAGE_LIST_FRIEND_NAME = "messageList"
    private var messageList: Array<OrayParameter3_Swift<T1, T2, T3>>? = nil
    public var group: String?
    public override var count: Int {
        var result: Int = 0
        self.withLock(messageLock, f: {
            result = messageList!.count
        })
        return result
    }
    
    public init(groupId: String) {
        super.init()
        group = groupId
        messageList = Array<OrayParameter3_Swift<T1, T2, T3>>()
    }
    public required init?(coder: NSCoder) {
        super.init(coder: coder)
        group = coder.decodeObject(forKey: GROUP_FEILD_NAME) as? String
        messageList = coder.decodeObject(forKey: MESSAGE_LIST_FRIEND_NAME) as? Array<OrayParameter3_Swift<T1, T2, T3>>
    }
    
    
    public override func encode(with coder: NSCoder) {
        super.encode(with: coder)
        coder.encode(group, forKey: GROUP_FEILD_NAME)
        coder.encode(messageList, forKey: MESSAGE_LIST_FRIEND_NAME)
    }
    
    
    
    public func addMessageObject(msgObj: OrayParameter3_Swift<T1, T2, T3>) {
        self.withLock(messageLock, f: {
            messageList?.append(msgObj)
        })
        DispatchQueue.global(qos: .default).async {
            self.delegate?.messageCountIncreased?(countNumber: 1)
        }
    }
    
    public func removeMessageObjectsFromList() -> Array<OrayParameter3_Swift<T1, T2, T3>> {
        var result:Array<OrayParameter3_Swift<T1, T2, T3>>? = nil
        
        self.withLock(messageLock, f: {
            result = Array<OrayParameter3_Swift<T1, T2, T3>>(messageList!)
            messageList?.removeAll()
        })
        DispatchQueue.global(qos: .default).async {
            self.delegate?.messageCountDecreased?(countNumber: UInt(result!.count))
        }
        return result!
    }
    
    public func removeMessageObjectAtIndex(index: Int) -> OrayParameter3_Swift<T1, T2, T3>?{
        var result: OrayParameter3_Swift<T1, T2, T3>? = nil
        self.withLock(messageLock, f: {
            if index > -1 && index < messageList!.count {
                result = messageList![index]
                messageList?.remove(at: index)
            }
        })
        
        DispatchQueue.global(qos: .default).async {
            self.delegate?.messageCountDecreased?(countNumber: 1)
        }
        
        return result
    }
    
    public func lastMessageObject() -> OrayParameter3_Swift<T1, T2, T3>? {
        var result: OrayParameter3_Swift<T1, T2, T3>? = nil
        
        self.withLock(messageLock, f: {
            result = messageList?.last
        })
        
        return result
    }
}
