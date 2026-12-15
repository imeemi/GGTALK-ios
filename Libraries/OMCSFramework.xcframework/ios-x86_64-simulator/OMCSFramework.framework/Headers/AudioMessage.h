//
//  AudioMessage.h
//  OMCSFramework
//
//  Created by Lawrence Zhang on 2019/8/6.
//  Copyright © 2019 Oray. All rights reserved.
//

#import <Foundation/Foundation.h>

NS_ASSUME_NONNULL_BEGIN

@interface AudioMessage : NSObject
@property(nonatomic, strong)NSArray<NSData*>* audioMessage;
@property(nonatomic, strong)NSString* tag;
@property(nonatomic, copy)NSString* creatorId;
@property(nonatomic)int id;
@property(nonatomic, readonly, strong)NSDate* creationTime;
@property(nonatomic)unsigned int spanInMSecs;
-(id)initWithAudioData:(NSArray<NSData*>*)audioData creatorId:(NSString *)creator timespan:(NSUInteger)timespan tagMsg:(nullable NSString*)tagMsg;
@end

NS_ASSUME_NONNULL_END
