//
//  OrayParameter3.m
//  TalkBase
//
//  Created by Lawrence Zhang on 2021/1/3.
//

#import "OrayParameter3.h"


@implementation OrayParameter3
@synthesize arg3;
-(id)initWitht1:(id)arg1 t2:(id)arg2 t3:(id)arg3 {
    if(self = [super initWitht1:arg1 t2:arg2]) {
        self.arg3 = arg3;
    }
    
    return self;
}

-(void)encodeWithCoder:(NSCoder *)coder {
    [super encodeWithCoder:coder];
    [coder encodeObject:self.arg3 forKey:@"arg3"];
}

-(id)initWithCoder:(NSCoder *)coder {
    if(self = [super initWithCoder:coder]) {
        self.arg3 = [coder decodeObjectForKey:@"arg3"];
    }
    return self;
}

@end
