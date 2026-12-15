//
//  OrayTalkParameter3.h
//  TalkBase
//
//  Created by Lawrence Zhang on 2021/1/3.
//

#import <Foundation/Foundation.h>
#import "OrayTalkParameter.h"
NS_ASSUME_NONNULL_BEGIN


@interface OrayTalkParameter3<__covariant Type1: id, __covariant Type2: id, __covariant Type3: id> : OrayTalkParameter<Type1, Type2><NSCoding>
@property(nonatomic, strong)Type3 arg3;
-(id)initWitht1:(Type1)arg1 t2:(Type2)arg2 t3:(Type3)arg3;
@end
NS_ASSUME_NONNULL_END
