//
//  LogonResponse.h
//  ESPlus
//
//  Created by Zhang, Lawrence on 13-12-7.
//  Copyright (c) 2013年 Zhang, Lawrence. All rights reserved.
//

#import <Foundation/Foundation.h>
#import "EnumTypeListForOMCS.h"
// Summary:
//     登录回复。
@interface OMCSLogonResponse : NSObject
- (OMCSLogonResponse *) initWithLoginResult : (LogonResultForOMCS) result withFailureCause: (NSString *) cause
                        withP2PIndicator: (BOOL) isP2P withGroupRelationEnabledIndicator: (BOOL) relationEnabled
             withUseAsP2PServerIndicator: (BOOL) asP2PServer;
// Summary:
//     当LogonResult为Failed时，指明失败的原因。
@property (nonatomic, strong) NSString* failureCause;
@property (nonatomic) BOOL groupRelationEnabled;
@property (nonatomic) LogonResultForOMCS logonResult;
@property (nonatomic) BOOL P2PEnabled;
@property (nonatomic) BOOL useAsP2PServer;
@end
