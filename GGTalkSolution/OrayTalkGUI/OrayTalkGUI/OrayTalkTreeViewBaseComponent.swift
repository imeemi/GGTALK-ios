//
//  OrayTalkTreeViewBaseComponent.swift
//  OrayTalkGUI
//
//  Created by Lawrence Zhang on 2021/8/15.
//

import Foundation
import RATreeView
@objc public protocol OrayTalkTableViewBaseComponentDelegate {
    @objc(cellTouched:isHeaderImage:sender:) optional func cellTouched(item: AnyObject, headFlag: Bool, sender: AnyObject)
}

@objc open class OrayTalkTreeViewBaseComponent: RATreeView, RATreeViewDataSource, RATreeViewDelegate {
    @objc open func treeView(_ treeView: RATreeView, numberOfChildrenOfItem item: Any?) -> Int {
        return 0
    }
    
    @objc open func treeView(_ treeView: RATreeView, cellForItem item: Any?) -> UITableViewCell {
        return UITableViewCell()
    }
    
    @objc open func treeView(_ treeView: RATreeView, child index: Int, ofItem item: Any?) -> Any {
        return item!
    }
    
    @objc weak public var componentDelegate: OrayTalkTableViewBaseComponentDelegate?
  
    @objc public func invokeTreeViewCellTouchedEvent(item: AnyObject, headerFlag: Bool) {
        DispatchQueue.global(qos: .default).async {
            self.componentDelegate?.cellTouched?(item: item, headFlag: headerFlag, sender: self)
        }
    }
}
