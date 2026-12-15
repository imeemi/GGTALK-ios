//
//  BaseInformationTypes.h
//  ESFramework
//
//  Created by Ping Zhang on 09/02/2017.
//  Copyright © 2017 Oray. All rights reserved.
//

#import <Foundation/Foundation.h>

@interface BaseInformationTypes : NSObject
{
    @protected
    int _maxKeyValue;
    int _startKey;
}
//
// Summary:
//     当前信息类型空间的最大值。
@property(nonatomic, readonly)int maxKeyValue;
//
// Summary:
//     当前信息类型空间的起始值。
@property(nonatomic)int startKey;
-(BOOL)containsInfoType:(int)infoType;
-(void)initialize;
-(void)initializeWithStartKey:(int)key;
@end
