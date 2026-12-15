//
//  OrayTalkParameters.h
//  TalkBase
//
//  Created by Lawrence Zhang on 2021/1/2.
//

#import <Foundation/Foundation.h>

NS_ASSUME_NONNULL_BEGIN

@interface OrayTalkParameter<__covariant Type1: id, __covariant Type2: id> : NSObject<NSCoding>
@property(nonatomic, strong)Type1 arg1;
@property(nonatomic, strong)Type2 arg2;
-(id)initWitht1:(Type1)arg1 t2:(Type2)arg2;
@end



NS_ASSUME_NONNULL_END
