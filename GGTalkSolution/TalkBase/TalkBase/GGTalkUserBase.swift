//
//  GGTalkUserEntity.swift
//
//  Created by Lawrence Zhang on 2021/1/14.
//

import Foundation
import ESFrameworkBoots_M
import UIKit
import TalkCommon

@objc open class GGTalkUserBase: NSObject, IOrayUser, IOrayUnit, NSCoding {
    open func encode(with coder: NSCoder) {
        
    }
    
    public required init?(coder: NSCoder) {
        
    }
    public override init() {
        
    }
    
    @objc public var groups: String = ""
    @objc public var userId: String = ""
    @objc public var commentNames: String = ""
    @objc public var passwordMD5: String?
    @objc public var commentName: String?
    @objc public var version: Int32 = 0
    @objc public var userStatus: OrayUserStatus = .Online
    @objc public var userState: OrayUserState = .normal
    @objc public var createTime: Date?
    @objc public var orgId: String = ""
    @objc public var signature: String = ""
    @objc public var name: String = ""
    @objc open var lastWordsRecord: LastWordsRecord?
    @objc public var unitType: OrayUnitType {
        get{
            return.User
        }
    }
    @objc public var displayName: String {
        get {
            if self.commentName != nil && !self.commentName!.isEmpty {
                return self.commentName!
            }
            
            return self.name
        }
    }
    
    @objc public var ID: String {
        get {
            return self.userId
        }
    }
    
    @objc public var isUser: Bool {
        get {
            return true
        }
    }
    @objc public var isGroup: Bool {
        get {
            return false
        }
    }
    
    private var _headImageIndex: Int32 = 0
    @objc public var headImageIndex: Int32 {
        get {
            return _headImageIndex
        }
        set {
            _headImageIndex = newValue
            _headImage = nil
            _headImageGrey = nil
        }
    }
    private var _headImage: UIImage?
    @objc public var headImage: UIImage? {
        get {
            if _headImage == nil && _headImageData != nil {
                _headImage = UIImage(data: _headImageData!)
            }
            
            return _headImage
        }
    }
    
    private var _headImageGrey: UIImage?
    @objc public var headImageGrey: UIImage? {
        get {
            if _headImageGrey == nil && _headImageData != nil {
                _headImageGrey = self.grayishImage(data: _headImageData!)
            }
            
            return _headImageGrey
        }
    }
    
    private func grayishImage(data: Data) -> UIImage? {
        let inputImage: UIImage? = UIImage(data: data)
        if inputImage == nil {
            return inputImage
        }
        
        UIGraphicsBeginImageContext(inputImage!.size)
        let imageRect: CGRect = CGRect(x: 0, y: 0, width: inputImage!.size.width, height: inputImage!.size.height)
        inputImage!.draw(in: imageRect, blendMode: .luminosity, alpha: 1.0)
        let result: UIImage? = UIGraphicsGetImageFromCurrentImageContext()
        UIGraphicsEndImageContext()
        return result
    }
    
    
    private var rwLock:  pthread_rwlock_t = {
        var tmpLocker = pthread_rwlock_t()
        pthread_rwlock_init(&tmpLocker, nil)
        return tmpLocker
    }()
    
    private var _groupList: [String]? = nil
    
    @objc public var groupList: [String] {
        get {
            
            if( _groupList == nil) {
                self.withWrite(rwlock: &rwLock, f: {
                    if _groupList == nil {
                        _groupList = [String]()
                        _groupList!.append(contentsOf: groups.components(separatedBy: ","))
                    }
                })
            }
            
            return _groupList!
        }
    }
    private var _friends: String? = nil
    @objc public var friends: String? {
        get {
            var result: String?
            self.withRead(rwlock: &rwLock, f: {() -> Void in
                result = _friends
            })
            return result
        }
        set {
           // print(newValue)
            self.withWrite(rwlock: &rwLock, f: {
                _friends = newValue
                _friendDictionary = nil
                _allFriendList = nil
            })
        }
    }
    
    private var _friendDictionary: Dictionary<String, [String]>?
    @objc public var friendDictionary: Dictionary<String, [String]> {
        get {
            
            if (self._friendDictionary == nil) {
                self.withWrite(rwlock: &rwLock, f: {
                    if (self._friendDictionary == nil) {
                        if (_friends == nil || _friends!.isEmpty) {
                            _friends = FunctionOptions.defaultFriendCatalog + ":"
                            if (FunctionOptions.blackList) {
                                _friends = _friends?.appending(";\(FunctionOptions.blackListCatalogName):")
                            }
                        }
                        
                        self._friendDictionary = Dictionary()
                        let catalogs: [String] = _friends!.components(separatedBy: ";")
                        
                        for catalog: String in catalogs {
                            if(catalog.isEmpty) {
                                break
                            }
                            let ary: [String] = catalog.components(separatedBy: ":")
                            let catalogName: String = ary[0]
                            var friendListSplitted: Array<String> = Array()
                            if ary[1] != "" {
                                friendListSplitted = ary[1].components(separatedBy: ",")
                            }
                            //let friendListSplitted: [String] = ary[1].components(separatedBy: ",")
                            self._friendDictionary![catalogName] = friendListSplitted
                        }
                        
                        if (FunctionOptions.blackList) {
                            if (!self._friendDictionary!.keys.contains(FunctionOptions.blackListCatalogName)) {
                                self._friendDictionary![FunctionOptions.blackListCatalogName] = [String]()
                            }
                        }
                    }
                })
            }
            
            
            return self._friendDictionary!
        }
    }
    
    @objc deinit{
        pthread_rwlock_destroy(&rwLock);
    }
    
    @objc(getFriendCatalogWithFriend:) public func getFriendCatalogWithFriend(friendId: String) -> String? {
        
        return self.friendDictionary.keys.first(where: {(key: String) -> Bool in
            return self.friendDictionary[key]!.contains(friendId)
        })
    
    }
    
    private var _commandNameDictionary: Dictionary<String, String>?
    
    @objc public var commandNameDictionary: Dictionary<String, String> {
        get {
            
            if(_commandNameDictionary == nil) {
                self.withWrite(rwlock: &rwLock, f: {
                    if(_commandNameDictionary == nil) {
                        _commandNameDictionary = Dictionary()
                        if (self.commentNames.isEmpty) {
                            
                        }
                        else {
                            let pair: [String] = self.commentNames.components(separatedBy: ";")
                            pair.forEach({(pairString: String) in
                                let keyValue: [String] = pairString.components(separatedBy: ":")
                                if (keyValue.count > 1) {
                                    _commandNameDictionary![keyValue[0]] = keyValue[1]
                                }
                            })
                        }
                    }
                })
            }
           
            return _commandNameDictionary!
        }
    }
    
    @objc(getUnitCommentNameWithUnit:) public func getUnitCommentNameWithUnit(unitId: String) -> String? {
        if (self.commandNameDictionary.keys.contains(unitId)) {
            return self.commandNameDictionary[unitId]
        }
        return nil
    }
    
    @objc(isFriend:) public func isFriend(userId: String) -> Bool {
        if (userId == self.userId) {
            return true
        }
        for tmp: [String] in self.friendDictionary.values {
            if (tmp.contains(userId)) {
                return true
            }
        }
        
        return false
    }
    @objc(isFriend4UserId:) public func isFriend4UserId(userId: String) -> Bool {
        for tmp: [String] in self.friendDictionary.values {
            if (tmp.contains(userId)) {
                return true
            }
        }
        
        return false
    }
    
    private var _allFriendList: [String]?
    @objc public func getAllFriendList() -> [String] {
       
        if (_allFriendList == nil) {
            self.withWrite(rwlock: &rwLock, f: {
                if(_allFriendList == nil) {
                    var list: [String] = [String]()
                    self.friendDictionary.values.forEach({(tmp: [String]) in
                        list.append(contentsOf: tmp)
                    })
                    
                    _allFriendList = list
                }
                
            })
        }
        return _allFriendList!
    }
    
    @objc public func getFriendCatalogList() -> [String] {
        return Array(self.friendDictionary.keys)
    }
    
    @objc(changeHeadImageWithIndex:withImage:) public func changeHeadImageWithIndex(defaultHeadImageIndex: Int32, customizedHeadImage: Data) {
        _headImageIndex = defaultHeadImageIndex
        self.headImageData = customizedHeadImage
    }
    
    private var _partialCopy: GGTalkUserBase?
    @objc public var partialCopy: IOrayUser {
        get {
            if _partialCopy == nil {
                _partialCopy = self.copy() as? GGTalkUserBase
                _partialCopy!.commentNames = ""
                _partialCopy!.groups = ""
                _partialCopy!.friends = ""
            }
            
            _partialCopy?.userStatus = self.userStatus
            
            return _partialCopy!
        }
    }
    
    private var _headImageData: Data?
    @objc public var headImageData: Data? {
        get {
            return _headImageData
        }
        set {
            _headImageData = newValue
            self._headImage = nil
            self._headImageGrey = nil
        }
    }
    
    
    @objc(addFriendWithFriendId:to:) public func addFriendWithFriendId(friendId: String, catalog: String) {
        
        if !self.friendDictionary.keys.contains(catalog) {
            return
        }
        
        if self.friendDictionary[catalog]!.contains(friendId) {
            return
        }
        self.withWrite(rwlock: &rwLock, f: {
            self._friendDictionary![catalog]!.append(friendId)
            
            self._friends = self.getFriendsVal(friendDic: self.friendDictionary)
            _allFriendList = nil
        })
    }
    
    private func getFriendsVal(friendDic: Dictionary<String, [String]>) -> String {
        var sb: String = String()
        var count: Int = 0
        
        for key: String in friendDic.keys {
            if count > 0 {
                sb.append(";")
            }
            
            let valueForKey: [String] = friendDic[key]!
            let ff: String = valueForKey.joined(separator: ",")
            sb.append("\(key):\(ff)")
            count += 1
        }
        
        return sb
    }
    
    @objc(removeFriend:) public func removeFriend(friendId: String) {
        
        var tmpDic: Dictionary<String, [String]> = self.friendDictionary
        for key in tmpDic.keys {
            if tmpDic[key]!.contains(friendId) {
                tmpDic[key]!.remove(at: tmpDic[key]!.firstIndex(of: friendId)!)
            }
        }
        self.withWrite(rwlock: &rwLock, f: {
            _friendDictionary = tmpDic
            
            self._friends = self.getFriendsVal(friendDic: self.friendDictionary)
            _allFriendList = nil
        })
    }
    
    @objc(changeFriendCatalogFrom:to:)public func changeFriendCatalogFrom(oldName: String, newName: String) {
        if (!self.friendDictionary.keys.contains(oldName)) {
            return
        }
        var tmpDic: Dictionary<String, [String]> = self.friendDictionary
        
        var merged: [String] = [String]()
        if tmpDic.keys.contains(newName) {
            merged = tmpDic[newName]!
            tmpDic.removeValue(forKey: newName)
        }
        
        var tmpFriends: [String] = tmpDic[oldName]!
        tmpFriends.append(contentsOf: merged)
        tmpDic.removeValue(forKey: oldName)
        tmpDic[newName] = tmpFriends
        
        self.withWrite(rwlock: &rwLock, f: {
            _friendDictionary = tmpDic
            self._friends = self.getFriendsVal(friendDic: self.friendDictionary)
        })
    }
    
    @objc(addFriendCatalog:) public func addFriendCatalog(name: String) {
        if(self.friendDictionary.keys.contains(name)) {
            return
        }
        
        var tmpDic: Dictionary<String, [String]> = self.friendDictionary
        tmpDic[name] = [String]()
        self.withWrite(rwlock: &rwLock, f: {
            _friendDictionary = tmpDic
            self._friends = self.getFriendsVal(friendDic: self.friendDictionary)
        })
    }
    
    @objc(removeFriendCatalog:) public func removeFriendCatalog(name: String) {
        if !self.friendDictionary.keys.contains(name) || name == FunctionOptions.blackListCatalogName || name == FunctionOptions.defaultFriendCatalog {
            return
        }
        var tmpDic: Dictionary<String, [String]> = self.friendDictionary
        tmpDic.removeValue(forKey: name)
        self.withWrite(rwlock: &rwLock, f: {
            _friendDictionary = tmpDic
            self._friends = self.getFriendsVal(friendDic: self.friendDictionary)
        })
        
    }
    
    @objc(moveFriend:fromCatalog:toCatalog:) public func moveFriend(friendId: String, oldCatalog: String, newCatalog: String) {
        if (!self.friendDictionary.keys.contains(oldCatalog) || !self.friendDictionary.keys.contains(newCatalog)) {
            return
        }
        
        var tmpDic: Dictionary<String, [String]> = self.friendDictionary
        let index: Int? = tmpDic[oldCatalog]!.firstIndex(of: friendId)
        if (index != nil) {
            tmpDic[oldCatalog]?.remove(at: index!)
        }
        
        if !tmpDic[newCatalog]!.contains(friendId) {
            tmpDic[newCatalog]!.append(friendId)
        }
        
        self.withWrite(rwlock: &rwLock, f: {
            _friendDictionary = tmpDic
            self._friends = self.getFriendsVal(friendDic: self.friendDictionary)
        })
    }
    
    @objc(joinGroup:)public func joinGroup(groupId: String) {
        
        if self.groupList.contains(groupId) {
            return
        }
        self.withWrite(rwlock: &rwLock, f: {
            self._groupList?.append(groupId)
            self.groups = self.groupList.joined(separator: ",")
        })
    }
    
    @objc(quitGroup:) public func quitGroup(groupId: String) {
        self.withWrite(rwlock: &rwLock, f: {
            let index: Int? = self._groupList?.firstIndex(of: groupId)
            if(index != nil) {
                _groupList?.remove(at: index!)
                self.groups = self.groupList.joined(separator: ",")
            }
        })
    }
    
    @objc(isInBlackList:) public func isInBlackList(friendUserId: String) -> Bool {
        if !self.friendDictionary.keys.contains(FunctionOptions.blackListCatalogName) {
            return false
        }
        
        return self.friendDictionary[FunctionOptions.blackListCatalogName]!.contains(friendUserId)
    }
    
    @objc public func deletePartialCopy() {
        _partialCopy = nil
    }
    
    @objc(changeUnitCommentName:withName:) public func changeUnitCommentName(unitId: String, commentName: String) {
        var tmpDic: Dictionary<String, String> = self.commandNameDictionary
        if tmpDic.keys.contains(unitId) {
            tmpDic.removeValue(forKey: unitId)
        }
        
        if !commentName.isEmpty {
            tmpDic[commentName] = unitId
        }
        
        self.withWrite(rwlock: &rwLock, f: {
            _commandNameDictionary = tmpDic
            self.commentNames = self.buildStringByDic(dic: self.commandNameDictionary)
        })
    }
    
    private func buildStringByDic(dic: Dictionary<String, String>) -> String{
        var sb: String = String()
        var count: Int = 0
        for (key, value) in dic {
            count += 1
            sb.append("\(key):\(value)")
            
            if (count != dic.count) {
                sb.append(";")
            }
        }
        return sb
    }
    
    @objc public var onlineOrHide: Bool {
        get {
            return self.userStatus != .Offline
        }
    }
    
    @objc public var offlineOrHide: Bool {
        get {
            return self.userStatus == .Offline || self.userStatus == .Hide
        }
    }
        
    
    
    @objc(replaceOldUnit:) public func replaceOldUnit(old: IOrayUnit) {
        
    }
    
    @objc(updateBusinessInfo:) public func updateBusinessInfo(businessInfo: Dictionary<String, Data>) {
        
    }
    
    @objc public func getIdName() -> OrayParameter<NSString, NSString> {
        return OrayParameter<NSString, NSString>(t1: NSString(string: self.userId), t2: NSString(string: self.name))
    }
}

