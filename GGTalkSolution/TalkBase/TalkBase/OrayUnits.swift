//
//  ESFrameworkBoots
//
//  Created by Lawrence Zhang on 2020/12/24.
//  Copyright © 2020 Lawrence Zhang. All rights reserved.
//

import Foundation
import ESFrameworkBoots_M
import ESFramework_M
import TalkCommon
@objc public class LastWordsRecord: NSObject, NSCoding {
    let FIELDNAME_SPEAKERID: String = "speakerID"
    let FIELDNAME_AUDIENCEID: String = "audienceID"
    let FIELDNAME_UNIT_TYPE: String = "unitType"
    let FIELDNAME_CHATCONTENT: String = "chatContent"
    let FIELDNAME_CHATTYPE: String = "chatType"
    
    public func encode(with coder: NSCoder) {
        coder.encode(self.speakerId, forKey: FIELDNAME_SPEAKERID)
        coder.encode(self.audienceId, forKey: FIELDNAME_AUDIENCEID)
        //coder.encode(self.unitType, forKey: FIELDNAME_UNIT_TYPE)
        coder.encode(self.unitType.rawValue, forKey: FIELDNAME_UNIT_TYPE)
        if (self.content != nil) {
            coder .encode(self.content, forKey: FIELDNAME_CHATCONTENT)
        }
        coder.encode(self.chatType.rawValue, forKey: FIELDNAME_CHATTYPE)
    }
    
    public required init?(coder: NSCoder) {
        self.speakerId = coder.decodeObject(forKey: FIELDNAME_SPEAKERID) as! String
        self.audienceId = coder.decodeObject(forKey: FIELDNAME_AUDIENCEID) as! String
        self.unitType =  OrayUnitType(rawValue: coder.decodeInt32(forKey: FIELDNAME_UNIT_TYPE))!
        self.chatType = ChatMessageType(rawValue: coder.decodeInt32(forKey: FIELDNAME_CHATTYPE))!
        self.content = coder.decodeObject(forKey: FIELDNAME_CHATCONTENT) as? Data
        
        super.init()
    }
    
    @objc public var speakerId: String
    @objc public var audienceId: String
    @objc public var unitType: OrayUnitType
    @objc public var content: Data?
    @objc public var chatType: ChatMessageType
    
    @objc public var chatContent: ChatBoxContent? {
        get {
            var result: ChatBoxContent? = nil
            if (self.content != nil) {
                if(self.chatType == .Text && self.content!.count != 0) {
                    let sample: TextChatBoxContent = TextChatBoxContent()
                    result = sample.deserialize(from: content!) as? TextChatBoxContent
                }
                else if(self.chatType == .AudioMsg) {
                    let sample: AudioChatBoxContent = AudioChatBoxContent()
                    result = sample.deserialize(from: content!) as? AudioChatBoxContent
                }
                else if(self.chatType == .File) {
                    let sample: FileChatBoxContent = FileChatBoxContent()
                    result = sample.deserialize(from: content!) as? FileChatBoxContent
                }
                else if(self.chatType == .Snap) {
                    let sample: SnapChatMessageBoxContent = SnapChatMessageBoxContent()
                    result = sample.deserialize(from: content!) as? SnapChatMessageBoxContent
                }
            }
            return result
        }
    }
    
    @objc(initWithSpeaker:withAudience:unitType:withChat:chatType:) public init(spkId: String, audiId: String, unitType: OrayUnitType, content: Data, chatType: ChatMessageType) {
        self.speakerId = spkId
        self.audienceId = audiId
        self.unitType = unitType
        self.content = content
        self.chatType = chatType
    }

}
