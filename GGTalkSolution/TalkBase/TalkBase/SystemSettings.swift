//
//  SystemSettings.swift
//  ESFrameworkBoots
//
//  Created by Lawrence Zhang on 2020/12/20.
//  Copyright © 2020 Lawrence Zhang. All rights reserved.
//

import Foundation
import UIKit
@objc public class SystemSettings: NSObject, NSCoding {
    @objc public var webcamIndex: Int = 0
    @objc public var microphoneIndex: Int = 0
    @objc public var speakerIndex: Int = 0
    @objc public var playAudio4Message: Bool = true
    @objc public var lastLoginUserId: String?
    @objc public var userLastLoginPasswordMD5: String?
    @objc public var rememberPwd: Bool = false
    @objc public var autoLogin: Bool = false
    @objc public var chatFont: UIFont = UIFont.systemFont(ofSize: 15)
    @objc public var fontColor: UIColor = UIColor.black
    @objc public var loadLastWordsWhenChatFormOpened: Bool = true
    private static var _systemSettingsSingleton: SystemSettings?
    @objc public static var singleton: SystemSettings {
        get {
            if(self._systemSettingsSingleton == nil) {
                _systemSettingsLock.lock()
                if (self._systemSettingsSingleton == nil) {
                    do{
                        _systemSettingsSingleton = try self.loadSystemSettings()
                    }
                    catch {
                        _systemSettingsSingleton = SystemSettings()
                    }
                    
                    if (_systemSettingsSingleton == nil) {
                        _systemSettingsSingleton = SystemSettings()
                    }
                }
                _systemSettingsLock.unlock()
            }
            
            return _systemSettingsSingleton!
        }
    }
    
    private static func getBasePath() throws -> String  {
        
        let paths: [String] = NSSearchPathForDirectoriesInDomains(.documentDirectory, .userDomainMask, true)
        let path: String? = paths.first?.appending("/systemSettings/")
        if(!FileHelper.directoryExistsForPath(path: path!)) {
            try FileHelper.createDirectoryForPath(path: path!)
        }
        return path!
    
    }
    private static func loadSystemSettings() throws -> SystemSettings? {
        let filePath: String = try getBasePath().appending("systemSettings.dat")
        return NSKeyedUnarchiver.unarchiveObject(withFile: filePath) as? SystemSettings
    }
    
    @objc private static var _systemSettingsLock = NSLock()
    @objc public static func userChanged() {
        self._systemSettingsSingleton = SystemSettings()
    }
    
    @objc public override init() {
        
    }
    
    @objc public func save() throws{
        let filePath: String = try SystemSettings.getBasePath().appending("systemSettings.dat")
        NSKeyedArchiver.archiveRootObject(self, toFile: filePath)
    }
    
    let FIELD_WEBCAMINDEX_NAME: String = "_webcamIndex"
    let FIELD_MICROPHONEINDEX_NAME: String = "_microphoneIndex"
    let FIELD_SPEAKERINDEX_NAME: String = "_speakerIndex"
    let FIELD_PLAYAUDIO4MESSAGE_NAME: String = "_playAudio4Message"
    let FIELD_REMEMBERPWD_NAME: String = "_rememberPwd"
    let FIELD_AUTOLOGIN_NAME: String = "_autoLogin"
    let FIELD_CHATFONT_NAME: String = "_chatFont"
    let FIELD_FONTCOLOR_NAME: String = "_fontColor"
    let FIELD_LOADLASTWORDSWHENCHATFORMOPENED_NAME: String = "_loadLastWordsWhenChatFormOpened"
    let FIELD_USERLASTLOGINPASSWORDMD5_NAME: String = "_userLastLoginPasswordMD5"
    let FIELD_LASTLOGINUSERID_NAME: String = "_lastLoginUserID"
    public required init?(coder: NSCoder) {
        super.init()
        self.webcamIndex = coder.decodeInteger(forKey: FIELD_WEBCAMINDEX_NAME)
        self.microphoneIndex = coder.decodeInteger(forKey: FIELD_MICROPHONEINDEX_NAME)
        self.speakerIndex = coder.decodeInteger(forKey: FIELD_SPEAKERINDEX_NAME)
        self.playAudio4Message = coder.decodeBool(forKey: FIELD_PLAYAUDIO4MESSAGE_NAME)
        self.rememberPwd = coder.decodeBool(forKey: FIELD_REMEMBERPWD_NAME)
        self.autoLogin = coder.decodeBool(forKey: FIELD_AUTOLOGIN_NAME)
        self.chatFont = coder.decodeObject(forKey: FIELD_CHATFONT_NAME) as! UIFont
        self.fontColor = coder.decodeObject(forKey: FIELD_FONTCOLOR_NAME) as! UIColor
        self.loadLastWordsWhenChatFormOpened = coder.decodeBool(forKey: FIELD_LOADLASTWORDSWHENCHATFORMOPENED_NAME)
        self.userLastLoginPasswordMD5 = coder.decodeObject(forKey: FIELD_USERLASTLOGINPASSWORDMD5_NAME) as? String
        self.lastLoginUserId = coder.decodeObject(forKey: FIELD_LASTLOGINUSERID_NAME) as? String
    }
    
    public func encode(with coder: NSCoder) {
        coder.encode(self.webcamIndex, forKey: FIELD_WEBCAMINDEX_NAME)
        coder.encode(self.microphoneIndex, forKey: FIELD_MICROPHONEINDEX_NAME)
        coder.encode(self.speakerIndex, forKey: FIELD_SPEAKERINDEX_NAME)
        coder.encode(self.playAudio4Message, forKey: FIELD_PLAYAUDIO4MESSAGE_NAME)
        coder.encode(self.rememberPwd, forKey: FIELD_REMEMBERPWD_NAME)
        coder.encode(self.autoLogin, forKey: FIELD_AUTOLOGIN_NAME)
        coder.encode(self.chatFont, forKey: FIELD_CHATFONT_NAME)
        coder.encode(self.fontColor, forKey: FIELD_FONTCOLOR_NAME)
        coder.encode(self.loadLastWordsWhenChatFormOpened, forKey: FIELD_LOADLASTWORDSWHENCHATFORMOPENED_NAME)
        coder.encode(self.userLastLoginPasswordMD5, forKey: FIELD_USERLASTLOGINPASSWORDMD5_NAME)
        coder.encode(self.lastLoginUserId, forKey: FIELD_LASTLOGINUSERID_NAME)
    }
    
    
}
