//
//  OrayTalkParameter4.h
//  TalkBase
//
//  Created by Lawrence Zhang on 2021/1/3.
//

#import <Foundation/Foundation.h>
#import "OrayTalkParameter3.h"
NS_ASSUME_NONNULL_BEGIN

@interface OrayTalkParameter4<__covariant Type1: id, __covariant Type2: id, __covariant Type3: id, __covariant Type4: id> : OrayTalkParameter3<Type1, Type2, Type3><NSCoding>
@property(nonatomic, strong)Type4 arg4;
-(id)initWitht1:(Type1)arg1 t2:(Type2)arg2 t3:(Type3)arg3 t4:(Type4)arg4;
@end

NS_ASSUME_NONNULL_END
