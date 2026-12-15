//
//  OrganizationBag.swift
//  TalkBase
//
//  Created by Lawrence Zhang on 2021/5/24.
//

import Foundation
public class OrganizationBag_Swift<TOrg: IOrayOrgItem>: NSObject, NSCoding {
    private let FIELDNAME_ITEM_LIST: String = "itemList";
    private let FIELDNAME_ITEM_VERSION: String = "version";
    public func encode(with coder: NSCoder) {
        coder.encode(itemList, forKey: self.FIELDNAME_ITEM_LIST)
        coder.encode(version, forKey: self.FIELDNAME_ITEM_VERSION)
    }
    
    public required init?(coder: NSCoder) {
        itemList = coder.decodeObject(forKey: FIELDNAME_ITEM_LIST) as? Array<TOrg>
        version = coder.decodeInt32(forKey: FIELDNAME_ITEM_VERSION)
    }
    
    public override init() {
        
    }
    
    public init(list: Array<TOrg>, version: Int32) {
        self.itemList = list
        self.version = version
    }
    
    public var itemList: Array<TOrg>?
    public var version: Int32 = 0
}
