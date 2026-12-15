//
//  LogonUserList.swift
//  TalkBase
//
//  Created by Lawrence Zhang on 2021/5/24.
//

import Foundation
import UIKit
import ESFramework_M
@objc public class LogonUserInfo: NSObject {
    @objc public var userId: String?
    @objc public var userName: String?
    @objc public var password: String?
    @objc public var autoLogin: Bool = false
    @objc public var serverAddress: String?
    @objc public var rememberPassword: Bool = false
    @objc public var headerImage: UIImage?
    
    @objc(initWithUserId:withPassword:serverAddress:) public init(uId: String, pwd: String, serverAddress: String) {
        self.userId = uId
        self.password = pwd
        self.serverAddress = serverAddress
    }
    
    @objc public override init() {
        
    }
}


@objc public class LogonUsersList: NSObject, ICompactlySerializable {
    private var lock: NSLock = NSLock()
    private var addedFlag: Bool = false
    public typealias LogonUsersListBlock = (_ logonUserList: LogonUsersList)->Void;
    @objc public var logonUserListChanged: LogonUsersListBlock?
    public func getUnserializedProperties() -> [String] {
        return ["logonUserListChanged"]
    }
    @objc public var logonUsersList: Array<LogonUserInfo>?
    
    @objc public func addLogonUser(logonUser: LogonUserInfo) {
        self.withLock(lock, f: {
            if !addedFlag {
                logonUsersList?.removeAll()
                addedFlag = true
            }
            var searchedUser: LogonUserInfo? = nil
            logonUsersList?.forEach({(it: LogonUserInfo) in
                if (it.userId == logonUser.userId) {
                    searchedUser = it
                }
                else {
                    it.autoLogin = false
                }
            })
            
            if searchedUser != nil {
                logonUsersList?.removeAll(where: {(it: LogonUserInfo) -> Bool in
                    return it.userId == searchedUser!.userId
                })
            }
            logonUser.autoLogin = true
            logonUsersList!.append(logonUser)
            logonUsersList?.removeAll(where: {it -> Bool in
                return it.userId == nil
            })
            DispatchQueue.global(qos: .default).async {
                self.logonUserListChanged?(self)
            }
            //UserLocalPersistence_Swift<IOrayUser, IOrayGroup, IOrayOrgItem>.saveLogonUserList(userList: self)
        })
    }
    
    @objc public func setAddedFlag() {
        self.withLock(lock, f: {
            addedFlag = true
        })
    }
    
    @objc(updateLogonUser:name:header:) public func updateLogonUser(userId: String, name: String, header: UIImage) {
        self.withLock(lock, f: {
            let result: LogonUserInfo? = logonUsersList?.first(where: {(it: LogonUserInfo) -> Bool in
                return it.userId == userId
                    
            })
            
            result?.userName = name
            result?.headerImage = header
            //UserLocalPersistence_Swift<IOrayUser, IOrayGroup, IOrayOrgItem>.saveLogonUserList(userList: self)
            DispatchQueue.global(qos: .default).async {
                self.logonUserListChanged?(self)
            }
        })
    }
    
    @objc public func removeLogonUser(logonUser: LogonUserInfo) {
        self.withLock(lock, f: {
            if !addedFlag {
                return
            }
            
            logonUsersList?.removeAll(where: {(it: LogonUserInfo) -> Bool in
                return logonUser.userId == it.userId
            })
            
            //UserLocalPersistence_Swift<IOrayUser, IOrayGroup, IOrayOrgItem>.saveLogonUserList(userList: self)
            DispatchQueue.global(qos: .default).async {
                self.logonUserListChanged?(self)
            }
        })
    }
    
    @objc public func setAllNotAutoLogon() {
        self.withLock(lock, f: {
            for it: LogonUserInfo in logonUsersList! {
                it.autoLogin = false
               
            }
            DispatchQueue.global(qos: .default).async {
                self.logonUserListChanged?(self)
            }
        })
    }
    
    @objc public func getAutoLogonUser() -> LogonUserInfo? {
        var result: LogonUserInfo? = nil
        
        self.withLock(lock, f: {
            result = logonUsersList?.first(where: {(it: LogonUserInfo) -> Bool in
                return it.autoLogin
            })
        })
        
        return result
    }
    
    @objc public func getLatestLogonUser() -> LogonUserInfo? {
        var result: LogonUserInfo? = nil
        self.withLock(lock, f: {
            result = logonUsersList?.last
        })
        return result
    }
    
    @objc public override init() {
        logonUsersList = Array<LogonUserInfo>()
        let sample: LogonUserInfo = LogonUserInfo()
        logonUsersList?.append(sample)
        addedFlag = false
    }
}
