//
//  StringExtension.swift
//  TalkBase
//
//  Created by Lawrence Zhang on 2021/5/30.
//

import Foundation
import CryptoSwift
#if canImport(CryptoKit)
import CryptoKit
#else
import CryptoSwift
#endif

@objc extension NSString {
    @objc public static func createDateTimeString() -> String {
        return self.createDateTimeStringByDate(dt: Date())
    }
    
    @objc(createDateTimeStringByDate:) public static func createDateTimeStringByDate(dt: Date) -> String {
        let dateFormatter = DateFormatter()
        dateFormatter.dateFormat = "MMddHHmmss"
        return dateFormatter.string(from: dt)
    }
    
    @objc public var trim: String {
        get {
            return self.trimmingCharacters(in: NSCharacterSet.whitespacesAndNewlines)
        }
    }
    
    @objc public var binaryDataOfUTF8: Data?{
        get {
            return self.data(using: String.Encoding.utf8.rawValue)
        }
    }
    
    @objc public var binaryDataLength: Int {
        let result: Int? = self.binaryDataOfUTF8?.count
        if (result == nil) {
            return 0
        }
        else {
            return result!
        }
    }
    
    @objc public var MD5: String {
        get {
            if #available(iOS 13.0, *) {
                let digest = Insecure.MD5.hash(data: self.data(using: String.Encoding.utf8.rawValue) ?? Data())
                return digest.map {
                        String(format: "%02hhx", $0)
                    }.joined()
            } else {
                
                let data: Data = self.data(using: String.Encoding.utf8.rawValue) ?? Data()
                return Digest.md5(data.bytes).toHexString()
                //var uint8Array = [UInt8](repeating: 0, count: Int(CC_MD5_DIGEST_LENGTH))
                
            }

            
        }
    }
}


extension String {
    public static func createDateTimeString() -> String {
        return self.createDateTimeStringByDate(dt: Date())
    }
    
    public static func createDateTimeStringByDate(dt: Date) -> String {
        let dateFormatter = DateFormatter()
        dateFormatter.dateFormat = "MMddHHmmss"
        return dateFormatter.string(from: dt)
    }
    
    public var trim: String {
        get {
            return self.trimmingCharacters(in: NSCharacterSet.whitespacesAndNewlines)
        }
    }
    
    public var binaryDataOfUTF8: Data?{
        get {
            return self.data(using: .utf8)
        }
    }
    
    public var binaryDataLength: Int {
        let result: Int? = self.binaryDataOfUTF8?.count
        if (result == nil) {
            return 0
        }
        else {
            return result!
        }
    }
    
    public var MD5: String {
        get {
            if #available(iOS 13.0, *) {
                let digest = Insecure.MD5.hash(data: self.data(using:.utf8) ?? Data())
                return digest.map {
                        String(format: "%02hhx", $0)
                    }.joined()
            } else {
                let data: Data = self.data(using: String.Encoding.utf8) ?? Data()
                return Digest.md5(data.bytes).toHexString()
            }

           
        }
    }
}
