//
//  FunctionOptions.swift
//  TalkBase
//
//  Created by Lawrence Zhang on 2021/1/2.
//

import Foundation
import UIKit
import TalkCommon
@objc public class FunctionOptions: NSObject {
    @objc public static let blackListCatalogName: String = "黑名单"
    @objc public static let defaultFriendCatalog: String = "我的好友"
    @objc public static let defaultGroupCatalog: String = "我的群"
    @objc public static let orgPathSeparator: String = "."
    @objc public static let prefixOrgId: String = "#"
    @objc public static let prefixGroupId: String = "*"
    @objc public static let commaSeperator: String = ","
    @objc public static let registActionToken: String = "#Reg:";
    @objc public static let getRegistCodeToken: String = "#GetRegCode:"
    @objc public static let getResetPasswordCodeToken: String = "#GetResetPasswordCode:"
    @objc public static let resetPasswordActionToken: String = "#ResetPassword:"
    @objc public static let orgSystemNotify: Bool = true
    @objc public static let shortcutResponse: Bool = true
    @objc public static let friendCommentName: Bool = true
    @objc public static let blackList: Bool = true
    @objc public static let offlineGroupOrgChatMessage: Bool = true
    @objc public static let orgStartLevelInView: Int32 = 0
    @objc public static let contactsCareType: ContactsCareType = .All
    @objc public static let headImageLength: Int32 = 100
    @objc public static func getHeadImageSize() -> CGSize {
        return CGSize(width: Int(self.headImageLength), height: Int(self.headImageLength))
    }
}



    

    

    



    

    

    

    

    

    

    

    

    

    

    

    

    

    
