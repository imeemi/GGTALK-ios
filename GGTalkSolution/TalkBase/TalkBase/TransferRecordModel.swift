//
//  TransferRecordModel.swift
//  TalkBase
//
//  Created by Lawrence Zhang on 2021/5/29.
//

import Foundation
import ESFramework_M
import ESFrameworkBoots_M
import OMCSFramework
@objc public class UIFileTransferRecordModel: NSObject {
   
    
    @objc public static let FIELD_NAME_PROJECTID: String = "projectId"
    @objc public static let FIELD_NAME_SPEAKER: String = "speaker"
    @objc public static let FIELD_NAME_SPEAKERCLIENTTYPE: String = "speakerClientType"
    @objc public static let FIELD_NAME_DESTUNIT: String = "destUnit"
    @objc public static let FIELD_NAME_FILENAME: String = "fileName"
    @objc public static let FIELD_NAME_SHOWDATE: String = "showDate"
    @objc public static let FIELD_NAME_FILETOTALSIZE: String = "fileTotalSize"
    @objc public static let FIELD_NAME_FILESTATUS: String = "fileStatus"
    @objc public static let FIELD_NAME_DISRUPTTEDTYPE: String = "disrupttedType"
    @objc public static let FIELD_NAME_SAVEDPATH: String = "savedPath"
    
    @objc public private(set) var projectId: String?
    @objc public private(set) var speaker: IOrayUser?
    @objc public private(set) var speakerClientType: ClientTypeEnum = IOS
    @objc public private(set) var destUnit: IOrayUnit?
    @objc public private(set) var fileName: String?
    @objc public private(set) var showDate: Date?
    @objc public private(set) var fileTotalSize: Int64 = 0
    @objc public var fileStatus: FileTransferStatus = .NotStartingAccept
    @objc public var disrupttedType: FileTransDisrupttedType = RejectAccepting
    @objc public var savedPath: String?
    @objc (initWithPrjId:from:destUnit:fileName:fileSize:date:fileTransStatus:clientType:)public init(prjId: String, speakUser: IOrayUser, destUnit: IOrayUnit, fileName: String, fileSize: Int64, date: Date, fileTransStatus: FileTransferStatus, spkClientType: ClientTypeEnum) {
        
        self.projectId = prjId
        self.speaker = speakUser
        self.speakerClientType = spkClientType
        
        self.destUnit = destUnit
        self.fileName = fileName
        self.showDate = date
        
        self.fileTotalSize = fileSize
        self.fileStatus = fileTransStatus
    }
}

@objc public class UIAudioMessageRecordModel: NSObject {
    @objc public private(set) var speaker: IOrayUser?
    @objc public private(set) var speakerClientType: ClientTypeEnum = IOS
    @objc public private(set) var destUnit: IOrayUnit?
    @objc public private(set) var audioMessage: AudioMessage?
    @objc public private(set) var creationDate: Date?
    @objc(initFrom:destUnit:audioMessage:clientType:spkDate:) public init(spkUser: IOrayUser, destUnit: IOrayUnit, audioMessage: AudioMessage, spkClientType: ClientTypeEnum, spkDate: Date) {
        self.speaker = spkUser
        self.destUnit = destUnit
        self.audioMessage = audioMessage
        self.speakerClientType = spkClientType
        self.creationDate = spkDate
    }
    
}
