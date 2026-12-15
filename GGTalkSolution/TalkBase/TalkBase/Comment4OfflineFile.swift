//
//  Comment4OfflineFile.swift
//  TalkBase
//
//  Created by Lawrence Zhang on 2021/1/1.
//

import Foundation
import ESFramework_M
@objc public class Comment4OfflineFile: NSObject {
    private static let prefix: String = "OfflineFile:"
    
    @objc(parseUserIdByComment:) public static func parseUserId(comment: String) -> String? {
        var senderType: ClientTypeEnum = Others
        
        return self.parseUserId(comment: comment, senderType: &senderType)
    }
    
    @objc(parseUserIdByComment:withOutClientType:) public static func parseUserId(comment: String, senderType: UnsafeMutablePointer<ClientTypeEnum>) -> String? {
        if(comment == "" || !comment.starts(with: prefix)) {
            senderType.pointee = Others
            return nil
        }
        
        let range:Range? = comment.range(of: prefix)
        
        if(range != nil) {
            let tmp: String = String(comment[range!.upperBound...])
            let ary:[Substring] = tmp.split(separator: "-")
            senderType.pointee = ClientTypeEnum(Int32(ary[0])!)
            return String(ary[1])
        }
        else {
            senderType.pointee = Others
            return nil
        }
    }
    
    @objc(buildCommentBySenderId:withSenderType:) public static func buildComment(userId: String, senderType: ClientTypeEnum) -> String{
        return "\(prefix)\(senderType.rawValue)-\(userId)"
    }
    @objc(buildCommentBySenderId:) public static func buildComment(userId: String) -> String {
        return "\(prefix)\(userId)"
    }
}

