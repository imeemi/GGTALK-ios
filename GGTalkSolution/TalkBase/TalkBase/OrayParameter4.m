//
//  OrayParameter4.m
//  TalkBase
//
//  Created by Lawrence Zhang on 2021/1/3.
//

#import "OrayParameter4.h"

@implementation OrayParameter4
@synthesize arg4;
-(id)initWitht1:(id)arg1 t2:(id)arg2 t3:(id)arg3 t4:(id)arg4 {
    if(self = [super initWitht1:arg1 t2:arg2 t3:arg3]) {
        self.arg4 = arg4;
    }
    return self;
}

-(void)encodeWithCoder:(NSCoder *)coder {
    [super encodeWithCoder:coder];
    [coder encodeObject:self.arg4 forKey:@"arg4"];
}

-(id)initWithCoder:(NSCoder *)coder {
    if(self = [super initWithCoder:coder]) {
        self.arg4 = [coder decodeObjectForKey:@"arg4"];
    }
    return self;
}
@end
