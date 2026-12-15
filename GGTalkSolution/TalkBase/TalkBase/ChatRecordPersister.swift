//
//  ChatRecordPersister.swift
//
//  Created by Lawrence Zhang on 2021/1/10.
//

import Foundation
import MagicalRecord
import ESFramework_M
import ESFrameworkBoots_M
import TalkCommon
@objc extension DBChatMessageRecord {
    @objc public static let FIELD_NAME_AUDIENCEID: String = "audienceID"
    @objc public static let FIELD_NAME_CHATMESSAGETYPE: String = "chatMessageType"
    @objc public static let FIELD_NAME_CONTENT: String = "content"
    @objc public static let FIELD_NAME_OCCURETIME: String = "occureTime"
    @objc public static let FIELD_NAME_SPEAKERID: String = "speakerID"
    @objc public static let FIELD_NAME_UNITTYPE: String = "unitType"
    @objc public static let FIELD_NAME_MESSAGEID:String = "messageId";
}

extension ChatMessageRecord {
    
    @objc(mapWithDbChatMessageRecord:) public func mapWithDbChatMessageRecord(dbRecord: DBChatMessageRecord) {
        dbRecord.audienceID = self.audienceId
        dbRecord.chatMessageType = Int16(self.chatMessageType.rawValue)
        dbRecord.content = self.content
        dbRecord.occureTime = self.occureTime
        dbRecord.speakerID = self.speakerId
        dbRecord.unitType = Int16(self.unitType.rawValue)
        dbRecord.messageId = self.messageId
    }
    
    @objc public convenience init(dbRecord: DBChatMessageRecord) {
        self.init()
        audienceId = dbRecord.audienceID!
        chatMessageType = ChatMessageType(rawValue: Int32(dbRecord.chatMessageType))!
        content = dbRecord.content
        occureTime = dbRecord.occureTime
        speakerId = dbRecord.speakerID!
        unitType = OrayUnitType(rawValue: Int32(dbRecord.unitType))!
        messageId = dbRecord.messageId
    }
    @objc public var chatBoxContent: ChatBoxContent? {
        get {
            if (self.content == nil) {
                return nil
            }
            var result: ChatBoxContent? = nil
            switch self.chatMessageType {
            case .Text:
                let sample: TextChatBoxContent = TextChatBoxContent()
                result = sample.deserialize(from: self.content!) as? TextChatBoxContent
            case .AudioMsg:
                let sample: AudioChatBoxContent = AudioChatBoxContent()
                result = sample.deserialize(from: self.content!) as? AudioChatBoxContent
            case .File:
                let sample: FileChatBoxContent = FileChatBoxContent()
                result = sample.deserialize(from: self.content!) as? FileChatBoxContent
            case .Snap:
                let sample: SnapChatMessageBoxContent = SnapChatMessageBoxContent()
                result = sample.deserialize(from: self.content!) as? SnapChatMessageBoxContent
            default:
                result = nil
            }
            
            return result
        }
    }
}

@objc public class ChatRecordPersister: NSObject, IChatRecordPersister {
   
    public override init(){
        let frameworkBundle = Bundle(for: ChatRecordPersister.self)
        
        let url = frameworkBundle.url(forResource: "GGTalk", withExtension: "momd")
        let model = NSManagedObjectModel(contentsOf: url!)
      
        
        
        //let managedObjectModel = NSManagedObjectModel.mergedModel(from: [frameworkBundle])
        MagicalRecord.setShouldAutoCreateManagedObjectModel(false)
        NSManagedObjectModel.mr_setDefaultManagedObjectModel(model)
        
        let persistentContainer: NSPersistentContainer = NSPersistentContainer(name: "GGTalk", managedObjectModel: model!)
        
        persistentContainer.loadPersistentStores(completionHandler: {(storeDescription, error) in
            
            if let err = error{
                fatalError("❌ Loading of store failed:\(err)")
            }
        })
        
        self.container = persistentContainer.viewContext
        
    }
    private var persistentContainer: NSPersistentContainer?
    private var container: NSManagedObjectContext?
    public func insertChatMessageRecord(record: ChatMessageRecord) {
        print("save record time: \(record.occureTime!)")
        container?.performAndWait( {
            let dbMsg: DBChatMessageRecord = NSEntityDescription.insertNewObject(forEntityName: "DBChatMessageRecord", into: container!) as! DBChatMessageRecord
            
            record.mapWithDbChatMessageRecord(dbRecord: dbMsg)
            do {
                try container!.save()
                print("✅ chat record saved succesfuly")
                        
            } catch let error {
                print("❌ Failed to create record: \(error.localizedDescription)")
            }
        })
        
       
    }
    
    public func deleteChatRecordAsync(myId: String, friendId: String) {
        DispatchQueue.global(qos: .default).async {
            let predicate: NSPredicate = NSPredicate(format: "(%@ == %d) and ((%@ == %@ && %@ == %@) or (%@ == %@ && %@ == %@))", DBChatMessageRecord.FIELD_NAME_UNITTYPE, OrayUnitType.User.rawValue, DBChatMessageRecord.FIELD_NAME_SPEAKERID, myId, DBChatMessageRecord.FIELD_NAME_SPEAKERID, friendId, DBChatMessageRecord.FIELD_NAME_SPEAKERID, friendId, DBChatMessageRecord.FIELD_NAME_AUDIENCEID, myId)
            
            let request:NSFetchRequest = NSFetchRequest<NSFetchRequestResult>(entityName: "DBChatMessageRecord")
            request.predicate = predicate
            let batchDeleteRequest = NSBatchDeleteRequest(fetchRequest: request)
            do {
                try self.container?.execute(batchDeleteRequest)
            } catch let error {
                print("❌ Failed to delete records: \(error.localizedDescription)")
            }
            
            //DBChatMessageRecord.mr_deleteAll(matching: predicate)
        }
    }
    
    public func deleteGroupChatRecordAsync(groupId: String) {
        DispatchQueue.global(qos: .default).async {
            let predicate: NSPredicate = NSPredicate(format: "%@ == %d and %@ == %@",DBChatMessageRecord.FIELD_NAME_UNITTYPE, OrayUnitType.Group.rawValue, DBChatMessageRecord.FIELD_NAME_AUDIENCEID, groupId)
            let reuqest:NSFetchRequest = NSFetchRequest<NSFetchRequestResult>(entityName: "DBChatMessageRecord")
            reuqest.predicate = predicate
            let batchDeleteRequest = NSBatchDeleteRequest(fetchRequest: reuqest)
            do {
                try self.container?.execute(batchDeleteRequest)
            } catch let error {
                print("❌ Failed to delete records: \(error.localizedDescription)")
            }            
        }
    }
    
    
    public func getFriendChatMessageRecordBySpeakerId(speakId: String, audienceId: String, unitType: OrayUnitType, skipCount: Int32, fetchCount: Int32) -> [ChatMessageRecord] {
        var predicate: NSPredicate? = nil
        if(unitType == .User) {
            predicate = NSPredicate(format: "%K==%d and ((%K == %@ and %K == %@) or (%K == %@ and %K == %@))",DBChatMessageRecord.FIELD_NAME_UNITTYPE, unitType.rawValue, DBChatMessageRecord.FIELD_NAME_SPEAKERID, audienceId,DBChatMessageRecord.FIELD_NAME_AUDIENCEID, speakId, DBChatMessageRecord.FIELD_NAME_SPEAKERID, speakId, DBChatMessageRecord.FIELD_NAME_AUDIENCEID, audienceId)
        }
        else {
            predicate = NSPredicate(format: "%K==%d and %K == %@", DBChatMessageRecord.FIELD_NAME_UNITTYPE, unitType.rawValue,DBChatMessageRecord.FIELD_NAME_AUDIENCEID, audienceId)
        }
        
        let request: NSFetchRequest = NSFetchRequest<NSFetchRequestResult>(entityName: "DBChatMessageRecord")
        request.sortDescriptors = [NSSortDescriptor(key: DBChatMessageRecord.FIELD_NAME_OCCURETIME, ascending: true)]
        request.predicate = predicate!
        request.resultType = .countResultType
       
        do {
            
            let total: Int = try self.container!.count(for: request)
            request.resultType = .managedObjectResultType
            if(total > 0) {
                if(total == skipCount) {
                    request.fetchOffset = total
                    request.fetchLimit = 0
                }
                else if (total == fetchCount) {
                    request.fetchOffset = 0
                    request.fetchLimit = total - Int(skipCount)
                }
                else {
                    let offset: Int = Int(Int32(total) - skipCount - fetchCount)
                    if (offset < 0) {
                        request.fetchOffset = 0
                        
                        if (Int32(total) - skipCount < fetchCount) {
                            request.fetchLimit = total - Int(skipCount)
                        }
                        else {
                            request.fetchLimit = total - Int(skipCount) > 10 ? 10 : total - Int(skipCount)
                        }
                    }
                    else {
                        request.fetchOffset = offset
                        let remindingCount = total - Int(skipCount)
                        if (remindingCount < fetchCount) {
                            request.fetchLimit = remindingCount
                        }
                        else {
                            request.fetchLimit = Int(fetchCount)
                        }
                    }
                }
                let dbResult: [DBChatMessageRecord] = try self.container!.fetch(request) as! [DBChatMessageRecord]
                //let dbResult: [DBChatMessageRecord] = DBChatMessageRecord.mr_executeFetchRequest(request) as! [DBChatMessageRecord]
                return dbResult.map({(dbRecord: DBChatMessageRecord) in
                    return ChatMessageRecord(dbRecord: dbRecord)
                })
            }
        }
        catch {
            
        }
        return [ChatMessageRecord]()
    }
    
    
    
    public func getChatMessageRecodeByType(messageType: ChatMessageType, unitType: OrayUnitType, speakerId: String, audienceId: String, projectId: String, fileName: String) -> ChatMessageRecord? {
        let predicate: NSPredicate = NSPredicate(format: "%K == %d and %K==%d and %K == %@ and %K==%@",DBChatMessageRecord.FIELD_NAME_CHATMESSAGETYPE, messageType.rawValue,DBChatMessageRecord.FIELD_NAME_UNITTYPE, unitType.rawValue,DBChatMessageRecord.FIELD_NAME_AUDIENCEID, audienceId, DBChatMessageRecord.FIELD_NAME_SPEAKERID, speakerId)
        //let request: NSFetchRequest = DBChatMessageRecord.mr_requestAll(with: predicate)
        let request: NSFetchRequest = NSFetchRequest<NSFetchRequestResult>(entityName: "DBChatMessageRecord")
        request.predicate = predicate
        request.resultType = .managedObjectResultType
        do {
            let searchResult: [DBChatMessageRecord] = try self.container!.fetch(request) as! [DBChatMessageRecord]
            
            
            //let searchResult: [DBChatMessageRecord] = DBChatMessageRecord.mr_executeFetchRequest(request) as! [DBChatMessageRecord]
            
            if (searchResult.count > 0) {
                let sampleFileModel: FileModelEntity = FileModelEntity()
                let result: DBChatMessageRecord? = searchResult.first(where: {(dbRecord: DBChatMessageRecord) -> Bool in
                    let fileModel: FileModelEntity? = sampleFileModel.deserialize(from: dbRecord.content!) as? FileModelEntity
                    if (fileModel != nil && fileModel!.projectId == projectId && fileModel!.fileName == fileName) {
                        return true
                    }
                    else {
                        return false
                    }
                })
                
                if (result != nil) {
                    return ChatMessageRecord(dbRecord: result!)
                }
                
            }
        }
        catch {
            
        }
        
        
        return nil
    }
    public func deleteSnapChatMessageById(messageId: String){
        let predicate: NSPredicate = NSPredicate(format: "%K == %@",DBChatMessageRecord.FIELD_NAME_MESSAGEID, messageId)
        let request: NSFetchRequest = NSFetchRequest<NSFetchRequestResult>(entityName: "DBChatMessageRecord")
        request.predicate = predicate
        request.resultType = .managedObjectResultType
        let batchDeleteRequest: NSBatchDeleteRequest = NSBatchDeleteRequest(fetchRequest: request)
        do {
            try self.container?.execute(batchDeleteRequest)
        }
        catch let error {
            print("❌ Failed to delete records: \(error.localizedDescription)")
        }
    }
    public func deleteChatRecordBySpeakerId(speakerId: String, friendId: String) {
        let predicate: NSPredicate = NSPredicate(format: "(%K == %d) and ((%K == %@ && %K == %@) or (%K == %@ && %K == %@))",DBChatMessageRecord.FIELD_NAME_UNITTYPE, OrayUnitType.User.rawValue,DBChatMessageRecord.FIELD_NAME_SPEAKERID, speakerId,DBChatMessageRecord.FIELD_NAME_AUDIENCEID, friendId,DBChatMessageRecord.FIELD_NAME_SPEAKERID, friendId,DBChatMessageRecord.FIELD_NAME_AUDIENCEID, speakerId)
        let request: NSFetchRequest = NSFetchRequest<NSFetchRequestResult>(entityName: "DBChatMessageRecord")
        request.predicate = predicate
        let batchDeleteRequest: NSBatchDeleteRequest = NSBatchDeleteRequest(fetchRequest: request)
        do {
            try self.container?.execute(batchDeleteRequest)
        }
        catch let error {
            print("❌ Failed to delete records: \(error.localizedDescription)")
        }
        //DBChatMessageRecord.mr_deleteAll(matching: predicate)
    }
    
    public func deleteSnapChatRecordBy(spkId: String, friendId: String, occurTime: Date) {
        print("delete date:\(occurTime)")
        let predicate: NSPredicate = NSPredicate(format: "%K == %d and %K == %@",DBChatMessageRecord.FIELD_NAME_UNITTYPE, OrayUnitType.User.rawValue, DBChatMessageRecord.FIELD_NAME_SPEAKERID, spkId)
        
        let request: NSFetchRequest = NSFetchRequest<NSFetchRequestResult>(entityName: "DBChatMessageRecord")
        request.predicate = predicate
        container?.performAndWait({
            do {
                let result = try container?.fetch(request) as! [DBChatMessageRecord]
                if result.count > 0 {
                    let timeResult = result.first(where: {dbRecord in
                        //print("dbDate:\(trunc(dbRecord.occureTime!.timeIntervalSinceReferenceDate)), argument date:\(trunc(occurTime.timeIntervalSinceReferenceDate))")
                        return trunc(dbRecord.occureTime!.timeIntervalSinceReferenceDate) == trunc(occurTime.timeIntervalSinceReferenceDate)
                    })!
                    
                    container?.delete(timeResult)
                    try container?.save()
                }
                else {
                    print("delete failed")
                }
            }
            catch let error {
                print("❌ Failed to delete records: \(error.localizedDescription)")
            }
        })
    }
    
    
    public func deleteGroupChatRecordByGroupId(groupId: String) {
        let predicate: NSPredicate = NSPredicate(format: "%K == %d and %K == %@",DBChatMessageRecord.FIELD_NAME_UNITTYPE, OrayUnitType.Group.rawValue,DBChatMessageRecord.FIELD_NAME_AUDIENCEID, groupId)
        //DBChatMessageRecord.mr_deleteAll(matching: predicate)
        let request: NSFetchRequest = NSFetchRequest<NSFetchRequestResult>(entityName: "DBChatMessageRecord")
        request.predicate = predicate
        let batchDeleteRequest: NSBatchDeleteRequest = NSBatchDeleteRequest(fetchRequest: request)
        do {
            try self.container?.execute(batchDeleteRequest)
        }
        catch let error {
            print("❌ Failed to delete records: \(error.localizedDescription)")
        }
    }
    
    public func updateFileChatMessageRecord(record: ChatMessageRecord) {
        
    }
    
     public func updateFileChatMessageRecord(transferPrj: TransferingProject, stauts: FileTransferStatus, unitType: OrayUnitType, audienceId: String, speakerId: String, block: ((AnyObject) -> Void)?) {
      let predicate: NSPredicate = NSPredicate(format: "%K == %d and %K==%d and %K == %@ and %K==%@",DBChatMessageRecord.FIELD_NAME_CHATMESSAGETYPE, ChatMessageType.File.rawValue, DBChatMessageRecord.FIELD_NAME_UNITTYPE, unitType.rawValue, DBChatMessageRecord.FIELD_NAME_AUDIENCEID, audienceId,DBChatMessageRecord.FIELD_NAME_SPEAKERID, speakerId)
        
         
         
        let fetchRequest: NSFetchRequest = NSFetchRequest<NSFetchRequestResult>(entityName: "DBChatMessageRecord")
        fetchRequest.predicate = predicate
        fetchRequest.resultType = .managedObjectResultType
        do {
            
            let searchResult: [DBChatMessageRecord] = try self.container!.fetch(fetchRequest) as! [DBChatMessageRecord]
            if searchResult.count > 0 {
                
                let sampleEntity: FileChatBoxContent = FileChatBoxContent()
                let dbRecordSearched:[DBChatMessageRecord] = searchResult.filter({(dbRecord: DBChatMessageRecord) -> Bool in
                    let fileEntity: FileChatBoxContent? = sampleEntity.deserialize(from: dbRecord.content!) as? FileChatBoxContent
                    if (fileEntity == nil) {
                        return false
                    }
                    else {
                        if(fileEntity!.fileInfo!.projectId == transferPrj.projectID) {
                            return true
                        }
                        else {
                            return false
                        }
                    }
                })
                if(dbRecordSearched.count > 0) {
                    container?.performAndWait({
                        do {
                            let localRecord: DBChatMessageRecord = dbRecordSearched[0]
                            let fileEntity: FileChatBoxContent = sampleEntity.deserialize(from: localRecord.content!) as! FileChatBoxContent
                            if (fileEntity.fileInfo?.fileTransferStatus != stauts) {
                                fileEntity.fileInfo?.fileTransferStatus = stauts
                                fileEntity.fileInfo?.savedPath = transferPrj.localSavePath
                                localRecord.content = fileEntity.serialize()
                                    if (block != nil) {
                                        block!(fileEntity)
                                    }
                            }
                            try self.container?.save()
                        }
                        catch _ {
                            print("updateFileChatMessageRecord failed")
                        }
                    })
                }
                else {
                    print("dbRecordSearched count is 0")
                }
        }
            else {
                print("searchResult is 0")
            }
    }
    catch {
    }

    }
    
    public func clearAllChatRecord() {
        
    }
    
    public func getChatMessageRecord(timeScope: ChatRecordTimeScope, myId: String, friendId: String, pageSize: Int32, pageIndex: Int32) -> ChatRecordPage {
        return ChatRecordPage()
    }
    
    public func getGroupChatRecordPage(timeScope: ChatRecordTimeScope, groupId: String, pageSize: Int32, pageIndex: Int32) -> ChatRecordPage {
        let cal: Calendar = NSCalendar.current
        let startDate: Date = Date()
        var endDate: Date? = nil
        if (timeScope == .RecentWeek) {
            endDate = cal.date(byAdding: .day, value: -7, to: startDate)!
        }
        else if (timeScope == .RecentMonth) {
            endDate = cal.date(byAdding: .month, value: -1, to: startDate)!
        }
        else if(timeScope == .Recent3Month) {
            endDate = cal.date(byAdding: .month, value: -3, to: startDate)!
        }
        else {
            
        }
        var predicate: NSPredicate? = nil
        if(endDate != nil) {
            predicate = NSPredicate(format: "(%K >= %@ and %K <= %@) and %K==%d and %K == %@",DBChatMessageRecord.FIELD_NAME_OCCURETIME, endDate! as NSDate, DBChatMessageRecord.FIELD_NAME_OCCURETIME, startDate as NSDate,DBChatMessageRecord.FIELD_NAME_UNITTYPE, OrayUnitType.Group.rawValue,DBChatMessageRecord.FIELD_NAME_AUDIENCEID, groupId)
        }
        else {
            predicate = NSPredicate(format: "%K == %d and %K == %@",DBChatMessageRecord.FIELD_NAME_UNITTYPE, OrayUnitType.Group.rawValue,DBChatMessageRecord.FIELD_NAME_AUDIENCEID, groupId)
        }
        
        let request: NSFetchRequest = NSFetchRequest<NSFetchRequestResult>(entityName: "DBChatMessageRecord")
        request.predicate = predicate
        request.resultType = .countResultType
        //let request: NSFetchRequest = DBChatMessageRecord.mr_requestAllSorted(by: DBChatMessageRecord.FIELD_NAME_OCCURETIME, ascending: false, with: predicate)
        do {
            //let total: Int = try NSManagedObjectContext.mr_().count(for: request)
            let total: Int = try self.container!.count(for: request)
            request.resultType = .managedObjectResultType
            request.fetchOffset = Int(pageIndex * pageSize)
            request.fetchLimit = Int(pageSize)
            let results: [DBChatMessageRecord] = try self.container!.fetch(request) as! [DBChatMessageRecord]
            //let results: [DBChatMessageRecord] = DBChatMessageRecord.mr_executeFetchRequest(request) as! [DBChatMessageRecord]
            let domainPage: [ChatMessageRecord] = results.map({(dbRecord: DBChatMessageRecord) in
                                                        return ChatMessageRecord(dbRecord: dbRecord)
                                                    })
            return ChatRecordPage(total: Int32(total), index: pageIndex, page: domainPage)
        }
        catch {
            
        }
        return ChatRecordPage(total: 0, index: 0, page: [ChatMessageRecord]())
    }
    
    public func getLastFriendRecord(myId: String, friendId: String) -> ChatMessageRecord? {
        let predicate: NSPredicate = NSPredicate(format: "(%K == %d) and ((%K == %@ && %K == %@) or (%K == %@ && %K == %@))",DBChatMessageRecord.FIELD_NAME_UNITTYPE, OrayUnitType.User.rawValue,DBChatMessageRecord.FIELD_NAME_SPEAKERID, myId,DBChatMessageRecord.FIELD_NAME_AUDIENCEID, friendId,DBChatMessageRecord.FIELD_NAME_SPEAKERID, friendId,DBChatMessageRecord.FIELD_NAME_AUDIENCEID, myId)
        let request: NSFetchRequest = NSFetchRequest<NSFetchRequestResult>(entityName: "DBChatMessageRecord")
        request.sortDescriptors = [NSSortDescriptor(key: DBChatMessageRecord.FIELD_NAME_OCCURETIME, ascending: false)]
        request.predicate = predicate
        request.resultType = .managedObjectResultType
        request.fetchLimit = 10
        do {
                let dbResult: [DBChatMessageRecord] = try self.container!.fetch(request) as! [DBChatMessageRecord]
                if dbResult.count > 0 {
                    return ChatMessageRecord(dbRecord: dbResult[0])
                }
        }
        catch {
            
        }
        //let request: NSFetchRequest = DBChatMessageRecord.mr_requestAllSorted(by: "occureTime", ascending: false, with: predicate)
    /*
        request.fetchLimit = 10
        let result: [DBChatMessageRecord] = DBChatMessageRecord.mr_executeFetchRequest(request) as! [DBChatMessageRecord]
        if (result.count > 0) {
            return ChatMessageRecord(dbRecord: result[0])
        }*/
        
        return nil
    }
    
    public func getLastGroupRecordFromGroup(groupId: String) -> ChatMessageRecord? {
        
        let predicate: NSPredicate = NSPredicate(format: "%K == %d and %K == %@",DBChatMessageRecord.FIELD_NAME_UNITTYPE, OrayUnitType.Group.rawValue, DBChatMessageRecord.FIELD_NAME_AUDIENCEID, groupId)
        let request: NSFetchRequest = NSFetchRequest<NSFetchRequestResult>(entityName: "DBChatMessageRecord")
        request.predicate = predicate
        request.sortDescriptors = [NSSortDescriptor(key: DBChatMessageRecord.FIELD_NAME_OCCURETIME, ascending: false)]
        request.resultType = .managedObjectResultType
       // let request: NSFetchRequest = DBChatMessageRecord.mr_requestAllSorted(by:DBChatMessageRecord.FIELD_NAME_OCCURETIME, ascending: false, with: predicate)
        request.fetchLimit = 1
        //let result: [DBChatMessageRecord] = DBChatMessageRecord.mr_executeFetchRequest(request) as! [DBChatMessageRecord]
        do {
            let result: [DBChatMessageRecord] = try self.container!.fetch(request) as! [DBChatMessageRecord]
            if (result.count > 0) {
                return ChatMessageRecord(dbRecord: result[0])
            }
        }
        catch {
            
        }
        return nil
    }
    
    
}


@objc public class DBManagedContainer: NSObject {
    @objc public static func initializeForData() {
        MagicalRecord.setupCoreDataStack(withStoreNamed: "GGTalk")
    }
    
    @objc public static func cleanUpCoreData() {
        MagicalRecord.cleanUp()
    }
}
