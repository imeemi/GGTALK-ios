//
//  OrayParameters.m
//  TalkBase
//
//  Created by Lawrence Zhang on 2021/1/2.
//

#import "OrayParameter.h"


@implementation OrayParameter
@synthesize arg1;
@synthesize arg2;
-(id)initWitht1:(id)arg1 t2:(id)arg2 {
    if(self = [super init]) {
        self.arg1 = arg1;
        self.arg2 = arg2;
    }
    return self;
}
- (void)encodeWithCoder:(nonnull NSCoder *)coder {
    [coder encodeObject:self.arg1 forKey:@"arg1"];
    [coder encodeObject:self.arg2 forKey:@"arg2"];
}

- (nullable instancetype)initWithCoder:(nonnull NSCoder *)coder {
    
    if(self = [super init]) {
        self.arg1 = [coder decodeObjectForKey:@"arg1"];
        self.arg2 = [coder decodeObjectForKey:@"arg2"];
    }
    
    return self;
}

@end
