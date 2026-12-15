//
//  RATreeModel.swift
//  OrayTalkGUI
//
//  Created by Lawrence Zhang on 2021/8/1.
//

import Foundation
@objc public class RATreeModel: NSObject {
    private var children: Array<RATreeModel>?
    private let lock: NSLock = NSLock()
    
    @objc public static let FIELD_NAME_NODEITEM: String = "nodeItem"
    @objc public var parentNode: RATreeModel?
    @objc public var nodeItem: AnyObject?
    @objc public var isExpand: Bool = false
    @objc public  var childrenCount: UInt {
        get {
            var result: UInt = 0
            self.withLock(lock, f: {
                result = UInt(self.children!.count)
            })
            return result
        }
    }
    
    @objc(initWithNode:withParent:) public init(node: AnyObject, parent: RATreeModel?) {
        super.init()
        self.nodeItem = node
        self.children = Array()
        self.parentNode = parent
    }
    
    
    @objc(addChildNode:) public func addChildNode(childNode: RATreeModel) {
        self.withLock(lock, f: {
            if !self.children!.contains(childNode) {
                self.children!.append(childNode)
            }
        })
    }
    @discardableResult
    @objc(indexInChildren:) public func indexInChildren(childNode: RATreeModel) -> Int {
        var result: Int?
        self.withLock(lock, f: {
            result = self.children!.firstIndex(where: { it in
                return it == childNode
            })
        })
        
        return result == nil ?  -1 : result!
    }
    
    @objc(removeChildNode:) public func removeChildNode(childNode: RATreeModel) {
        self.withLock(lock, f: {
            self.children!.removeAll(where: {it in
                return it == childNode
            })
        })
    }
    
    @objc(objectAtIndex:) public func objectAtIndex(index: UInt)-> RATreeModel? {
        var result: RATreeModel?
        self.withLock(lock, f: {
            if index < self.children!.count {
                result = self.children![Int(index)]
            }
        })
        
        return result
    }
    @objc(containsChild:) public func containsChild(childNode: RATreeModel) -> Bool {
        var result: Bool = false
        self.withLock(lock, f: {
            result = self.children!.contains(childNode)
        })
        
        return result
    }
}

/*
 @interface RATreeModel : NSObject
 {
     NSMutableArray<RATreeModel*>* _children;
     NSLock* _locker;
 }
 @property (nonatomic, strong, readonly, class)NSString* FIELD_NAME_NODEITEM;
 @property (nonatomic,strong)id nodeItem;
 @property (nonatomic, strong)RATreeModel* parentNode;
 @property (nonatomic)BOOL isExpand;
 @property (nonatomic, readonly)NSUInteger childrenCount;
 -(id)initWithNode:(id)node children:(NSArray<RATreeModel *> *)array withParent:(RATreeModel*)parent;
 -(NSUInteger)indexInChildren:(RATreeModel*)childNode;
 -(void)addChildNode:(RATreeModel*)childNode;
 -(void)removeChildNode:(RATreeModel*)childNode;
 -(RATreeModel*)objectAtIndex:(NSUInteger)index;
 -(BOOL)containsChild:(RATreeModel*)childNode;
 
 -(NSUInteger)childrenCount
 {
     NSUInteger result = 0;
     [_locker lock];
     result = _children == nil ? 0 : _children.count;
     [_locker unlock];
     
     return result;
 }
 @end

 */
