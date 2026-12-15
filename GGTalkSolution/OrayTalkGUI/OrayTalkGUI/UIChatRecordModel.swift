//
//  UIChatRecordModel.swift
//  OrayTalkGUI
//
//  Created by Lawrence Zhang on 2021/8/1.
//

import Foundation
import TalkBase
import TalkCommon
@objc public class UIChatRecordModel: NSObject {
    @objc public var chatBoxContent: TextChatBoxContent?
    @objc public var speaker: IOrayTalkUser?
    @objc public var destUser: IOrayTalkUnit?
    @objc public var speakTime: Date?
    @objc public var textColor: UIColor?
    @objc public var echoFlag: Bool = false
    @objc public var isSnapchat: Bool = false
    @objc public var snapchatId: String?
    @objc public var snapchatCreatorId: String?
    @objc public var isClick: Bool = false
    @objc public var snapchatTime: UInt = 0
    @objc public var sendStatus: ChatRecordSendingStatus = .SENDING
    
    @objc(initWithContent:speaker:speakTime:destUser:textColor:) public init(context: TextChatBoxContent, speaker: IOrayTalkUser, speakTime: Date, destUser: IOrayTalkUnit, textColor: UIColor) {
        super.init()
        self.chatBoxContent = context
        self.speaker = speaker
        self.speakTime = speakTime
        self.destUser = destUser
        self.sendStatus = .OLDSEND
        self.textColor = textColor
        self.echoFlag = false
    }
    
    @objc(initWithContent:speaker:speakTime:destUser:sendStatus:textColor:) convenience public init(context: TextChatBoxContent, speaker: IOrayTalkUser, speakTime: Date, destUser: IOrayTalkUnit, sendIndicator: ChatRecordSendingStatus, textColor: UIColor) {
        self.init(context:context, speaker: speaker, speakTime: speakTime, destUser: destUser, textColor: textColor)
        self.sendStatus = sendIndicator
    }
    
    @objc(initWithContent:speaker:speakTime:destUser:textColor:isSnapchat:snapchatId:snapchatCreatorId:) convenience public init(context: TextChatBoxContent, speaker: IOrayTalkUser, speakTime: Date, destUser: IOrayTalkUnit, textColor: UIColor, isSnapchat: Bool, snapchatId: String?, snapchatCreatorId: String?) {
        self.init(context:context, speaker:speaker, speakTime: speakTime, destUser: destUser, textColor: textColor)
        self.isSnapchat = isSnapchat
        self.snapchatId = snapchatId
        self.snapchatCreatorId = snapchatCreatorId
        self.snapchatTime = 10
    }
}

