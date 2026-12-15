//
//  File.swift
//  TalkBase
//
//  Created by Lawrence Zhang on 2021/5/31.
//

import Foundation
import TalkCommon
@objc public class TalkBaseHelper: NSObject, ITalkBaseHelper {
    public func doCreateGroup(creatorId: String, groupId: String, groupName: String, announce: String, members: [String], isPrivate: Bool) -> IOrayGroup {
        let memStr: String = members.joined(separator: ",")
        return GGTalkGroupEntity(groupId: groupId, groupName: groupName, creator: creatorId, announce: announce, members: memStr, privateFlag: isPrivate)
    }
    
    @objc public var key4MessageEncrypt: String? {
        return nil
    }
    
    public func recognizeByUnitId(unitId: String) -> OrayUnitType {
        if unitId.hasPrefix(FunctionOptions.prefixGroupId) {
            return OrayUnitType.Group
        }
        
        if unitId.hasPrefix(FunctionOptions.prefixOrgId) {
            return OrayUnitType.Org
        }
        
        return OrayUnitType.User
    }
    
    
}
