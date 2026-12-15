//
//  ChatListSubItemCollection.swift
//  OrayTalkGUI
//
//  Created by Lawrence Zhang on 2021/7/25.
//

import Foundation

@objc public class ChatListSubItemCollection: NSEnumerator {
    
    @objc public private(set) var subItemsList: Array<ChatListSubItem>?
    
    private var tmpList: Array<ChatListSubItem>?
    private var currentIndex: Int = -1
    private var owner: ChatListItem?
    private let listLock: NSLock = NSLock()
    public private(set) var currentUserId: String?
    @objc(initWithOwner:currentUserId:) public init(owner: ChatListItem, currentUserId: String) {
        super.init()
        self.owner = owner
        subItemsList = Array()
        self.currentUserId = currentUserId
    }
    
    @objc override public var allObjects: [Any] {
        get {
            self.withLock(listLock, f: {
                tmpList = Array(self.subItemsList!)
            })
            
            return tmpList!
        }
    }
    
    @objc override public func nextObject() -> Any? {
        var result: ChatListSubItem? = nil
        self.withLock(listLock, f: {
            if currentIndex == -1 {
                tmpList = Array(self.subItemsList!)
                currentIndex += 1
                result = tmpList![currentIndex]
            }
            else if currentIndex == tmpList!.count - 1{
                currentIndex = -1
            }
            else {
                currentIndex += 1
                result = tmpList![currentIndex]
            }
            /*
            if tmpList != nil && currentIndex < subItemsList!.count - 1 && currentIndex > -2 {
                currentIndex += 1
                result = self.tmpList![currentIndex]
            }
            else {
                currentIndex = -1
                tmpList = nil
            }*/
        })
        
        return result
    }
    
    @objc public func getSubItemsList() -> [ChatListSubItem] {
        self.withLock(listLock, f: {
            tmpList = Array(self.subItemsList!)
        })
        
        return tmpList!
    }
    
    @objc(compareWithX:withY:) public func compare(x: ChatListSubItem, y: ChatListSubItem) -> ComparisonResult {
        if x == y {
            return .orderedSame
        }
        
        if owner?.ownerChatListBox!.tag != nil {
            if x.nickname == owner!.ownerChatListBox!.tag!.description {
                return .orderedAscending
            }
            
            if y.nickname == owner!.ownerChatListBox!.tag!.description {
                return .orderedDescending
            }
        }
        
        if x.chatStatus == .OffLine && y.chatStatus == .OffLine {
            return x.displayName!.compare(y.displayName!)
        }
        
        if x.chatStatus != .OffLine && y.chatStatus != .OffLine {
            return x.displayName!.compare(y.displayName!)
        }
        
        if x.chatStatus != .OffLine {
            return .orderedAscending
        }
        
        return .orderedSame
    }
    
    @objc(sortUsingComparator:) public func sortUsingComparator(cmptr: compareChatListSubItemDelegate?) {
        self.withLock(listLock, f: {
            if cmptr != nil {
                self.subItemsList?.sort(by: cmptr!)
            }
            else {
                let sort: NSSortDescriptor = NSSortDescriptor(key: "self", ascending: false)
                self.subItemsList = ((self.subItemsList! as NSArray).sortedArray(using: [sort]) as! Array<ChatListSubItem>)
            }
        })
    }
    
    @objc public func sort() {
        self.sortUsingComparator(cmptr: nil)
    }
    
    @objc(add:) public func add(subItem: ChatListSubItem) {
        self.withLock(listLock, f: {
            if !self.subItemsList!.contains(subItem) {
                subItem.ownerListItem = owner
                self.subItemsList?.append(subItem)
            }
        })
    }
    
    @objc(contains:) public func contains(subItem: ChatListSubItem) -> Bool {
        var result: Bool = false
        self.withLock(listLock, f: {
            result = self.subItemsList!.contains(subItem)
        })
        return result
    }
    @objc(indexOfWithItem:) public func indexOfWithItem(subItem: ChatListSubItem) -> Int {
        var index: Int? = -1
        self.withLock(listLock, f: {
            index = self.subItemsList!.firstIndex(where: {it in
                return it == subItem
            })
        })
        
        return index == nil ? -1 : index!
    }
    
    @objc(insertItem:atIndex:) public func insertItem(subItem: ChatListSubItem, index: UInt) {
        self.withLock(listLock, f: {
            if self.subItemsList!.contains(subItem) {
                self.subItemsList!.removeAll(where: {it in
                    it == subItem
                })
            }
            subItem.ownerListItem = owner
            if self.subItemsList!.count == 0 {
                self.subItemsList!.append(subItem)
            }
            else {
                if index == 0 {
                    self.subItemsList!.insert(subItem, at: 0)
                }
                else if index >= self.subItemsList!.count {
                    self.subItemsList!.append(subItem)
                }
                else {
                    self.subItemsList!.insert(subItem, at: Int(index))
                }
            }
        })
    }
    
    @objc(removeItem:) public func removeItem(subItem: ChatListSubItem) {
        self.withLock(listLock, f: {
            self.subItemsList!.removeAll(where: {it in
                return it == subItem
            })
        })
    }
    
    @objc(removeAtIndex:)public func removeAtIndex(index: UInt) {
        self.withLock(listLock, f: {
            if self.subItemsList!.count == 0 || index >= self.subItemsList!.count {
                return
            }
            self.subItemsList?.remove(at: Int(index))
        })
    }
    
    @objc public func getOnlineNumber() -> UInt {
        var count: UInt = 0
        self.withLock(listLock, f: {
            self.subItemsList!.forEach({it in
                if it.chatStatus != .OffLine {
                    count += 1
                }
            })
        })
        
        return count
    }
    
    @objc public var count: UInt {
        get {
            var result: UInt = 0
            self.withLock(listLock, f: {
                result = UInt(self.subItemsList!.count)
            })
            return result
        }
    }
    
    @objc(addAccordingToStatus:)public func addAccordingToStatus(subItem: ChatListSubItem) -> UInt{
        if subItem.chatStatus == .OffLine {
            self.add(subItem: subItem)
            return self.count - 1
        }
        
        var i: UInt = 0
        let num = self.count
        while i < num {
            if subItem.chatStatus.rawValue <= self.subItemsList![Int(i)].chatStatus.rawValue && self.subItemsList![Int(i)].ID! != currentUserId! {
                self.insertItem(subItem: subItem, index: i)
                return UInt(i)
            }
            i += 1
        }
        self.add(subItem: subItem)
        return self.count - 1
    }
    
    @objc(addRange:)public func addRange(subItems: Array<ChatListSubItem>) {
        if subItems.count == 0 {
            return
        }
        self.withLock(listLock, f: {
            for it in subItems {
                if !self.subItemsList!.contains(it) {
                    it.ownerListItem = owner
                    self.subItemsList!.append(it)
                }
            }
        })
    }
    
    @objc public func clear() {
        self.withLock(listLock, f: {
            self.subItemsList?.removeAll()
        })
    }
    
    @objc(objectAtIndex:)public func objectAtIndex(index: UInt) -> ChatListSubItem?{
        if index >= self.count || self.count == 0 {
            return nil
        }
        
        var result: ChatListSubItem? = nil
        self.withLock(listLock, f: {
            result = self.subItemsList![Int(index)]
        })
        return result
    }
}
