//
//  ChatMessageRecord.swift
//  TalkBase
//
//  Created by Lawrence Zhang on 2021/1/1.
//


import Foundation
import TalkCommon

@objc public class ChatMessageRecord: NSObject {
    @objc public var speakerId: String
    @objc public var audienceId: String
    @objc public var unitType: OrayUnitType
    @objc public var content: Data?
    @objc public var occureTime: Date?
    @objc public var chatMessageType: ChatMessageType
    @objc public var messageId: String?
    
    @objc public override init() {
        speakerId = ""
        audienceId = ""
        unitType = .User
        chatMessageType = .Text
        occureTime = Date()
    }
    
    
    
    @objc(initFromSpeaker:toAudience:unitType:content:messageType:occurTime:) public init(speakerId: String, audienceId: String, unitType: OrayUnitType, content: Data, chatMessageType: ChatMessageType, occurTime: Date) {
        self.speakerId = speakerId
        self.audienceId = audienceId
        self.unitType = unitType
        self.content = content
        self.chatMessageType = chatMessageType
        self.occureTime = occurTime
    }
}

@objc public class ChatRecordPage: NSObject {
    @objc public var totalCount: Int32 = 0
    @objc public var pageIndex: Int32 = 0
    @objc public var content: Array<ChatMessageRecord>?
    
    @objc public override init() {
        
    }
    
    @objc(initWithTotal:index:page:) public init(total: Int32, index: Int32, page: Array<ChatMessageRecord>) {
        self.totalCount = total
        self.pageIndex = index
        self.content = page
    }
}

