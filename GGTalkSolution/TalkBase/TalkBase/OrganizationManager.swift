//
//  OrganizationManager.swift
//  TalkBase
//
//  Created by Lawrence Zhang on 2021/5/20.
//

import Foundation
import ESFrameworkBoots_M.ObjectManager
import ESFrameworkBoots_M

@objc public protocol OrganizationManagerDelegate {
    @objc(orgItemAdded:) optional func orgItemAdded(item: IOrayOrgItem)
    @objc(orgItemChanged:)  optional func orgItemChanged(item: IOrayOrgItem)
    @objc(orgItemDeleted:) optional func orgItemDeleted(itemName: String)
}


public class OrganizationManager_Swift<TOrg: IOrayOrgItem>: NSObject {
    private var version: Int32 = 0
    private var itemManager: ObjectManager<NSString, TOrg>?
    private var lock: NSLock = NSLock()
    public init(list: Array<TOrg>, version: Int32) {
        self.version = version
        itemManager = ObjectManager()
        for it in list {
            itemManager?.add(it, byKey: it.orgId as NSString)
        }
    }
    
    public weak var delegate: OrganizationManagerDelegate?
    
    public func getItems() -> Array<TOrg> {
        return itemManager?.getAllReadonly() as! Array<TOrg>
    }
    
    public func getById(itemId: String) -> TOrg {
        return itemManager?.get(itemId as NSString) as! TOrg
    }
    
    public func addOrgItem(item:TOrg) {
        if (itemManager!.contains(item.orgId as NSString)) {
            return
        }
        
        itemManager?.add(item, byKey: item.orgId as NSString)
        
        self.withLock(lock, f: {
            version += 1
        })

        
        DispatchQueue.global(qos: .default).async {
            self.delegate?.orgItemAdded?(item: item)
        }
    }
    
    public func updateOrgItem(item: TOrg) {
        if !itemManager!.contains(item.orgId as NSString) {
            return
        }
        
        itemManager?.add(item, byKey: item.orgId as NSString)
        
        self.withLock(lock, f: {
            version += 1
        })
        
        
        DispatchQueue.global(qos: .default).async {
            self.delegate?.orgItemChanged?(item: item)
        }
    }
    
    public func deleteOrgItem(itemId: String) {
        itemManager?.remove(itemId as NSString)
        self.withLock(lock, f: {
            version += 1
        })

        DispatchQueue.global(qos: .default).async {
            self.delegate?.orgItemDeleted?(itemName: itemId)
        }
    }
    
    public func getOrgNameById(orgId: String) -> String {
        let orgItem: IOrayOrgItem? = self.getById(itemId: orgId)
        
        return orgItem!.name
    }
    
    public func getOrgFullNameById(orgId: String) -> String {
        let item: IOrayOrgItem? = self.getById(itemId: orgId)
        if (item == nil) {
            return String.empty
        }
        
        let idArray: Array<String> = (item?.orgFullPath.components(separatedBy: FunctionOptions.orgPathSeparator))!
        var nameArray: Array<String> = Array<String>()
        for it in idArray {
            nameArray.append(self.getOrgNameById(orgId: it))
        }
        
        return nameArray.joined(separator: FunctionOptions.orgPathSeparator)
    }
}
