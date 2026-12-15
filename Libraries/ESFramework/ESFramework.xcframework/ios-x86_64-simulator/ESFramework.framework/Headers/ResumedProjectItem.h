//
//  ResumedProjectItem.h
//  ESFramework
//
//  Created by Zhang, Lawrence on 5/11/14.
//  Copyright (c) 2014 Zhang, Lawrence. All rights reserved.
//

#import <Foundation/Foundation.h>

@interface ResumedProjectItem : NSObject
{
    unsigned long long _desrupttedFileReceivedCount;
    NSString* _disrupttedFileRelativePath;
    unsigned long long _disrupttedFileSize;
    NSDate * _disrupttedTime;
    NSString* _localSavePath;
    NSString* _localTempFileSavePath;
    NSDate* _originLastUpdateTime;
    NSString* _originPath;
    unsigned long long _originSize;
    unsigned long long _receivedCount;
    NSString* _senderID;
}
@property (nonatomic)unsigned long long disrupttedFileReceivedCount;
@property (nonatomic, copy)NSString* disrupttedFileRelativePath;
@property (nonatomic)unsigned long long disrupttedFileSize;
@property (nonatomic, strong)NSDate* disrupttedTime;
@property (nonatomic, copy)NSString* localSavePath;
@property (nonatomic, copy)NSString* localTempFileSavePath;
@property (nonatomic, strong)NSDate* originLastUpdateTime;
@property (nonatomic, copy)NSString* originPath;
@property (nonatomic)unsigned long long originSize;
@property (nonatomic)unsigned long long receivedCount;
@property (nonatomic, copy)NSString* senderID;
- (id)initWithSender:(NSString *)senderID
          originPath:(NSString *)originPath
          originSize:(unsigned long long)originSize
originLastUpdateTime:(NSDate *)originLastUpdateTime
   localTempSavePath:(NSString *)localTempSavePath
       localSavePath:(NSString *)localSavePath
       receivedCount:(unsigned long long)receivedCount;

- (id)initWithSender:(NSString *)senderID originPath:(NSString *)originPath originSize:(unsigned long long)originSize originLastUpdateTime:(NSDate *)originLastUpdateTime localTempSavePath:(NSString *)localTempSavePath localSavePath:(NSString *)localSavePath receivedCount:(unsigned long long)receivedCount
disrupttedFileRelativePath:(NSString *)disrupttedFileRelativePath
  disrupttedFileSize:(unsigned long long)disrupttedFileSize
disrupttedFileReceivedCount:(unsigned long long)disrupttedFileReceivedCount;


@end
