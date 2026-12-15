//
//  FileHelper.swift
//  ESFrameworkBoots
//
//  Created by Lawrence Zhang on 2020/12/20.
//  Copyright © 2020 Lawrence Zhang. All rights reserved.
//

import Foundation
import ESFrameworkBoots_M
@objc public class FileHelper: NSObject {
    @objc(getOffspringFilesInPath:) public static func getOffspringFilesInPath(path: String) -> [String] {
        var result: [String] = []
        result.append(contentsOf: self.getFileListByPath(path: path))
        
        return result
    }
    
    @objc public static func createDirectoryForPath(path: String) throws{
        do {
            try FileManager.default.createDirectory(atPath: path, withIntermediateDirectories: false, attributes: nil)
        }
        catch {
            throw ESFrameworkError.CommonError(description: "create directory for path \(path) failed")
        }
    }
    
    @objc public static func directoryExistsForPath(path: String) -> Bool{
        var isDir: ObjCBool = ObjCBool(false)
        let exists: Bool = FileManager.default.fileExists(atPath: path, isDirectory: &isDir)
        if(isDir.boolValue && exists) {
            return true
        }
        return false
    }
    
    private static func getFileListByPath(path: String) -> [String] {
        var list: [String] = []
        
        let dirEnum: FileManager.DirectoryEnumerator = FileManager.default.enumerator(atPath: path)!
        var tmpPath: String? = nil
        var dirFlag: ObjCBool = false
        tmpPath = dirEnum.nextObject() as? String
        while (tmpPath != nil){
            FileManager.default.fileExists(atPath: tmpPath!, isDirectory: &dirFlag)
            if (dirFlag.boolValue) {
                list.append(contentsOf: self.getFileListByPath(path: tmpPath!))
            }
            else {
                list.append(tmpPath!)
            }
            tmpPath = dirEnum.nextObject() as? String
        }
        
        return list
        
    }
}


